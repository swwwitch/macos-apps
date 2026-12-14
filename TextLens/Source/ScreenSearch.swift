import AppKit
import Vision
import ScreenCaptureKit
import os

let searchLog = Logger(subsystem: "jp.dtp-transit.textlens", category: "ScreenSearch")

/// One recognized line on one screen. Boxes are in screen coordinates (Cocoa, lower-left origin).
struct ScreenLine {
    let text: String
    let lineBox: CGRect
    let box: (Range<String.Index>) -> CGRect?
}

struct ScreenHit {
    let screenIndex: Int
    let rect: CGRect
}

/// Captures every display and recognizes its text with positions.
enum ScreenReader {
    struct Shot { let frame: CGRect; let image: CGImage }

    static func displayID(_ screen: NSScreen) -> CGDirectDisplayID? {
        (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber).map { CGDirectDisplayID($0.uint32Value) }
    }

    /// Screens in NSScreen order, each with its image. `excluding`: our own overlay and search field, when re-reading.
    static func capture(excluding windowIDs: Set<CGWindowID> = []) async throws -> [Shot] {
        let screens = await MainActor.run { NSScreen.screens.map { (displayID($0), $0.frame, $0.backingScaleFactor) } }
        if #available(macOS 14, *) {
            let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
            let ours = content.windows.filter { windowIDs.contains($0.windowID) }
            var shots: [Shot] = []
            for (id, frame, scale) in screens {
                guard let id, let display = content.displays.first(where: { $0.displayID == id }) else { continue }
                let filter = SCContentFilter(display: display, excludingWindows: ours)
                let configuration = SCStreamConfiguration()
                configuration.width = Int(frame.width * scale)
                configuration.height = Int(frame.height * scale)
                configuration.showsCursor = false
                let image = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: configuration)
                shots.append(Shot(frame: frame, image: image))
            }
            return shots
        } else {
            return screens.compactMap { id, frame, _ in
                guard let id, let image = CGDisplayCreateImage(id) else { return nil }
                return Shot(frame: frame, image: image)
            }
        }
    }

    /// Normalized (0–1, lower-left) rectangle to a rectangle on the screen.
    static func place(_ r: CGRect, in frame: CGRect) -> CGRect {
        CGRect(x: frame.minX + r.minX * frame.width, y: frame.minY + r.minY * frame.height, width: r.width * frame.width, height: r.height * frame.height)
    }

    /// Lines with positions. macOS 15 and later use the newer recognizer, which also reads vertical Japanese.
    static func recognize(_ shot: Shot) async throws -> [ScreenLine] {
        let frame = shot.frame
        if #available(macOS 15, *) {
            var request = RecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = [Locale.Language(identifier: "ja-JP"), Locale.Language(identifier: "en-US")]
            let observations = try await request.perform(on: shot.image)
            return observations.compactMap { observation in
                guard let text = observation.topCandidates(1).first else { return nil }
                let whole = place(normalized(observation.boundingBox), in: frame)
                return ScreenLine(text: text.string, lineBox: whole) { range in
                    text.boundingBox(for: range).map { place(normalized($0.boundingBox), in: frame) }
                }
            }
        }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.recognitionLanguages = ["ja-JP", "en-US"]
        try VNImageRequestHandler(cgImage: shot.image).perform([request])
        return (request.results ?? []).compactMap { observation in
            guard let text = observation.topCandidates(1).first else { return nil }
            let whole = place(observation.boundingBox, in: frame)
            return ScreenLine(text: text.string, lineBox: whole) { range in
                (try? text.boundingBox(for: range)).map { place($0.boundingBox, in: frame) }
            }
        }
    }

    @available(macOS 15, *)
    private static func normalized(_ r: NormalizedRect) -> CGRect {
        CGRect(x: r.origin.x, y: r.origin.y, width: r.width, height: r.height)
    }
}

/// Dims one screen and marks the hits on it. Clicks pass through to the apps underneath.
final class HitView: NSView {
    var hits: [CGRect] = [] { didSet { needsDisplay = true } }   // in view coordinates
    var current: Int? { didSet { needsDisplay = true } }
    var dim: CGFloat = 0 { didSet { needsDisplay = true } }
    override var isFlipped: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        let rects = hits.map { $0.insetBy(dx: -3, dy: -2) }
        if dim > 0 {
            let shade = NSBezierPath(rect: bounds)
            for r in rects { shade.append(NSBezierPath(roundedRect: r, xRadius: 4, yRadius: 4)) }
            shade.windingRule = .evenOdd
            NSColor.black.withAlphaComponent(dim).setFill()
            shade.fill()
        }
        for (i, r) in rects.enumerated() {
            let isCurrent = i == current
            let path = NSBezierPath(roundedRect: r, xRadius: 4, yRadius: 4)
            NSColor.systemYellow.withAlphaComponent(isCurrent ? 0.30 : 0.18).setFill()
            path.fill()
            (isCurrent ? NSColor.systemOrange : NSColor.systemYellow).setStroke()
            path.lineWidth = isCurrent ? 3.5 : 2
            path.stroke()
        }
    }
}

