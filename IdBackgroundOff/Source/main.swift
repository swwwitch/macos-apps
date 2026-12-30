import AppKit
import SwiftUI

func L(_ key: String) -> String { NSLocalizedString(key, comment: "") }

final class Model: ObservableObject {
    @Published var apps: [InDesignApp] = []
    @Published var states: [String: MarkerState] = [:]
    @Published var running: Set<String> = []
    @Published var busy = false
    @Published var status = ""
    /// The application bar tab.
    @Published var mode = Mode(rawValue: UserDefaults.standard.string(forKey: "mode") ?? "") ?? .background {
        didSet { UserDefaults.standard.set(mode.rawValue, forKey: "mode") }
    }
    @Published var workspaces: [Workspace] = []
    /// Current-state files whose workspace was deleted are hidden unless this is on (not saved; off at launch).
    @Published var showOrphans = false
    /// What the list and 「すべて非表示にする」 work on.
    var visibleWorkspaces: [Workspace] { showOrphans ? workspaces : workspaces.filter { $0.kind != .orphan } }
    var orphanCount: Int { workspaces.filter { $0.kind == .orphan }.count }
    @Published var barStates: [String: BarState] = [:]
    @Published var barStatus = ""
    enum Mode: String { case background, applicationBar }
    /// InDesign rewrites workspace files when it quits, so edits are refused while any InDesign runs.
    var inDesignRunning: Bool { !running.isEmpty }
    /// Bundles chosen with "Add InDesign…" outside the scanned folders.
    private var addedPaths: [String] {
        get { UserDefaults.standard.stringArray(forKey: "addedApps") ?? [] }
        set { UserDefaults.standard.set(newValue, forKey: "addedApps") }
    }

    /// Keeps the last result message unless `resetStatus` (activation after the password dialog must not erase it).
    func refresh(resetStatus: Bool = false) {
        let fm = FileManager.default
        let roots = [URL(fileURLWithPath: "/Applications"), fm.homeDirectoryForCurrentUser.appendingPathComponent("Applications")]
        let known = NSWorkspace.shared.urlsForApplications(withBundleIdentifier: AsyncExports.bundleID)
        apps = AsyncExports.discover(roots: roots, extra: known + addedPaths.map { URL(fileURLWithPath: $0) })
        states = Dictionary(uniqueKeysWithValues: apps.map { ($0.id, AsyncExports.state(of: $0)) })
        running = Set(NSRunningApplication.runningApplications(withBundleIdentifier: AsyncExports.bundleID).compactMap { $0.bundleURL?.resolvingSymlinksInPath().standardizedFileURL.path })
        if status.isEmpty || resetStatus { status = apps.isEmpty ? L("notFound") : String(format: L("found"), apps.count) }
        workspaces = ApplicationBar.discover()
        barStates = Dictionary(uniqueKeysWithValues: workspaces.map { ($0.id, ApplicationBar.state(of: $0)) })
        if barStatus.isEmpty || resetStatus {
            let count = workspaces.count - orphanCount
            barStatus = count == 0 ? L("barNotFound") : String(format: L("barFound"), count)
        }
    }

    func setBar(_ selection: [Workspace], hidden: Bool) {
        guard !busy else { return }
        refresh()
        guard !inDesignRunning else { barStatus = L("barQuitFirst"); return }
        // Re-read from disk right before writing.
        let current = Dictionary(uniqueKeysWithValues: workspaces.map { ($0.id, $0) })
        let targets = selection.compactMap { current[$0.id] }.filter { ApplicationBar.state(of: $0) == (hidden ? .shown : .hidden) }
        guard !targets.isEmpty else { barStatus = L("nothingToDo"); return }
        busy = true
        defer { busy = false }
        let failed = targets.filter { !ApplicationBar.set($0, hidden: hidden) }.count
        refresh()
        barStatus = failed == 0 ? String(format: L(hidden ? "barDoneHidden" : "barDoneShown"), targets.count)
            : String(format: L("partial"), targets.count - failed, failed)
    }

