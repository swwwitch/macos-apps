import AppKit
import SwiftUI
import Carbon

/// The hotkey that shows the main window from any app while DayStrip runs (per Mac). No default.
@MainActor final class AppLauncherHotkey: ObservableObject {
    static let fieldID = "appHotkey"
    private let defaults = UserDefaults.standard
    let keys = HotkeySet(signature: "DySt")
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

/// 修飾キー（設定で選ぶ。既定は shift）の2度押し。修飾キーの監視と回数の読み取りだけなので、アクセシビリティの許可は要らない（押したキーの内容は受け取らない）
@MainActor final class ModifierTapMonitor: ObservableObject {
    static let key = "controlDoubleTap"   // control だけだった頃の名前。オン・オフの設定を引き継ぐ
    var action: (() -> Void)?
    private var monitors: [Any] = []
    private var state = ModifierDoubleTap()
    @Published var enabled = UserDefaults.standard.object(forKey: ModifierTapMonitor.key) as? Bool ?? true {
        didSet { UserDefaults.standard.set(enabled, forKey: Self.key); update() }
    }
    @Published var tapKey = UserDefaults.standard.string(forKey: TapKey.key).flatMap(TapKey.init) ?? .shift {
        didSet { UserDefaults.standard.set(tapKey.rawValue, forKey: TapKey.key); state = ModifierDoubleTap() }
    }
    private var flag: NSEvent.ModifierFlags {
        switch tapKey { case .shift: .shift; case .control: .control; case .option: .option; case .command: .command }
    }
    func update() {
        monitors.forEach(NSEvent.removeMonitor); monitors = []; state = ModifierDoubleTap()
        guard enabled else { return }
        // ほかのアプリを使っているときと、このパネルがキーを受け取っているとき
        if let global = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged, handler: { [weak self] event in
            let flags = event.modifierFlags, time = event.timestamp
            MainActor.assumeIsolated { self?.handle(flags, time) }
        }) { monitors.append(global) }
        if let local = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged, handler: { [weak self] event in
            let flags = event.modifierFlags, time = event.timestamp
            MainActor.assumeIsolated { self?.handle(flags, time) }
            return event
        }) { monitors.append(local) }
    }
    private func handle(_ flags: NSEvent.ModifierFlags, _ time: Double) {
        let held = flags.intersection([.control, .command, .option, .shift, .function])
        let types: [CGEventType] = [.keyDown, .leftMouseDown, .rightMouseDown, .otherMouseDown, .scrollWheel]
        let activity = types.reduce(UInt32(0)) { $0 &+ CGEventSource.counterForEventType(.combinedSessionState, eventType: $1) }
        if state.handle(held.isEmpty ? .none : held == flag ? .target : .other, time: time, activity: activity), HotkeyRecorder.shared.recordingID == nil { action?() }
    }
}

/// 同じ Mac で2つ同時に動かさない（ほぼ同時に開いたときも、ロックを取れた1つだけが続ける）
enum SingleInstance {
    private static var descriptor: Int32 = -1
    static func acquire() -> Bool {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("DayStrip")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        descriptor = open(folder.appendingPathComponent(".lock").path, O_CREAT | O_RDWR, 0o600)
        guard descriptor >= 0 else { return true }
        return flock(descriptor, LOCK_EX | LOCK_NB) == 0
    }
}

@MainActor final class Delegate: NSObject, NSApplicationDelegate {
    private let weather = WeatherStore()
    private let calendar = CalendarStore()
    private let tasks = TaskStore()
    private let inbox = TaskStore(inbox: true)
    private let milestones = MilestoneStore()
    private lazy var outfits = OutfitStore()
    private lazy var weights = WeightStore()
    private lazy var links = TaskLinks(calendar: calendar)
    private lazy var reminder = ReminderCenter(calendar: calendar)
    let launcher = AppLauncherHotkey()
    let doubleTap = ModifierTapMonitor()
    private var strip: StripController!
    var settings: NSWindow?
    var helpWindow: NSWindow?
    var seminars: NSWindow?
    var outfitWindow: NSWindow?
    var weightWindow: NSWindow?
    var isDuplicate = false

