import AppKit
import SwiftUI
import Carbon
import UserNotifications

/// The hotkey that shows the main window from any app while DriveLedger runs (per Mac). No default.
@MainActor final class AppLauncherHotkey: ObservableObject {
    static let fieldID = "appHotkey"
    private let defaults = UserDefaults.standard
    let keys = HotkeySet(signature: "DLap")
    @Published var enabled = UserDefaults.standard.object(forKey: "appHotkeyEnabled") as? Bool ?? true {
        didSet { defaults.set(enabled, forKey: "appHotkeyEnabled"); register() }
    }
    @Published var combo: KeyCombo? = {
        guard let data = UserDefaults.standard.data(forKey: "appHotkey") else { return nil }
        return data.isEmpty ? nil : try? JSONDecoder().decode(KeyCombo.self, from: data)
    }() { didSet { defaults.set(combo.flatMap { try? JSONEncoder().encode($0) } ?? Data(), forKey: "appHotkey"); register() } }
    @Published var registered = true
    func register() {
        keys.unregisterAll()
        guard enabled, let combo else { registered = true; return }
        registered = keys.register(1, combo) == noErr
    }
}

/// 同じ Mac で2つ同時に動かさない（ほぼ同時に開いたときも、ロックを取れた1つだけが続ける）
enum SingleInstance {
    private static var descriptor: Int32 = -1
    static func acquire() -> Bool {
        let store = CatalogStore.standard
        try? store.prepare()
        descriptor = open(store.folder.appendingPathComponent(".lock").path, O_CREAT | O_RDWR, 0o600)
        guard descriptor >= 0 else { return true }   // 作れない場所なら、保存のときにエラーを出す
        return flock(descriptor, LOCK_EX | LOCK_NB) == 0
    }
}

@MainActor final class Delegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuItemValidation, UNUserNotificationCenterDelegate {
    private(set) lazy var model = AppModel()
    let launcher = AppLauncherHotkey()
    var window: NSWindow!
    var settings: NSWindow?
    var helpWindow: NSWindow?
    var isDuplicate = false