    func add() {
        guard !busy else { return }
        let panel = NSOpenPanel()
        panel.canChooseFiles = true; panel.canChooseDirectories = false; panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let app = AsyncExports.app(at: url.resolvingSymlinksInPath().standardizedFileURL) else { status = L("notInDesign"); return }
        if !addedPaths.contains(app.id) { addedPaths.append(app.id) }
        refresh(resetStatus: true)
    }

    func change(_ selection: [InDesignApp], turnOff: Bool) {
        guard !busy else { return }
        // Re-check on disk right before acting; the list may be stale after an InDesign update.
        let targets = AsyncExports.targets(selection.compactMap { AsyncExports.app(at: $0.url) }, turnOff: turnOff)
        guard !targets.isEmpty else { refresh(); status = L("nothingToDo"); return }
        busy = true
        var pending: [InDesignApp] = []
        for app in targets where !AsyncExports.changeWithoutPrivileges(app, turnOff: turnOff) { pending.append(app) }
        guard !pending.isEmpty else {
            finishChange(targets, turnOff: turnOff)
            return
        }
        guard let command = AsyncExports.command(for: pending, turnOff: turnOff, elevated: true) else {
            finishChange(targets, turnOff: turnOff, failure: L("failed") + L("invalidPath"))
            return
        }

        let fm = FileManager.default
        let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let script = directory.appendingPathComponent("IdBackgroundOff.command")
        let result = directory.appendingPathComponent("result")
        do {
            try fm.createDirectory(at: directory, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
            try AsyncExports.terminalScript(command: command, result: result).write(to: script, atomically: true, encoding: .utf8)
            try fm.setAttributes([.posixPermissions: 0o700], ofItemAtPath: script.path)
            guard let terminal = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Terminal") else {
                throw CocoaError(.fileNoSuchFile)
            }
            status = L("terminalPending")
            NSWorkspace.shared.open([script], withApplicationAt: terminal, configuration: .init()) { _, error in
                DispatchQueue.main.async {
                    if let error {
                        try? fm.removeItem(at: directory)
                        self.finishChange(targets, turnOff: turnOff, failure: L("failed") + error.localizedDescription)
                        return
                    }
                    let deadline = Date().addingTimeInterval(300)
                    Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { timer in
                        let exitCode = (try? String(contentsOf: result, encoding: .utf8)).flatMap(Int.init)
                        guard exitCode != nil || Date() >= deadline else { return }
                        timer.invalidate()
                        try? fm.removeItem(at: directory)
                        self.finishChange(targets, turnOff: turnOff, failure: exitCode == 0 ? nil : L("terminalFailed"))
                    }
                }
            }
        } catch {
            try? fm.removeItem(at: directory)
            finishChange(targets, turnOff: turnOff, failure: L("failed") + error.localizedDescription)
        }
    }

    private func finishChange(_ targets: [InDesignApp], turnOff: Bool, failure: String? = nil) {
        defer { busy = false }
        refresh()
        let succeeded = targets.filter { AsyncExports.state(of: $0) == (turnOff ? .off : .on) }.count
        let failed = targets.count - succeeded
        if succeeded == 0 {
            status = failure ?? L("failed")
        } else if failed > 0 {
            status = String(format: L("partial"), succeeded, failed) + (failure.map { "\n" + $0 } ?? "")
        } else {
            status = String(format: L(turnOff ? "doneOff" : "doneOn"), succeeded)
        }
        if succeeded > 0, targets.contains(where: { running.contains($0.id) }) { status += "\n" + L("restartNote") }
    }
}

