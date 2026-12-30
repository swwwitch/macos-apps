import AppKit

/// 設定を開く ⌘,
enum SettingsShortcut {
    static func matches(_ event: NSEvent) -> Bool {
        guard event.type == .keyDown, event.modifierFlags.intersection([.command, .shift, .option, .control]) == .command else { return false }
        let key = event.charactersIgnoringModifiers ?? ""
        // 英字でない入力では、キーの位置で見る
        return key == "," || (event.keyCode == 43 && key.unicodeScalars.first.map { !$0.isASCII } ?? true)
    }
}

/// パネル以外の画面の見せ方
enum BackdropStyle: String, CaseIterable {
    case blur, black, none
    /// パネルを開いているときのショートカット：⌘B ぼかす、⌘D 黒を重ねる、⌘T そのまま
    static func shortcut(_ event: NSEvent) -> Self? {
        guard event.type == .keyDown, event.modifierFlags.intersection([.command, .shift, .option, .control]) == .command else { return nil }
        switch event.charactersIgnoringModifiers?.lowercased() {
        case "b": return .blur
        case "d": return .black
        case "t": return BackdropStyle.none
        default: return nil
        }
    }
    static let key = "backdropStyle", opacityKey = "backdropOpacity"
    static let defaultOpacity = 30.0
    static var current: Self { UserDefaults.standard.string(forKey: key).flatMap(Self.init) ?? .blur }
    /// 黒（K100）の不透明度。0〜1
    static var opacity: CGFloat { min(100, max(0, UserDefaults.standard.double(forKey: opacityKey))) / 100 }
}

/// パネルを開いている間、パネル以外の画面全体（全ディスプレイ）をぼかすか、黒を重ねる。クリックは下の画面に渡さず、閉じる操作として扱う
@MainActor final class Backdrop {
    private final class Window: NSPanel {
        var clicked: (() -> Void)?
        override var canBecomeKey: Bool { false }
        override var canBecomeMain: Bool { false }
        override func sendEvent(_ event: NSEvent) {
            if event.type == .leftMouseDown || event.type == .rightMouseDown { clicked?() }
        }
        override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }   // メニューバーも覆う
    }
    private var windows: [Window] = []
    private(set) var isShown = false
    private var look = ""   // 表示中の見せ方
    var clicked: (() -> Void)?

    /// panel のすぐ下に重ねる
    func show(below panel: NSWindow) {
        let wanted = "\(BackdropStyle.current.rawValue) \(BackdropStyle.opacity)"
        guard !isShown else {
            if wanted != look { look = wanted; replace(below: panel) }
            return
        }
        look = wanted
        isShown = true
        discard()
        windows = NSScreen.screens.map(make)
        for window in windows { window.alphaValue = 0; window.order(.below, relativeTo: panel.windowNumber) }
        fade(windows, to: 1)
    }
    func hide() {
        guard isShown else { return }
        isShown = false
        let old = windows
        for window in old { window.ignoresMouseEvents = true }   // 消えていく間のクリックは、下の画面に渡す
        fade(old, to: 0) { [weak self] in
            for window in old { window.orderOut(nil) }
            if self?.windows.first === old.first { self?.windows = [] }
        }
    }
    // MARK: 設定の「不透明度」をドラッグしている間のプレビュー。パネルの代わりに、設定ウインドウを手前に残す
    static let preview = Backdrop()
    private var front: (window: NSWindow, level: NSWindow.Level)?
    private var resign: NSObjectProtocol?
    func startPreview(above window: NSWindow?) {
        guard front == nil, let window else { return }
        front = (window, window.level)
        discard()
        windows = NSScreen.screens.map(make)
        for shade in windows { shade.ignoresMouseEvents = true; shade.orderFrontRegardless() }
        window.level = NSWindow.Level(NSWindow.Level.statusBar.rawValue + 1)
        // ドラッグの途中でほかのアプリに移っても、暗いまま残さない
        resign = NotificationCenter.default.addObserver(forName: NSApplication.didResignActiveNotification, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.endPreview() } }
    }
    func updatePreview(_ percent: Double) {
        guard front != nil else { return }
        for shade in windows { shade.backgroundColor = NSColor.black.withAlphaComponent(max(Self.clear, min(1, percent / 100))) }
    }
    func endPreview() {
        guard let front else { return }
        self.front = nil
        discard()
        front.window.level = front.level
        if let resign { NotificationCenter.default.removeObserver(resign) }
        resign = nil
    }
    /// ディスプレイの構成が変わったとき
    func rebuild(below panel: NSWindow) {
        guard isShown, windows.map(\.frame) != NSScreen.screens.map(\.frame) else { return }
        replace(below: panel)
    }
    private func replace(below panel: NSWindow) {
        discard()
        windows = NSScreen.screens.map(make)
        for window in windows { window.order(.below, relativeTo: panel.windowNumber) }
    }
    private func discard() { for window in windows { window.orderOut(nil) }; windows = [] }

    private func make(_ screen: NSScreen) -> Window {
        let window = Window(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        window.isOpaque = false; window.backgroundColor = .clear; window.hasShadow = false
        window.level = .statusBar
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.hidesOnDeactivate = false; window.isReleasedWhenClosed = false; window.animationBehavior = .none
        window.clicked = { [weak self] in self?.clicked?() }
        window.setFrame(screen.frame, display: true)
        if BackdropStyle.current == .black {
            window.backgroundColor = NSColor.black.withAlphaComponent(max(Self.clear, BackdropStyle.opacity))
        } else {
            window.backgroundColor = NSColor.black.withAlphaComponent(Self.clear)
            if !Self.blur(window) {
                let view = NSVisualEffectView()
                view.material = .fullScreenUI; view.blendingMode = .behindWindow; view.state = .active
                window.contentView = view
            }
        }
        window.setAccessibilityElement(false)
        return window
    }
    /// 完全な透明ではクリックを受け取れず、ぼかしもかからない
    private static let clear: CGFloat = 0.01
    /// NSVisualEffectView は「透明度を下げる」がオンだと灰色の板になるので、非公開の CGSSetWindowBackgroundBlurRadius を使う。
    /// 見つからないときは false（NSVisualEffectView で代える）
    @discardableResult static func blur(_ window: NSWindow) -> Bool {
        typealias Connection = @convention(c) () -> Int32
        typealias SetRadius = @convention(c) (Int32, UInt32, Int32) -> Int32
        guard let library = dlopen(nil, RTLD_LAZY), let connection = dlsym(library, "CGSMainConnectionID"), let set = dlsym(library, "CGSSetWindowBackgroundBlurRadius") else { return false }
        return unsafeBitCast(set, to: SetRadius.self)(unsafeBitCast(connection, to: Connection.self)(), UInt32(window.windowNumber), 20) == 0
    }
    private func fade(_ windows: [Window], to alpha: CGFloat, then done: (@MainActor () -> Void)? = nil) {
        guard !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { for window in windows { window.alphaValue = alpha }; done?(); return }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.22
            for window in windows { window.animator().alphaValue = alpha }
        }, completionHandler: { MainActor.assumeIsolated { done?() } })
    }
}