/// The search field. It takes key input, so Japanese input methods work as usual.
final class SearchPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

/// ⇧⌘`: read the whole screen (including pictures and video), then highlight what the user types.
@MainActor final class ScreenSearch: NSObject, NSTextFieldDelegate, NSWindowDelegate {
    private var overlays: [NSWindow] = []
    private var views: [HitView] = []
    private var frames: [CGRect] = []
    private var panel: SearchPanel?
    private let field = NSTextField()
    private let status = NSTextField(labelWithString: "")
    private let spinner = NSProgressIndicator()
    private var lines: [[ScreenLine]] = []
    private var reading = false
    private var failed = false
    private var hits: [ScreenHit] = []
    private var current = 0
    nonisolated static let dimKey = "searchDimPercent"
    nonisolated static let defaultDim = 35.0
    private var options = ScreenMatch.Options()
    private var dim: CGFloat = 0
    private var session = 0
    private var resignObserver: NSObjectProtocol?
    private var scrollMonitor: Any?
    private var rereadWork: DispatchWorkItem?
    private var scrolling = false
    private var scan = 0   // bumped by every scroll, so a re-read that started before it is thrown away
    var isOpen: Bool { panel != nil }
    private static let maxHits = 500

    func toggle() { isOpen ? close() : open() }

    func open() {
        guard !isOpen, !reading else { return }
        session += 1
        let id = session
        reading = true; failed = false; lines = []; hits = []
        let percent = UserDefaults.standard.object(forKey: Self.dimKey) as? Double ?? Self.defaultDim
        dim = min(100, max(0, percent)) / 100
        Task {
            do {
                let shots = try await ScreenReader.capture()
                searchLog.info("captured \(shots.count, privacy: .public) screens")
                guard id == session else { return }
                show(frames: shots.map(\.frame))
                let mark = scan
                let found = try await Self.recognize(shots)
                // A scroll during the first read schedules a re-read that replaces this result.
                guard id == session, isOpen, mark == scan else { return }
                lines = found; reading = false
                searchLog.info("recognized \(found.map(\.count).reduce(0, +), privacy: .public) lines")
                update()
            } catch {
                searchLog.error("open failed: \(String(describing: error), privacy: .public)")
                guard id == session else { return }
                reading = false; failed = true
                if isOpen { update() } else { NSSound.beep() }
            }
        }
    }

    private static func recognize(_ shots: [ScreenReader.Shot]) async throws -> [[ScreenLine]] {
        try await withThrowingTaskGroup(of: (Int, [ScreenLine]).self) { group in
            for (i, shot) in shots.enumerated() { group.addTask { (i, try await ScreenReader.recognize(shot)) } }
            var all = Array(repeating: [ScreenLine](), count: shots.count)
            for try await (i, result) in group { all[i] = result }
            return all
        }
    }

    // MARK: re-reading after a scroll