struct Header: NSViewRepresentable {
    var title = L("headline")
    var subtitle = L("subtitle")
    func makeNSView(context: Context) -> NSStackView {
        let header = appHeader(title, subtitle: subtitle)
        // The wrapping subtitle is selectable and becomes first responder on open, showing a blue selection.
        func unselectable(_ view: NSView) {
            if let field = view as? NSTextField { field.isSelectable = false; field.drawsBackground = false; field.refusesFirstResponder = true }
            view.subviews.forEach(unselectable)
        }
        unselectable(header)
        return header
    }
    func updateNSView(_ v: NSStackView, context: Context) {}
}

struct StateBadge: View {
    let state: MarkerState
    var body: some View {
        switch state {
        case .off: Label(L("stateOff"), systemImage: "checkmark.circle.fill").foregroundColor(.green)
        case .on: Label(L("stateOn"), systemImage: "circle").foregroundColor(.secondary)
        case .invalid: Label(L("stateInvalid"), systemImage: "exclamationmark.triangle.fill").foregroundColor(.orange)
        }
    }
}

struct AppRow: View {
    @ObservedObject var model: Model
    let app: InDesignApp
    var state: MarkerState { model.states[app.id] ?? .invalid }
    var body: some View {
        HStack(spacing: 12) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: app.url.path)).resizable().scaledToFit().frame(width: 40, height: 40).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(app.name).font(.system(size: 14, weight: .semibold))
                    Text(app.version).font(.system(size: 12)).foregroundColor(.secondary)
                    if model.running.contains(app.id) {
                        Text(L("running")).font(.system(size: 10, weight: .medium)).padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Capsule().fill(Color.secondary.opacity(0.15)))
                    }
                }
                StateBadge(state: state).font(.system(size: 12))
                Text(state == .invalid ? L("invalidDetail") : app.macOSFolder.path).font(.system(size: 11)).foregroundColor(.secondary)
                    .lineLimit(1).truncationMode(.middle).help(app.markerFile.path)
            }
            Spacer()
            Button { NSWorkspace.shared.activateFileViewerSelecting([state == .on ? app.macOSFolder : app.markerFile]) } label: { Image(systemName: "magnifyingglass") }
                .help(L("reveal")).accessibilityLabel(app.name + ": " + L("reveal"))
            switch state {
            case .on: Button(L("turnOff")) { model.change([app], turnOff: true) }.accessibilityLabel(app.name + ": " + L("turnOff"))
            case .off: Button(L("restore")) { model.change([app], turnOff: false) }.accessibilityLabel(app.name + ": " + L("restore"))
            case .invalid: EmptyView()
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .accessibilityElement(children: .contain)
    }
}

struct WorkspaceRow: View {
    @ObservedObject var model: Model
    let workspace: Workspace
    var state: BarState { model.barStates[workspace.id] ?? .invalid }
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(workspace.name).font(.system(size: 14, weight: .semibold))
                    Text("Version " + workspace.version + " · " + workspace.locale).font(.system(size: 12)).foregroundColor(.secondary)
                    if workspace.kind == .builtIn { Text(L("barBuiltIn")).font(.system(size: 11)).foregroundColor(.secondary) }
                }
                if workspace.kind == .orphan {
                    Label(L("barOrphan"), systemImage: "questionmark.folder").foregroundColor(.secondary).font(.system(size: 12))
                }
                switch state {
                case .hidden: Label(L("barHidden"), systemImage: "checkmark.circle.fill").foregroundColor(.green).font(.system(size: 12))
                case .shown: Label(L("barShown"), systemImage: "circle").foregroundColor(.secondary).font(.system(size: 12))
                case .invalid: Label(L("stateInvalid"), systemImage: "exclamationmark.triangle.fill").foregroundColor(.orange).font(.system(size: 12))
                }
                Text(workspace.files.map(\.lastPathComponent).joined(separator: "、")).font(.system(size: 11)).foregroundColor(.secondary)
                    .lineLimit(1).truncationMode(.middle)
            }
            Spacer()
            Button { NSWorkspace.shared.activateFileViewerSelecting(workspace.files) } label: { Image(systemName: "magnifyingglass") }
                .help(L("reveal")).accessibilityLabel(workspace.name + ": " + L("reveal"))
            switch state {
            case .shown: Button(L("barHide")) { model.setBar([workspace], hidden: true) }.accessibilityLabel(workspace.name + ": " + L("barHide"))
            case .hidden: Button(L("barShow")) { model.setBar([workspace], hidden: false) }.accessibilityLabel(workspace.name + ": " + L("barShow"))
            case .invalid: EmptyView()
            }
        }
        .disabled(model.inDesignRunning)
        .padding(.horizontal, 14).padding(.vertical, 10)
        .accessibilityElement(children: .contain)
    }
}