    func applicationWillFinishLaunching(_ notification: Notification) {
        StartupWindow.captureLaunch()
        UserDefaults.standard.register(defaults: ["resident": false, "autoUpdate": false, "includePackageContents": false, "notifyCompletion": false])
        guard !SingleInstance.acquire() else { return }
        // ほかに起動しているほうを前に出して終わる（カタログを同時に書かない）
        isDuplicate = true
        let mine = ProcessInfo.processInfo.processIdentifier
        NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "").first { $0.processIdentifier != mine }?.activate(options: [.activateAllWindows])
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { NSApp.terminate(nil) }
    }
    func applicationDidFinishLaunching(_ notification: Notification) {
        StartupWindow.captureLaunch()
        guard !isDuplicate else { return }
        buildMenus()
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1120, height: 720), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        window.title = "DriveLedger"; window.titleVisibility = .hidden
        let host = NSHostingView(rootView: MainView(model: model))
        host.sizingOptions = [.minSize]
        window.contentView = host
        window.contentMinSize = NSSize(width: 900, height: 580)
        window.delegate = self; window.isReleasedWhenClosed = false
        if UserDefaults.standard.string(forKey: "NSWindow Frame MainWindow") == nil { window.center() }  // First launch: no saved frame yet.
        window.setFrameAutosaveName("MainWindow")
        if !NSScreen.screens.contains(where: { $0.visibleFrame.intersects(window.frame) }) { window.center() }
        launcher.keys.action = { [weak self] _ in StartupWindow.userRequestedWindow(); self?.show() }
        launcher.register()
        MenuBarPresence.shared.install(name: "DriveLedger", symbol: "externaldrive", show: { [weak self] in self?.show() }, settings: { [weak self] in self?.showSettings() }, help: { [weak self] in self?.showHelp() })
        UNUserNotificationCenter.current().delegate = self
        SettingsSync.shared.start(.init(keys: AppModel.sharedKeys, prefixes: [], note: L("sync.note"), perMac: L("sync.perMac")))
        let login = LaunchPolicy.isLoginLaunch(NSAppleEventManager.shared().currentAppleEvent)
        if !login && !StartupWindow.suppressInitialWindow { show() }
    }

    @objc func show() { guard let window else { return }; NSApp.activate(ignoringOtherApps: true); if window.isMiniaturized { window.deminiaturize(nil) }; window.makeKeyAndOrderFront(nil) }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        StartupWindow.userRequestedWindow(); show(); return true }
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        if sender === window && !UserDefaults.standard.bool(forKey: "resident") { NSApp.terminate(nil); return false }
        return true
    }
    @objc func quit() { NSApp.terminate(nil) }

    /// カタログの作成中は、確かめてから止めて終わる（前のカタログは残る）
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard !isDuplicate else { return .terminateNow }
        if model.isScanning {
            show()
            let alert = NSAlert()
            alert.messageText = L("quit.title")
            alert.informativeText = L("quit.detail")
            alert.addButton(withTitle: L("button.cancel"))
            alert.addButton(withTitle: L("quit.stop"))
            alert.buttons[0].keyEquivalent = "\u{1b}"
            alert.buttons[1].keyEquivalent = ""
            guard alert.runModal() == .alertSecondButtonReturn else { return .terminateCancel }
            model.cancelAll()
        }
        model.flushMemos()
        guard !model.ejecting.isEmpty else { return .terminateNow }
        // 途中で終わると、ボリュームは外れても装置が取り出されずに残る。終わるまで（最長10秒）待つ
        var replied = false
        let reply = { if !replied { replied = true; NSApp.reply(toApplicationShouldTerminate: true) } }
        model.onEjectFinished = reply
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { reply() }
        return .terminateLater
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) { completionHandler([]) }
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        DispatchQueue.main.async { MainActor.assumeIsolated { self.show() } }
        completionHandler()
    }

    @objc func find() { show(); model.requestSearchFocus() }
    @objc func buildCatalog() { model.build(model.selection) }
    @objc func ejectDrive() { model.eject(model.selection) }
    @objc func deleteCatalog() { model.deleteCatalog(model.selection) }
    @objc func revealItem() { if let row = model.currentRow { model.reveal(row) } }
    @objc func openItem() { if let row = model.currentRow { model.open(row) } }
    @objc func showInCatalog() { if let row = model.currentRow { model.showInCatalog(row) } }
    @objc func goUp() { model.goUp() }
    func validateMenuItem(_ item: NSMenuItem) -> Bool {
        let drive = model.selectedDrive, idle = drive.map { model.scans[$0.id] == nil } ?? false
        switch item.action {
        case #selector(buildCatalog):
            item.title = L(drive != nil && drive?.catalog == nil ? "button.create" : "button.update")
            return idle && drive?.isConnected == true
        case #selector(ejectDrive): return model.canEject(model.selection)
        case #selector(deleteCatalog): return idle && drive?.catalog != nil
        case #selector(revealItem), #selector(openItem): return model.currentRow.map { model.volume(of: $0) != nil } ?? false
        case #selector(showInCatalog): return model.mode == .results && model.currentRow != nil
        case #selector(goUp): return model.canGoUp
        default: return true
        }
    }

    @objc func showSettings() {
        if settings == nil {
            settings = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 600, height: 480), styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
            let hosting = NSHostingView(rootView: SettingsView(model: model, launcher: launcher)); hosting.sizingOptions = [.minSize]
            settings!.title = L("settingsWindow"); settings!.contentView = hosting; settings!.contentMinSize = NSSize(width: 600, height: 480); settings!.isReleasedWhenClosed = false; settings!.center()
        }
        if settings!.isMiniaturized { settings!.deminiaturize(nil) }
        settings!.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
    }
    @objc func showHelp() {
        if helpWindow == nil {
            let text = Bundle.main.url(forResource: "Help", withExtension: "txt").flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? L("help")
            helpWindow = HelpDocument.makeWindow(windowTitle: L("help"), text: text, heading: "DriveLedger")
        }
        helpWindow!.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
    }
    @objc func about() {
        let info = Bundle.main.infoDictionary ?? [:]
        let version = "\(info["CFBundleShortVersionString"] ?? "") (\(info["CFBundleVersion"] ?? ""))"
        NSApp.orderFrontStandardAboutPanel(options: [.applicationName: "DriveLedger", .applicationVersion: version, .credits: NSAttributedString(string: L("aboutDetail"))])
    }
    func add(_ menu: NSMenu, _ title: String, _ action: Selector, _ key: String) { menu.addItem(withTitle: title, action: action, keyEquivalent: key).target = self }
    func buildMenus() {
        let bar = NSMenu(); NSApp.mainMenu = bar
        let app = NSMenu(); let root = NSMenuItem(); root.submenu = app; bar.addItem(root)
        add(app, L("about"), #selector(about), ""); app.addItem(.separator())
        add(app, L("settings"), #selector(showSettings), ","); app.addItem(.separator())
        #if DIRECT_UPDATES && !APP_STORE
        AppUpdates.shared.addMenuItems(to: app)   // 「アップデートを確認…」「アップデートを自動確認」 + separator
        #endif
        let services = NSMenu(title: L("services")); app.addItem(withTitle: L("services"), action: nil, keyEquivalent: "").submenu = services; NSApp.servicesMenu = services
        app.addItem(.separator())
        app.addItem(withTitle: L("hide"), action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        app.addItem(withTitle: L("hideOthers"), action: #selector(NSApplication.hideOtherApplications(_:)), keyEquivalent: "h").keyEquivalentModifierMask = [.command, .option]
        app.addItem(withTitle: L("showAll"), action: #selector(NSApplication.unhideAllApplications(_:)), keyEquivalent: "")
        app.addItem(.separator()); add(app, L("quit"), #selector(quit), "q")
        let file = NSMenu(title: L("fileMenu")); let fileItem = NSMenuItem(title: L("fileMenu"), action: nil, keyEquivalent: ""); fileItem.submenu = file; bar.addItem(fileItem)
        add(file, L("openMainWindow"), #selector(show), "0"); file.addItem(.separator())
        add(file, L("button.update"), #selector(buildCatalog), "r")
        add(file, L("button.eject"), #selector(ejectDrive), "e")
        add(file, L("button.deleteCatalog"), #selector(deleteCatalog), ""); file.addItem(.separator())
        add(file, L("menu.open"), #selector(openItem), "o")
        add(file, L("menu.reveal"), #selector(revealItem), "R")
        add(file, L("menu.showInCatalog"), #selector(showInCatalog), "l")
        add(file, L("menu.goUp"), #selector(goUp), "\u{F700}"); file.addItem(.separator())
        file.addItem(withTitle: L("close"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        let edit = NSMenu(title: L("editMenu")); let editItem = NSMenuItem(title: L("editMenu"), action: nil, keyEquivalent: ""); editItem.submenu = edit; bar.addItem(editItem)
        for (key, action, shortcut) in [("undo", "undo:", "z"), ("redo", "redo:", "z"), ("cut", "cut:", "x"), ("copy", "copy:", "c"), ("paste", "paste:", "v"), ("selectAll", "selectAll:", "a")] {
            edit.addItem(withTitle: L(key), action: Selector(action), keyEquivalent: shortcut)
        }
        edit.item(at: 1)?.keyEquivalentModifierMask = [.command, .shift]   // やり直す ⇧⌘Z
        edit.addItem(.separator()); add(edit, L("menu.find"), #selector(find), "f")
        let windowMenu = NSMenu(title: L("windowMenu")); let windowItem = NSMenuItem(title: L("windowMenu"), action: nil, keyEquivalent: ""); windowItem.submenu = windowMenu; bar.addItem(windowItem)
        windowMenu.addItem(withTitle: L("minimize"), action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "")
        windowMenu.addItem(withTitle: L("zoom"), action: #selector(NSWindow.performZoom(_:)), keyEquivalent: "")
        windowMenu.addItem(.separator())
        windowMenu.addItem(withTitle: L("bringAllToFront"), action: #selector(NSApplication.arrangeInFront(_:)), keyEquivalent: "")
        NSApp.windowsMenu = windowMenu
        let help = NSMenu(title: L("helpMenu")); let helpItem = NSMenuItem(title: L("helpMenu"), action: nil, keyEquivalent: ""); helpItem.submenu = help; bar.addItem(helpItem)
        add(help, L("help"), #selector(showHelp), "?"); HelpLinks.addNoteItem(to: help); NSApp.helpMenu = help
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
MainActor.assumeIsolated {
    let delegate = Delegate(); app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
}