    /// Any scroll (wheel or trackpad, including momentum) hides the now-misplaced highlights.
    /// Once scrolling has been quiet for a moment, the screen is read again and the search repeated.
    private func scrolled() {
        guard isOpen else { return }
        scan += 1
        scrolling = true
        rereadWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.reread() }
        rereadWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: work)
        redraw()
    }

    private func reread() {
        guard isOpen else { return }
        let id = session, mark = scan
        let previous = hits.isEmpty ? nil : hits[current]
        reading = true; scrolling = false; failed = false
        redraw()
        var mine = Set(overlays.map { CGWindowID($0.windowNumber) })
        if let panel { mine.insert(CGWindowID(panel.windowNumber)) }
        // Before macOS 14 the capture cannot leave windows out: hide the search field for that moment
        // (the overlay draws nothing while reading).
        let legacy: Bool
        if #available(macOS 14, *) { legacy = false } else { legacy = true }
        if legacy { panel?.alphaValue = 0 }
        Task {
            defer { if legacy { self.panel?.alphaValue = 1 } }
            do {
                let shots = try await ScreenReader.capture(excluding: mine)
                if legacy { panel?.alphaValue = 1 }
                let found = try await Self.recognize(shots)
                guard id == session, mark == scan, isOpen else { return }
                lines = found; reading = false
                update(near: previous)
            } catch {
                guard id == session, mark == scan, isOpen else { return }
                reading = false; failed = true
                update()
            }
        }
    }

    func close() {
        searchLog.info("close (open: \(self.isOpen, privacy: .public))")
        session += 1
        reading = false; scrolling = false
        rereadWork?.cancel(); rereadWork = nil
        if let scrollMonitor { NSEvent.removeMonitor(scrollMonitor) }
        scrollMonitor = nil
        if let resignObserver { NotificationCenter.default.removeObserver(resignObserver) }
        resignObserver = nil
        panel?.delegate = nil
        panel?.orderOut(nil); panel = nil
        overlays.forEach { $0.orderOut(nil) }
        overlays = []; views = []; lines = []; hits = []
    }

    // MARK: windows

    private func show(frames: [CGRect]) {
        self.frames = frames
        for frame in frames {
            let window = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            window.hidesOnDeactivate = false
            window.level = .statusBar
            window.backgroundColor = .clear; window.isOpaque = false; window.hasShadow = false
            window.ignoresMouseEvents = true
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            window.isReleasedWhenClosed = false
            let view = HitView(frame: NSRect(origin: .zero, size: frame.size))
            window.contentView = view
            window.setFrame(frame, display: false)
            window.orderFrontRegardless()
            overlays.append(window); views.append(view)
        }
        let panel = makePanel()
        self.panel = panel
        // A nonactivating panel takes keyboard focus without raising our main window.
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(field)
        field.currentEditor()?.selectAll(nil)
        resignObserver = NotificationCenter.default.addObserver(forName: NSApplication.didResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.close() }
        }
        // Scrolling goes to the window under the pointer even while the search field has the keyboard.
        scrollMonitor = NSEvent.addGlobalMonitorForEvents(matching: .scrollWheel) { [weak self] _ in
            MainActor.assumeIsolated { self?.scrolled() }
        }
        update()
    }

    private func makePanel() -> SearchPanel {
        let size = NSSize(width: 520, height: 108)
        let panel = SearchPanel(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.level = .popUpMenu
        panel.backgroundColor = .clear; panel.isOpaque = false; panel.hasShadow = true
        panel.isMovableByWindowBackground = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.isReleasedWhenClosed = false
        panel.delegate = self

        let background = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
        background.material = .popover; background.state = .active; background.blendingMode = .behindWindow
        background.wantsLayer = true; background.layer?.cornerRadius = 14; background.layer?.masksToBounds = true
        background.layer?.borderWidth = 1; background.layer?.borderColor = NSColor.separatorColor.cgColor

        let icon = NSImageView(image: NSImage(systemSymbolName: "text.magnifyingglass", accessibilityDescription: nil) ?? NSImage())
        icon.symbolConfiguration = .init(pointSize: 20, weight: .regular)
        icon.contentTintColor = NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                ? NSColor(srgbRed: 0.78, green: 0.56, blue: 0.14, alpha: 1) : NSColor(srgbRed: 0.55, green: 0.38, blue: 0.04, alpha: 1)
        }
        icon.frame = NSRect(x: 16, y: 66, width: 26, height: 26)

        field.frame = NSRect(x: 50, y: 64, width: 246, height: 30)
        field.isBordered = false; field.drawsBackground = false; field.focusRingType = .none
        field.font = .systemFont(ofSize: 20)
        field.placeholderString = L("search.placeholder")
        field.usesSingleLineMode = true; field.cell?.isScrollable = true; field.cell?.wraps = false
        field.delegate = self
        field.setAccessibilityLabel(L("search.placeholder"))

        status.frame = NSRect(x: 300, y: 70, width: 180, height: 20)
        status.alignment = .right; status.font = .monospacedDigitSystemFont(ofSize: 13, weight: .regular); status.textColor = .secondaryLabelColor
        spinner.style = .spinning; spinner.controlSize = .small; spinner.frame = NSRect(x: 488, y: 72, width: 16, height: 16)
        spinner.isDisplayedWhenStopped = false

        let hint = NSTextField(labelWithString: L("search.hint"))
        hint.font = .systemFont(ofSize: 11); hint.textColor = .tertiaryLabelColor
        hint.frame = NSRect(x: 50, y: 10, width: 454, height: 16)

        for view in [icon, field, status, spinner, hint] as [NSView] { background.addSubview(view) }
        let row = NSStackView()
        row.orientation = .horizontal
        row.spacing = 14
        for (title, key) in [(L("search.case"), \ScreenMatch.Options.matchCase),
                             (L("search.spaces"), \.ignoreSpaces),
                             (L("search.width"), \.matchWidth)] {
            let button = NSButton(checkboxWithTitle: title, target: nil, action: nil)
            button.controlSize = .small
            button.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
            button.state = options[keyPath: key] ? .on : .off
            button.action = #selector(changeOption(_:))
            button.target = self
            button.tag = row.arrangedSubviews.count
            row.addArrangedSubview(button)
        }
        row.frame = NSRect(origin: NSPoint(x: 50, y: 36), size: row.fittingSize)
        background.addSubview(row)
        panel.contentView = background

        // Top centre of the screen with the pointer.
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) ?? NSScreen.main
        if let visible = screen?.visibleFrame {
            panel.setFrameOrigin(NSPoint(x: visible.midX - size.width / 2, y: visible.maxY - size.height - 60))
        }
        return panel
    }

    @objc private func changeOption(_ sender: NSButton) {
        let enabled = sender.state == .on
        switch sender.tag {
        case 0: options.matchCase = enabled
        case 1: options.ignoreSpaces = enabled
        case 2: options.matchWidth = enabled
        default: return
        }
        update()
        panel?.makeFirstResponder(field)
    }

    // MARK: searching

    private func update(near previous: ScreenHit? = nil) {
        let query = field.stringValue
        hits = []
        if !reading, !ScreenMatch.folded(query, options: options).isEmpty {
            outer: for (screen, screenLines) in lines.enumerated() {
                for line in screenLines {
                    for range in ScreenMatch.ranges(of: query, in: line.text, options: options) {
                        let rect = line.box(range) ?? line.lineBox
                        hits.append(ScreenHit(screenIndex: screen, rect: rect))
                        if hits.count >= Self.maxHits { break outer }
                    }
                }
            }
        }
        // Reading order: the screen with the pointer first, then top to bottom, left to right.
        let mouse = NSEvent.mouseLocation
        let first = frames.firstIndex(where: { $0.contains(mouse) }) ?? 0
        hits.sort { a, b in
            if a.screenIndex != b.screenIndex { return (a.screenIndex == first) || (b.screenIndex != first && a.screenIndex < b.screenIndex) }
            if abs(a.rect.midY - b.rect.midY) > min(a.rect.height, b.rect.height) / 2 { return a.rect.midY > b.rect.midY }
            return a.rect.minX < b.rect.minX
        }
        current = 0
        if let previous, !hits.isEmpty {
            func distance(_ h: ScreenHit) -> CGFloat {
                h.screenIndex != previous.screenIndex ? .greatestFiniteMagnitude : hypot(h.rect.midX - previous.rect.midX, h.rect.midY - previous.rect.midY)
            }
            current = hits.indices.min(by: { distance(hits[$0]) < distance(hits[$1]) }) ?? 0
        }
        redraw()
    }

    private func step(_ delta: Int) {
        guard !reading, !scrolling, !hits.isEmpty else { NSSound.beep(); return }
        current = (current + delta + hits.count) % hits.count
        redraw()
    }

    private func redraw() {
        let query = field.stringValue
        let active = !ScreenMatch.folded(query, options: options).isEmpty && !reading && !scrolling
        for (i, view) in views.enumerated() {
            let frame = frames[i]
            let mine = hits.enumerated().filter { $0.element.screenIndex == i }
            view.hits = active ? mine.map { $0.element.rect.offsetBy(dx: -frame.minX, dy: -frame.minY) } : []
            view.current = mine.firstIndex(where: { $0.offset == current })
            view.dim = active && !hits.isEmpty ? dim : 0
        }
        if reading || scrolling { spinner.startAnimation(nil) } else { spinner.stopAnimation(nil) }
        status.stringValue = reading || scrolling ? L("search.reading")
            : failed ? L("search.failed")
            : !active ? ""
            : hits.isEmpty ? L("search.none")
            : String(format: L("search.count"), current + 1, hits.count) + (hits.count >= Self.maxHits ? "+" : "")
        status.textColor = failed ? .systemRed : .secondaryLabelColor
    }

    func controlTextDidChange(_ obj: Notification) { if !reading { update() } else { redraw() } }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
        let shift = NSApp.currentEvent?.modifierFlags.contains(.shift) ?? false
        switch selector {
        case #selector(NSResponder.cancelOperation(_:)): close()
        case #selector(NSResponder.insertTab(_:)), #selector(NSResponder.moveDown(_:)): step(1)
        case #selector(NSResponder.insertBacktab(_:)), #selector(NSResponder.moveUp(_:)): step(-1)
        case #selector(NSResponder.insertNewline(_:)): step(shift ? -1 : 1)
        default: return false
        }
        return true
    }

    func windowDidResignKey(_ notification: Notification) {
        // Clicking another of our own windows (main window, settings) also ends the search.
        DispatchQueue.main.async { [weak self] in
            guard let self, let panel = self.panel, !panel.isKeyWindow else { return }
            self.close()
        }
    }
}