struct ApplicationBarView: View {
    @ObservedObject var model: Model
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 0) {
                if model.visibleWorkspaces.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "rectangle.topthird.inset.filled").font(.largeTitle).foregroundColor(.secondary)
                        Text(L("barNotFound")).font(.system(size: 14, weight: .medium))
                    }.frame(maxWidth: .infinity, maxHeight: .infinity).padding(30)
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(model.visibleWorkspaces) { workspace in
                                WorkspaceRow(model: model, workspace: workspace)
                                if workspace != model.visibleWorkspaces.last { Divider().padding(.leading, 14) }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 150, maxHeight: .infinity)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color(nsColor: .textBackgroundColor)))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.secondary.opacity(0.18)))
            if model.orphanCount > 0 {
                Toggle(String(format: L("barShowOrphans"), model.orphanCount), isOn: $model.showOrphans)
                    .font(.system(size: 12)).help(L("barOrphanHint"))
            }
            Text(model.inDesignRunning ? L("barQuitFirst") : L("barNote")).font(.system(size: 11))
                .foregroundColor(model.inDesignRunning ? .orange : .secondary).fixedSize(horizontal: false, vertical: true)
            Text(model.barStatus).font(.system(size: 13)).lineLimit(3).textSelection(.enabled).frame(minHeight: 34, alignment: .topLeading)
            HStack {
                Spacer()
                Button(L("reload")) { model.refresh(resetStatus: true) }
                Button(L("barHideAll")) { model.setBar(model.visibleWorkspaces, hidden: true) }
                    .keyboardShortcut(.defaultAction)
                    .disabled(model.inDesignRunning || !model.visibleWorkspaces.contains { model.barStates[$0.id] == .shown })
            }
        }
    }
}