    func applicationWillFinishLaunching(_ notification: Notification) {
        StartupWindow.captureLaunch()
        guard !SingleInstance.acquire() else { return }
        isDuplicate = true
        let mine = ProcessInfo.processInfo.processIdentifier
        NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "").first { $0.processIdentifier != mine }?.activate()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { NSApp.terminate(nil) }
    }
    func applicationDidFinishLaunching(_ notification: Notification) {
        StartupWindow.captureLaunch()
        guard !isDuplicate else { return }
        // 上端の表示がいつも出ているので、メニューバーに追加するかどうかは起動時に聞かない
        UserDefaults.standard.register(defaults: ["hoverOpens": true, "hidesFromCapture": true, BackdropStyle.key: BackdropStyle.blur.rawValue, BackdropStyle.opacityKey: BackdropStyle.defaultOpacity, MenuBarClock.key: true, ClearStrip.lightKey: true, ClearStrip.darkKey: true, MenuBarPresence.choiceKey: true])
        // 1.20 までの「次の予定の時刻と件名を表示」を引き継ぐ
        if UserDefaults.standard.object(forKey: CompactMode.key) == nil, UserDefaults.standard.bool(forKey: "compactTitle") { UserDefaults.standard.set(CompactMode.title.rawValue, forKey: CompactMode.key) }
        buildMenus()
        strip = StripController { [unowned self] controller in
            AnyView(StripView(state: controller.state, weather: weather, calendar: calendar, tasks: tasks, inbox: inbox, milestones: milestones,
                              actions: Actions(settings: { [weak self] in self?.showSettings() }, milestones: { [weak self] in self?.showSeminars($0) }, outfits: { [weak self] in self?.openOutfits() }, weights: { [weak self] in self?.openWeights() }, help: { [weak self] in self?.showHelp() }, quit: { NSApp.terminate(nil) }),
                              toggle: { [weak controller] in controller?.click() }, measured: { [weak controller] width, left in DispatchQueue.main.async { controller?.setCompact(width: width, left: left) } },
                              resize: ResizeActions(drag: { [weak controller] in controller?.dragHeight() }, end: { [weak controller] in controller?.endDragHeight() }, reset: { [weak controller] in controller?.resetHeight() }, step: { [weak controller] in controller?.stepHeight($0) }),
                              widths: WidthActions(drag: { [weak controller] in controller?.dragWidth($0, by: $1) }, end: { [weak controller] in controller?.endDragWidth() }, reset: { [weak controller] in controller?.resetWidths() }, step: { [weak controller] in controller?.stepWidth($0, by: $1) })))
        }
        strip.isEditing = { [weak self] in self?.calendar.draft != nil || self?.calendar.jump != nil || self?.tasks.draft != nil || self?.inbox.draft != nil || self?.calendar.moving != nil }
        strip.onSettings = { [weak self] in self?.showSettings() }
        strip.onWidths = { [weak self] in self?.layoutBottom() }
        strip.windows = { [weak self] in self?.auxiliaryWindows ?? [] }
        strip.onUndo = { [weak self] in self?.calendar.undoMove() ?? false }
        strip.cancelEditing = { [weak self] in
            if self?.calendar.confirmsDelete == true { self?.calendar.confirmsDelete = false; return }   // 確認だけをやめて、編集欄に戻る
            self?.calendar.cancelMove(); self?.calendar.cancelDraft(); self?.tasks.cancelAdd(); self?.inbox.cancelAdd() }
        calendar.onEdit = { [weak self] in self?.tasks.cancelAdd(); self?.inbox.cancelAdd(); self?.strip.takeKey() }
        tasks.onEdit = { [weak self] in self?.calendar.cancelDraft(); self?.inbox.cancelAdd(); self?.strip.takeKey() }
        for store in [tasks, inbox] {
            store.calendarName = { [weak self] in self?.calendar.linkCalendar?.title }
            store.addEvent = { [weak self] name, time, id in
                guard let self, let pair = self.calendar.addLinked(name, at: time, taskID: id) else { return false }
                self.links.add(pair); return true
            }
        }
        calendar.onDelete = { [weak self] in self?.links.eventDeleted($0) }
        links.onTrash = { [weak self] in self?.tasks.refresh(); self?.inbox.refresh() }
        inbox.onScheduled = { [weak self] in self?.tasks.refresh() }
        inbox.onEdit = { [weak self] in self?.calendar.cancelDraft(); self?.tasks.cancelAdd(); self?.strip.takeKey() }
        calendar.commitText = { [weak self] in self?.strip.commitText() }
        tasks.commitText = { [weak self] in self?.strip.commitText() }
        inbox.commitText = { [weak self] in self?.strip.commitText() }
        calendar.onJoin = { [weak self] in if let strip = self?.strip, !strip.state.pinned { strip.close() } }
        strip.onKey = { [weak self] in self?.press($0) }
        strip.onDismissList = { [weak self] in guard let self, self.calendar.showsKeys else { return false }; self.calendar.showsKeys = false; return true }
        strip.onSave = { [weak self] in self?.calendar.saveByKey() ?? false }
        calendar.onJump = { [weak self] in self?.strip.takeKey() }
        strip.onOpen = { [weak self] in self?.weather.refreshIfStale(); self?.calendar.checkAccess(); self?.tasks.opened(); self?.inbox.opened(); self?.weights.cloud.refresh(); self?.layoutBottom() }
        strip.onClose = { [weak self] in self?.calendar.forgetMoves(); self?.calendar.cancelDraft(); self?.calendar.showsKeys = false; self?.calendar.showToday(); self?.tasks.cancelAdd(); self?.tasks.closed(); self?.inbox.cancelAdd(); self?.inbox.closed() }   // 次に開いたときは今日から
        launcher.keys.action = { [weak self] _ in self?.strip.toggle() }
        launcher.register()
        // 入力中は、書きかけの予定やタスクを消さないように閉じない
        doubleTap.action = { [weak self] in if let strip = self?.strip, !strip.isEditing() { strip.toggle() } }
        doubleTap.update()
        MenuBarPresence.shared.install(name: "DayStrip", symbol: "calendar.day.timeline.left", show: { [weak self] in self?.show() }, settings: { [weak self] in self?.showSettings() }, help: { [weak self] in self?.showHelp() })
        // 設定・ヘルプを開くと、Dock への表示の切り替えでアプリが前面に出直す。そのたびにパネルを開くと設定に重なるので、設定・ヘルプがあるときは開かない
        AppSwitcherWindowReveal.install { [weak self] in if let self, self.auxiliaryWindows.isEmpty { self.show() } }
        WindowActivationPolicy.install()
        SettingsSync.shared.onImport = { [weak self] in self?.milestones.reload() }
        SettingsSync.shared.start(.init(keys: ["hoverOpens", CompactMode.key, MenuBarClock.key, "hidesFromCapture", PanelTheme.key, ClearStrip.lightKey, ClearStrip.darkKey, "opensFullHeight", BackdropStyle.key, BackdropStyle.opacityKey, "showsMilestones", MilestoneStore.key], prefixes: [], note: L("sync.note"), perMac: L("sync.perMac")))
        let login = LaunchPolicy.isLoginLaunch(NSAppleEventManager.shared().currentAppleEvent)
        calendar.onLayout = { [weak self] in guard let self else { return }; self.strip.setWeek(shown: self.calendar.isWeekShown) }
        tasks.onLayout = { [weak self] in self?.layoutBottom() }
        inbox.onLayout = { [weak self] in self?.layoutBottom() }
        milestones.onLayout = { [weak self] in self?.layoutBottom() }
        layoutBottom()
        tasks.start()
        weights.start()
        strip.start()
        calendar.onReminder = { [weak self] in self?.reminder.changed($0) }
        calendar.onCheck = { [weak self] in self?.reminder.check(); self?.knowsNext = true; self?.updateClock() }
        NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.updateClock() } }
        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.reminder.layout() } }
        calendar.start(); weather.start(); links.start()
        if !login && !StartupWindow.suppressInitialWindow { strip.open(takingKey: true) }   // 自分で開いたときは、すぐ N・P・Esc が効くように
    }

    private func press(_ key: PanelKey) {
        switch key {
        case .next: calendar.moveWeek(1)
        case .previous: calendar.moveWeek(-1)
        case .today: calendar.showToday()
        // 編集欄は「今週の予定」の中に出るので、表示していなければ何もしない
        case .create: if calendar.isWeekShown, !calendar.writableAccounts.isEmpty { calendar.beginDraft() }
        case .edit: if calendar.isWeekShown { calendar.editHovered() }
        case .delete: if calendar.isWeekShown { calendar.editHovered(deleting: true) }
        case .undo: _ = calendar.undoMove()
        case .goTo: calendar.beginJump()
        case .reload: calendar.reloadByKey(); tasks.refresh(); inbox.refresh()
        case .settings: showSettings()
        case .list: calendar.showsKeys = true
        }
    }

    /// 予定を読み終えたか。読む前は「次の予定」の有無がわからない
    private var knowsNext = false
    /// 上端に日付が出ている間は、標準の時計の日付を消す
    private func updateClock() {
        guard knowsNext, !CalendarStore.demo else { return }
        let mode = UserDefaults.standard.string(forKey: CompactMode.key).flatMap(CompactMode.init) ?? .range
        MenuBarClock().setHidden(UserDefaults.standard.bool(forKey: MenuBarClock.key) && mode.showsDate(hasNext: calendar.next != nil))
    }
    func applicationWillTerminate(_ notification: Notification) {
        knowsNext = false   // 控えを消すと設定の変更が通知され、updateClock がもう一度消してしまうため、先に止める
        if !isDuplicate, !CalendarStore.demo { MenuBarClock().setHidden(false) }
    }

    /// 見えている設定・ヘルプ
    private var auxiliaryWindows: [NSWindow] { [settings, helpWindow, seminars, outfitWindow, weightWindow].compactMap { $0 }.filter(\.isVisible) }
    /// このアプリのメインウインドウは、上端のパネル
    @objc func show() { strip?.open(takingKey: true) }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool { show(); return false }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
    @objc func quit() { NSApp.terminate(nil) }

    @objc func showSettings() {
        AppSwitcherWindowReveal.preserveAuxiliaryWindowOnActivation()
        strip.makeWay()
        if settings == nil {
            settings = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 720, height: 680), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
            let hosting = NSHostingView(rootView: SettingsView(weather: weather, calendar: calendar, tasks: tasks, milestones: milestones, openMilestones: { [weak self] in self?.showSeminars(nil) }, reminder: reminder, launcher: launcher, doubleTap: doubleTap)); hosting.sizingOptions = [.minSize]
            settings!.title = L("settingsWindow"); settings!.contentView = hosting; settings!.contentMinSize = NSSize(width: 700, height: 460); settings!.isReleasedWhenClosed = false; settings!.center()
        }
        if settings!.isMiniaturized { settings!.deminiaturize(nil) }
        settings!.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
        settings!.orderFrontRegardless()   // 前面に出る許可が下りなくても、ほかのアプリの後ろに隠さない
        strip.updateLevel()
    }
    /// 下の段：今日のタスク、Things のインボックス、マイルストーン
    private func layoutBottom() {
        let widths = StripState.savedWidths(tasks: tasks.isShown, inbox: tasks.showsInbox, milestones: milestones.enabled)
        if inbox.isActive != tasks.showsInbox { inbox.isActive = tasks.showsInbox; if !inbox.isActive { inbox.cancelAdd() } }
        strip.setBottom(tasks: tasks.isShown, inbox: tasks.showsInbox, milestones: milestones.enabled,
                        rows: max(tasks.schedule != nil || inbox.schedule != nil ? 5 : 0,   // 日時の欄と知らせが収まる高さ
                                  tasks.isShown ? tasks.rows(columns: BottomLayout.columns(widths[0])) : 0, tasks.showsInbox ? inbox.rows(columns: BottomLayout.columns(widths[tasks.isShown ? 1 : 0])) : 0, milestones.enabled ? milestones.upcoming(Date()).count : 0))
    }
    /// セミナー出演予定のデータベース
    private func showSeminars(_ id: String?) {
        AppSwitcherWindowReveal.preserveAuxiliaryWindowOnActivation()
        strip.makeWay()
        if seminars == nil {
            seminars = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1320, height: 620), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
            let hosting = NSHostingView(rootView: SeminarView(store: milestones)); hosting.sizingOptions = [.minSize]
            seminars!.title = L("milestones.tab"); seminars!.contentView = hosting; seminars!.isReleasedWhenClosed = false; seminars!.center()
            seminars!.setFrameAutosaveName("seminars")
        }
        milestones.reveal(id)
        if seminars!.isMiniaturized { seminars!.deminiaturize(nil) }
        seminars!.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
        seminars!.orderFrontRegardless()
        strip.updateLevel()
    }
    @objc func openSeminars() { showSeminars(nil) }
    /// 服装の記録
    @objc func openOutfits() {
        AppSwitcherWindowReveal.preserveAuxiliaryWindowOnActivation()
        strip.makeWay()
        if outfitWindow == nil {
            outfitWindow = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 980, height: 560), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
            let hosting = NSHostingView(rootView: OutfitView(store: outfits)); hosting.sizingOptions = [.minSize]
            outfitWindow!.title = L("outfit.title"); outfitWindow!.contentView = hosting; outfitWindow!.isReleasedWhenClosed = false; outfitWindow!.center()
            outfitWindow!.setFrameAutosaveName("outfits")
        }
        if outfitWindow!.isMiniaturized { outfitWindow!.deminiaturize(nil) }
        outfitWindow!.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
        outfitWindow!.orderFrontRegardless()
        strip.updateLevel()
    }
    /// 体重の記録
    @objc func openWeights() {
        AppSwitcherWindowReveal.preserveAuxiliaryWindowOnActivation()
        strip.makeWay()
        if weightWindow == nil {
            weightWindow = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 960, height: 940), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
            let hosting = NSHostingView(rootView: WeightView(store: weights, cloud: weights.cloud)); hosting.sizingOptions = [.minSize]
            weightWindow!.title = L("weight.title"); weightWindow!.contentView = hosting; weightWindow!.isReleasedWhenClosed = false; weightWindow!.center()
            weightWindow!.setFrameAutosaveName("weights2")   // 1.47 でグラフを高くしたので、前の大きさを引き継がない
        }
        if weightWindow!.isMiniaturized { weightWindow!.deminiaturize(nil) }
        weights.cloud.refresh()
        weightWindow!.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
        weightWindow!.orderFrontRegardless()
        strip.updateLevel()
    }
    @objc func showHelp() {
        AppSwitcherWindowReveal.preserveAuxiliaryWindowOnActivation()
        strip.makeWay()
        if helpWindow == nil {
            let text = Bundle.main.url(forResource: "Help", withExtension: "txt").flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? L("help")
            helpWindow = HelpDocument.makeWindow(windowTitle: L("help"), text: text, heading: "DayStrip")
        }
        if helpWindow!.isMiniaturized { helpWindow!.deminiaturize(nil) }
        helpWindow!.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
        helpWindow!.orderFrontRegardless()
        strip.updateLevel()
    }
    @objc func about() {
        let info = Bundle.main.infoDictionary ?? [:]
        let version = "\(info["CFBundleShortVersionString"] ?? "") (\(info["CFBundleVersion"] ?? ""))"
        NSApp.orderFrontStandardAboutPanel(options: [.applicationName: "DayStrip", .applicationVersion: version, .credits: NSAttributedString(string: L("aboutDetail"))])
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
        add(file, L("openMainWindow"), #selector(show), "0"); add(file, L("seminar.menu"), #selector(openSeminars), ""); add(file, L("outfit.open"), #selector(openOutfits), ""); add(file, L("weight.open"), #selector(openWeights), ""); file.addItem(.separator())
        file.addItem(withTitle: L("close"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        let edit = NSMenu(title: L("editMenu")); let editItem = NSMenuItem(title: L("editMenu"), action: nil, keyEquivalent: ""); editItem.submenu = edit; bar.addItem(editItem)
        for (key, action, shortcut) in [("undo", "undo:", "z"), ("redo", "redo:", "z"), ("cut", "cut:", "x"), ("copy", "copy:", "c"), ("paste", "paste:", "v"), ("selectAll", "selectAll:", "a")] {
            edit.addItem(withTitle: L(key), action: Selector(action), keyEquivalent: shortcut)
        }
        edit.item(at: 1)?.keyEquivalentModifierMask = [.command, .shift]   // やり直す ⇧⌘Z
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
app.setActivationPolicy(.accessory)
MainActor.assumeIsolated {
    let delegate = Delegate(); app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
}