struct ContentView: View {
    @ObservedObject var model: Model
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Group {
                if model.mode == .background { Header() } else { Header(title: L("barHeadline"), subtitle: L("barSubtitle")) }
            }
            .id(model.mode).frame(height: 48)
            Picker("", selection: $model.mode) {
                Text(L("tabBackground")).tag(Model.Mode.background)
                Text(L("tabApplicationBar")).tag(Model.Mode.applicationBar)
            }
            .pickerStyle(.segmented).labelsHidden().fixedSize()
            if model.mode == .applicationBar {
                ApplicationBarView(model: model)
            } else {
                backgroundView
            }
        }
        .disabled(model.busy)
        .padding(20).frame(minWidth: 620, minHeight: 460).background(Color(nsColor: AppSurface.color))
    }

    private var backgroundView: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 0) {
                if model.apps.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").font(.largeTitle).foregroundColor(.secondary)
                        Text(L("notFound")).font(.system(size: 14, weight: .medium))
                        Text(L("notFoundDetail")).font(.system(size: 12)).foregroundColor(.secondary).multilineTextAlignment(.center)
                        Button(L("addApp")) { model.add() }
                    }.frame(maxWidth: .infinity, maxHeight: .infinity).padding(30)
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(model.apps) { app in
                                AppRow(model: model, app: app)
                                if app != model.apps.last { Divider().padding(.leading, 66) }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 150, maxHeight: .infinity)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color(nsColor: .textBackgroundColor)))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.secondary.opacity(0.18)))
            Text(L("updateNote")).font(.system(size: 11)).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true)
            Text(model.status).font(.system(size: 13)).lineLimit(3).textSelection(.enabled).frame(minHeight: 34, alignment: .topLeading)
            HStack {
                Button(L("addApp")) { model.add() }
                Spacer()
                Button(L("reload")) { model.refresh(resetStatus: true) }
                Button(L("turnOffAll")) { model.change(model.apps, turnOff: true) }
                    .keyboardShortcut(.defaultAction)
                    .disabled(!model.apps.contains { model.states[$0.id] == .on })
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let model = Model()
    var mainWindow: NSWindow!
    var helpWindow: NSWindow?
    func applicationDidFinishLaunching(_ notification: Notification) {
        StartupWindow.captureLaunch()
        if let other = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "local.takano.IdAsyncOff").sorted(by: { ($0.launchDate ?? .distantPast) == ($1.launchDate ?? .distantPast) ? $0.processIdentifier < $1.processIdentifier : ($0.launchDate ?? .distantPast) < ($1.launchDate ?? .distantPast) }).first, other.processIdentifier != ProcessInfo.processInfo.processIdentifier {
            other.activate(options: [.activateAllWindows, .activateIgnoringOtherApps]); NSApp.terminate(nil); return
        }
        installMenus()
        model.refresh()
        mainWindow = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 680, height: 500), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        mainWindow.title = ""; mainWindow.titleVisibility = .hidden; mainWindow.isReleasedWhenClosed = false; mainWindow.delegate = self
        mainWindow.contentView = NSHostingView(rootView: ContentView(model: model)); mainWindow.minSize = NSSize(width: 620, height: 460)
        mainWindow.center(); mainWindow.setFrameAutosaveName("IdBackgroundOffMain")
        if !NSScreen.screens.contains(where: { $0.visibleFrame.intersects(mainWindow.frame) }) { mainWindow.center() }
        if !StartupWindow.suppressInitialWindow { showMain() }
        // No settings window: the menu bar menu's 設定… opens the main window.
        MainActor.assumeIsolated {
            MenuBarPresence.shared.install(name: "IdBackgroundOff", symbol: "pause.circle",
                show: { [weak self] in self?.showMain() },
                settings: nil,
                help: { [weak self] in self?.showHelp() })
        }
    }
    func installMenus() {
        let bar = NSMenu(); NSApp.mainMenu = bar
        func submenu(_ name: String) -> NSMenu { let item = NSMenuItem(); let menu = NSMenu(title: name); item.submenu = menu; bar.addItem(item); return menu }
        func add(_ m: NSMenu, _ title: String, _ sel: Selector, _ key: String = "", _ target: AnyObject? = nil) { let i = m.addItem(withTitle: title, action: sel, keyEquivalent: key); i.target = target ?? self }
        let app = submenu("IdBackgroundOff")
        add(app, L("about"), #selector(about)); app.addItem(.separator())
        // MenuBarPresence inserts メニューバー設定… at index 2, between these separators.
        app.addItem(.separator())
        #if DIRECT_UPDATES && !APP_STORE
        MainActor.assumeIsolated { AppUpdates.shared.addMenuItems(to: app) }
        #endif
        let services = NSMenu(title: L("services")); app.addItem(withTitle: L("services"), action: nil, keyEquivalent: "").submenu = services; NSApp.servicesMenu = services
        app.addItem(.separator())
        add(app, L("hideApp"), #selector(NSApplication.hide(_:)), "h", NSApp)
        add(app, L("hideOthers"), #selector(NSApplication.hideOtherApplications(_:)), "h", NSApp); app.items.last?.keyEquivalentModifierMask = [.command, .option]
        add(app, L("showAll"), #selector(NSApplication.unhideAllApplications(_:)), "", NSApp); app.addItem(.separator())
        add(app, L("quit"), #selector(NSApplication.terminate(_:)), "q", NSApp)
        let file = submenu(L("file"))
        add(file, L("openMainWindow"), #selector(showMain), "0")
        file.addItem(.separator())
        add(file, L("reload"), #selector(reload), "r")
        add(file, L("addApp"), #selector(addApp), "o")
        file.addItem(.separator())
        add(file, L("close"), #selector(NSWindow.performClose(_:)), "w"); file.items.last?.target = nil
        let edit = submenu(L("edit"))
        for (key, selector, letter) in [("undo", "undo:", "z"), ("redo", "redo:", "Z"), ("cut", "cut:", "x"), ("copy", "copy:", "c"), ("paste", "paste:", "v"), ("selectAll", "selectAll:", "a")] { let i = edit.addItem(withTitle: L(key), action: NSSelectorFromString(selector), keyEquivalent: letter); i.target = nil; if key == "redo" { edit.addItem(.separator()) } }
        let window = submenu(L("window"))
        for (key, selector, letter) in [("minimize", "performMiniaturize:", ""), ("zoom", "performZoom:", "")] { window.addItem(withTitle: L(key), action: NSSelectorFromString(selector), keyEquivalent: letter).target = nil }
        window.addItem(.separator())
        window.addItem(withTitle: L("bringAllToFront"), action: #selector(NSApplication.arrangeInFront(_:)), keyEquivalent: "").target = NSApp
        NSApp.windowsMenu = window
        let help = submenu(L("help")); add(help, L("helpItem"), #selector(showHelp), "?"); MainActor.assumeIsolated { HelpLinks.addNoteItem(to: help) }; NSApp.helpMenu = help
    }
    @objc func showMain() { guard mainWindow != nil else { return }; NSApp.activate(ignoringOtherApps: true); mainWindow.makeKeyAndOrderFront(nil) }
    @objc func reload() { model.refresh(resetStatus: true) }
    @objc func addApp() { showMain(); model.add() }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        StartupWindow.userRequestedWindow(); showMain(); return true }
    // InDesign may have been updated or reinstalled while we were in the background.
    func applicationDidBecomeActive(_ notification: Notification) { if !model.busy { model.refresh() } }
    /// Not resident by design: closing the main window quits (help window alone does not keep it alive),
    /// unless the menu bar icon is shown, which keeps the app running so the icon stays usable.
    func windowWillClose(_ notification: Notification) {
        guard notification.object as? NSWindow === mainWindow else { return }
        if !MainActor.assumeIsolated({ MenuBarPresence.shared.enabled }) { NSApp.terminate(nil) }
    }
    @objc func showHelp() { AppSwitcherWindowReveal.preserveAuxiliaryWindowOnActivation();
        if helpWindow == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 660, height: 560), styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false); w.title = "IdBackgroundOff — " + L("help"); w.isReleasedWhenClosed = false
            let scroll = NSScrollView(frame: w.contentView!.bounds); scroll.autoresizingMask = [.width, .height]; scroll.hasVerticalScroller = true
            let text = NSTextView(frame: scroll.bounds); text.isEditable = false; text.isVerticallyResizable = true; text.autoresizingMask = [.width]; text.textContainer?.widthTracksTextView = true; text.textContainerInset = NSSize(width: 24, height: 24); text.font = .systemFont(ofSize: 14); text.string = L("helpContent")
            scroll.documentView = text; w.contentView = scroll; w.center(); helpWindow = w
        }
        NSApp.activate(ignoringOtherApps: true); helpWindow?.makeKeyAndOrderFront(nil)
    }
    @objc func about() {
        let credits = NSMutableAttributedString(string: L("support") + "\n\n")
        credits.append(NSAttributedString(string: "GitHub", attributes: [
            .link: URL(string: "https://github.com/swwwitch/IdBackgroundOff")!
        ]))
        NSApp.orderFrontStandardAboutPanel(options: [.credits: credits])
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate; app.setActivationPolicy(.regular); app.run()
