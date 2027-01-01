import AppKit
import SwiftUI

/// 画面上端の中央に出す黒いパネル。閉じているときはメニューバーの高さの小さな表示、開くと3つの欄を出す
@MainActor final class StripState: ObservableObject {
    @Published var isOpen = false
    @Published var pinned = UserDefaults.standard.bool(forKey: "pinned") { didSet { UserDefaults.standard.set(pinned, forKey: "pinned") } }
    @Published var barHeight: CGFloat = 24
    @Published var notchWidth: CGFloat = 0
    @Published var compactWidth: CGFloat = 200
    /// ノッチの左側の中身の幅
    @Published var compactLeft: CGFloat = 0
    static let compactPadding: CGFloat = 14, notchMargin: CGFloat = 6
    /// 閉じているときの表示を、画面の中央からずらす幅。左右の中身の幅が違っても、間がノッチに重なるように
    var compactShift: CGFloat {
        guard notchWidth > 0 else { return 0 }
        let left = Self.compactPadding + compactLeft, right = compactWidth - left - notchWidth - Self.notchMargin * 2
        return (right - left) / 2
    }
    /// ウインドウは、いつも画面の中央に置く。ずらした表示が入る幅にする
    var compactWindow: CGFloat { ceil(compactWidth + abs(compactShift) * 2) }
    @Published var showsWeek = false
    @Published var weekHeight = CGFloat(WeekLayout.defaultHeight)
    @Published var showsTasks = false
    @Published var showsMilestones = false
    @Published var tasksHeight: CGFloat = 96
    @Published var showsInbox = false
    /// ドラッグ中の、下の段の欄の幅
    @Published var movingWidths: [Double]?
    /// 欄の幅の比は、並ぶ欄の組み合わせごとに残す
    static func widthsKey(tasks: Bool, inbox: Bool, milestones: Bool) -> String { "bottomWidths." + (tasks ? "t" : "") + (inbox ? "i" : "") + (milestones ? "m" : "") }
    static func savedWidths(tasks: Bool, inbox: Bool, milestones: Bool) -> [Double] {
        BottomLayout.widths(UserDefaults.standard.array(forKey: widthsKey(tasks: tasks, inbox: inbox, milestones: milestones)) as? [Double], count: [tasks, inbox, milestones].filter { $0 }.count, total: Double(cards.width))
    }
    var bottomWidths: [Double] { movingWidths ?? Self.savedWidths(tasks: showsTasks, inbox: showsInbox, milestones: showsMilestones) }
    static let cards = CGSize(width: 988, height: 196)
    var openSize: CGSize { CGSize(width: Self.cards.width + 24, height: barHeight + Self.cards.height + 12 + (showsWeek ? weekHeight + 8 : 0) + (showsTasks || showsMilestones ? tasksHeight + 8 : 0)) }
}

private final class StripHost: NSHostingView<AnyView> {
    var hover: ((Bool) -> Void)?
    /// 閉じているときの、表示のない側の幅。カーソルを合わせても開かない
    var blank: (left: CGFloat, right: CGFloat) = (0, 0) { didSet { if blank != oldValue { updateTrackingAreas() } } }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        for area in trackingAreas where area.owner === self && area.userInfo?["strip"] != nil { removeTrackingArea(area) }
        let rect = NSRect(x: blank.left, y: 0, width: max(0, bounds.width - blank.left - blank.right), height: bounds.height)
        addTrackingArea(NSTrackingArea(rect: rect, options: [.mouseEnteredAndExited, .activeAlways], owner: self, userInfo: ["strip": true]))
    }
    override func mouseEntered(with event: NSEvent) { super.mouseEntered(with: event); hover?(true) }
    override func mouseExited(with event: NSEvent) { super.mouseExited(with: event); hover?(false) }
}

private final class StripWindow: NSPanel {
    var cancel: (() -> Void)?
    var press: ((PanelKey) -> Void)?
    /// ショートカットの一覧を出していれば、消して true
    var dismissList: (() -> Bool)?
    /// 編集中の予定があれば、保存して true
    var save: (() -> Bool)?
    var isEditing: (() -> Bool)?
    var setBackdrop: ((BackdropStyle) -> Void)?
    var undo: (() -> Bool)?
    var settings: (() -> Void)?
    override var canBecomeKey: Bool { true }
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if let setBackdrop, let style = BackdropStyle.shortcut(event) { setBackdrop(style); return true }
        // ⌘,：メニュー任せにすると、かな入力などで「、」になったときに届かない
        if let settings, SettingsShortcut.matches(event) { settings(); return true }
        // ⌘Z：予定のドラッグを取り消す。入力中は、文字の取り消しに使う
        if event.type == .keyDown, isEditing?() != true, event.modifierFlags.intersection([.command, .shift, .option, .control]) == .command, event.charactersIgnoringModifiers?.lowercased() == "z", undo?() == true { return true }
        // ⌘S：編集中の予定を保存
        if event.type == .keyDown, event.modifierFlags.intersection([.command, .shift, .option, .control]) == .command, PanelKey.from(characters: event.charactersIgnoringModifiers ?? "", keyCode: event.keyCode, shift: false) == .settings, save?() == true { return true }
        return super.performKeyEquivalent(with: event)
    }
    override var canBecomeMain: Bool { false }
    /// 修飾キーなしのショートカット（PanelKey）。日本語入力がオンでも効くよう、変換に渡る前に受ける
    override func sendEvent(_ event: NSEvent) {
        if event.type == .keyDown, event.modifierFlags.intersection([.command, .control, .option]).isEmpty {
            if dismissList?() == true { return }
            // 日本語入力の変換中の Esc は、変換の取り消しに使う
            let isComposing = (firstResponder as? NSTextView)?.hasMarkedText() == true
            if event.keyCode == 53, !isComposing { cancel?(); return }   // Esc：中身の SwiftUI からは cancelOperation が届かない
            if isEditing?() != true, let key = PanelKey.from(characters: event.charactersIgnoringModifiers ?? "", keyCode: event.keyCode, shift: event.modifierFlags.contains(.shift)) {
                if !event.isARepeat || key.repeats { press?(key) }
                return
            }
        }
        super.sendEvent(event)
    }
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }   // メニューバーに重ねる
}

@MainActor final class StripController {
    let state = StripState()
    private var panel = StripWindow(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    private var pending: DispatchWorkItem?
    private var shrink: DispatchWorkItem?
    private var outside: Any?
    private var hiddenFromCapture = false
    private var started = false
    private let backdrop = Backdrop()
    /// 開いている間にほかのアプリへ移ったら、次に開くまで背景を覆わない
    private var leftForOtherApp = false
    var onKey: ((PanelKey) -> Void)?
    var onDismissList: (() -> Bool)?
    var onSave: (() -> Bool)?
    /// 高さを変えるドラッグの始まり
    private var resize: (mouse: CGFloat, height: CGFloat)?
    /// 下の段の境目のドラッグを始めたときの幅
    private var widthsAtStart: [Double]?
    /// 欄の幅が変わると、タスクの列の数と段の高さも変わる
    var onWidths: (() -> Void)?
    /// 「画面の高さいっぱいで開く」のとき、開いている間だけ使う、ドラッグで変えた高さ
    private var heightWhileOpen: CGFloat?
    private var opensFullHeight: Bool { UserDefaults.standard.bool(forKey: "opensFullHeight") }
    /// 上端の高さとノッチの幅。ノッチがなければ0（試験で差し替える）
    var notch: (NSScreen) -> (height: CGFloat, width: CGFloat) = { screen in
        guard screen.safeAreaInsets.top > 0 else { return (0, 0) }
        guard let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea else { return (screen.safeAreaInsets.top, 200) }
        return (screen.safeAreaInsets.top, max(0, right.minX - left.maxX))
    }
    var mouseY: () -> CGFloat = { NSEvent.mouseLocation.y }   // 試験で差し替える
    /// 予定を入力中か。入力中は、カーソルが外れても閉じず、キーも返さない
    var isEditing: () -> Bool = { false }
    var cancelEditing: (() -> Void)?
    var onUndo: (() -> Bool)?
    var onSettings: (() -> Void)?
    var onOpen: (() -> Void)?
    var onClose: (() -> Void)?
    /// 見えている設定・ヘルプのウインドウ
    var windows: () -> [NSWindow] = { [] }
    /// ピンで開いたまま、設定・ヘルプと同じ重なりにあるとき
    private var isBehind: Bool { panel.level == .normal }
    /// 設定・ヘルプを開いたときから、カーソルが上端の表示に乗ったままか。外れるまでは、乗っていても開かない
    private var staysInside = false

    init(content: (StripController) -> AnyView) {
        configure(panel)
        let host = StripHost(rootView: content(self))
        host.sizingOptions = []
        host.hover = { [weak self] in self?.hover($0) }
        panel.contentView = host
        backdrop.clicked = { [weak self] in guard let self, !self.state.pinned, !self.isEditing() else { return }; self.close() }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { [weak self] note in
            let other = (note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.processIdentifier != ProcessInfo.processInfo.processIdentifier
            MainActor.assumeIsolated { guard let self, other, self.state.isOpen else { return }; self.leftForOtherApp = true; self.updateBackdrop() }
        }
        for name in [NSWindow.willCloseNotification, NSWindow.didMiniaturizeNotification, NSWindow.didDeminiaturizeNotification] {
            // 閉じる通知は、見えなくなる前に届く
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in DispatchQueue.main.async { self?.updateLevel() } }
        }
        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.layout() } }
    }

    private func configure(_ panel: StripWindow) {
        panel.isOpaque = false; panel.backgroundColor = .clear; panel.hasShadow = false
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]   // フルスクリーンのアプリには重ねない
        panel.hidesOnDeactivate = false; panel.becomesKeyOnlyIfNeeded = true; panel.isReleasedWhenClosed = false
        panel.appearance = PanelTheme.current.appearance
        panel.title = "DayStrip"
        panel.cancel = { [weak self] in guard let self else { return }; self.isEditing() ? self.cancelEditing?() : self.close() }
        panel.isEditing = { [weak self] in self?.isEditing() ?? false }
        panel.setBackdrop = { [weak self] style in
            guard let self, self.state.isOpen else { return }
            self.leftForOtherApp = false
            UserDefaults.standard.set(style.rawValue, forKey: BackdropStyle.key)
            self.updateBackdrop()
        }
        panel.settings = { [weak self] in self?.onSettings?() }
        panel.undo = { [weak self] in self?.onUndo?() ?? false }
        panel.press = { [weak self] in if let self, self.state.isOpen { self.onKey?($0) } }
        panel.dismissList = { [weak self] in self?.onDismissList?() ?? false }
        panel.save = { [weak self] in self?.onSave?() ?? false }
    }

    func start() {
        state.isOpen = state.pinned
        layout()
        started = true
        updateCapture()
        CaptureWatch.start { [weak self] in self?.updateCapture() }
        NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.updateCapture(); self?.updateBackdrop(); self?.updateTheme(); self?.updateHeight() } }   // ピンの切り替えもここに届く
        if state.isOpen { onOpen?() }
    }

    private func updateHeight() {
        guard started, resize == nil else { return }
        let before = state.weekHeight
        fitWeek()
        if state.isOpen, state.weekHeight != before { place() }
    }
    private func updateTheme() {
        let appearance = PanelTheme.current.appearance
        if panel.appearance?.name != appearance?.name { panel.appearance = appearance }
    }
    /// パネルはふだん、どのウインドウよりも手前。ピンで開いたまま設定・ヘルプを出している間だけ同じ重なりにして、クリックした方を手前にする
    func updateLevel() {
        let shown = windows()
        let behind = state.isOpen && state.pinned && !shown.isEmpty
        guard behind != isBehind else { return }
        panel.level = behind ? .normal : .statusBar
        if behind, let last = shown.max(by: { $0.orderedIndex < $1.orderedIndex }) { panel.order(.below, relativeTo: last.windowNumber) }
    }
    /// 設定・ヘルプを出す直前に呼ぶ。ピンで開いたままなら閉じない
    func makeWay() {
        if state.isOpen, !state.pinned { staysInside = true; close() } else { staysInside = !state.isOpen && mouseInside }
    }

    /// ピンで開いたままのときは、ほかの作業ができるように、ぼかしも黒も出さない
    private func updateBackdrop() {
        guard started else { return }
        updateLevel()
        let shown = state.isOpen && !state.pinned && !leftForOtherApp && BackdropStyle.current != .none
        shown ? backdrop.show(below: panel) : backdrop.hide()
    }

    /// 閉じているときの上端の表示を、録画・スクリーンショットに写さない。開いたパネルは写す。
    /// スクリーンショットは sharingType で除き（画面には出たまま）、録画中は表示そのものを消す（CaptureWatch を参照）
    private func updateCapture() {
        guard started else { return }
        let hidden = !state.isOpen && shrink == nil && UserDefaults.standard.bool(forKey: "hidesFromCapture")
        if hidden != hiddenFromCapture { hiddenFromCapture = hidden; replacePanel() }
        let visible = !(hidden && CaptureWatch.isRecording)
        if visible != panel.isVisible { visible ? panel.orderFrontRegardless() : panel.orderOut(nil) }
    }
    /// 一度 .none から .readOnly にしたウインドウは .none に戻せない（macOS 26、実測）ので、切り替えのたびに新しいウインドウへ中身を移す
    private func replacePanel() {
        let old = panel, next = StripWindow(contentRect: old.frame, styleMask: old.styleMask, backing: .buffered, defer: false)
        configure(next)
        next.sharingType = hiddenFromCapture ? .none : .readOnly
        let host = old.contentView, wasVisible = old.isVisible, wasKey = old.isKeyWindow
        old.contentView = nil
        next.contentView = host
        next.setFrame(old.frame, display: true)
        panel = next
        if wasVisible { next.orderFrontRegardless() }
        if wasKey { next.makeKey() }
        old.orderOut(nil)
    }

    /// メニューバーのあるディスプレイ
    private var screen: NSScreen? { NSScreen.screens.first }

    func layout() {
        guard let screen else { return }
        let notch = notch(screen)
        // メニューバーを自動で隠す設定では、visibleFrame との差が0になる
        state.barHeight = max(24, notch.height, screen.frame.maxY - screen.visibleFrame.maxY - 1)
        state.notchWidth = notch.width
        fitWeek()
        place()
        backdrop.rebuild(below: panel)
    }
    /// 利用者が決めた高さ（なければ初期値）を、タスクの段まで画面に入る範囲に収める。決めた高さは、小さい画面で縮めても残す
    private func fitWeek(_ choice: CGFloat? = nil) {
        guard let screen else { return }
        let others = state.barHeight + StripState.cards.height + 12 + 8 + (state.showsTasks || state.showsMilestones ? state.tasksHeight + 8 : 0)
        let saved = UserDefaults.standard.double(forKey: "weekHeight")
        let wanted = (choice ?? heightWhileOpen).map(Double.init) ?? (opensFullHeight ? .infinity : saved > 0 ? saved : nil)
        let height = CGFloat(WeekLayout.height(choice: wanted, available: screen.frame.height - others - 12)).rounded()
        if height != state.weekHeight { state.weekHeight = height }
    }
    /// 下端のドラッグで、週の表の高さを変える。上端は動かない
    func dragHeight() {
        let mouse = mouseY()
        if resize == nil { resize = (mouse, state.weekHeight) }
        fitWeek(resize!.height + resize!.mouse - mouse); place()
    }
    func endDragHeight() {
        guard let start = resize else { return }
        resize = nil
        guard state.weekHeight != start.height else { return }   // 押しただけ
        keepHeight()
    }
    private func keepHeight() {
        if opensFullHeight { heightWhileOpen = state.weekHeight } else { UserDefaults.standard.set(Double(state.weekHeight), forKey: "weekHeight") }
    }
    func stepHeight(_ delta: CGFloat) {
        fitWeek(state.weekHeight + delta); place()
        keepHeight()
    }
    /// 下の段の境目のドラッグで、両側の欄の幅を変える
    func dragWidth(_ edge: Int, by delta: CGFloat) {
        if widthsAtStart == nil { widthsAtStart = state.bottomWidths }
        state.movingWidths = BottomLayout.moved(widthsAtStart!, edge: edge, by: Double(delta))
    }
    func endDragWidth() {
        guard let start = widthsAtStart else { return }
        widthsAtStart = nil
        if let widths = state.movingWidths, widths != start { UserDefaults.standard.set(widths, forKey: widthsKey) }   // 押しただけなら残さない
        state.movingWidths = nil
        onWidths?()
        if !mouseInside { hover(false) }
    }
    func stepWidth(_ edge: Int, by delta: CGFloat) { UserDefaults.standard.set(BottomLayout.moved(state.bottomWidths, edge: edge, by: Double(delta)), forKey: widthsKey); state.objectWillChange.send(); onWidths?() }
    func resetWidths() { widthsAtStart = nil; UserDefaults.standard.removeObject(forKey: widthsKey); state.movingWidths = nil; state.objectWillChange.send(); onWidths?() }
    private var widthsKey: String { StripState.widthsKey(tasks: state.showsTasks, inbox: state.showsInbox, milestones: state.showsMilestones) }
    func resetHeight() { resize = nil; heightWhileOpen = nil; UserDefaults.standard.removeObject(forKey: "weekHeight"); fitWeek(); place() }

    func setCompact(width: CGFloat?, left: CGFloat?) {
        let width = width ?? state.compactWidth, left = left ?? state.compactLeft
        guard abs(width - state.compactWidth) > 0.5 || abs(left - state.compactLeft) > 0.5 else { return }
        state.compactWidth = width; state.compactLeft = left
        if !state.isOpen, shrink == nil { place() }
    }
    func setWeek(shown: Bool) {
        guard shown != state.showsWeek else { return }
        state.showsWeek = shown
        if state.isOpen { place() }
    }
    func setBottom(tasks: Bool, inbox: Bool, milestones: Bool, rows: Int) {
        // 5行までは収まる高さ。それより多いときは、続きがあるとわかるよう半行のぞかせてスクロール
        let height = (50 + 23 * (rows > 5 ? 5.5 : CGFloat(max(2, rows)))).rounded()
        guard tasks != state.showsTasks || inbox != state.showsInbox || milestones != state.showsMilestones || height != state.tasksHeight else { return }
        state.showsTasks = tasks; state.showsInbox = inbox; state.showsMilestones = milestones; state.tasksHeight = height
        fitWeek()
        if state.isOpen { place() }
    }
    private func place() {
        guard let screen else { return }
        let size = state.isOpen ? state.openSize : CGSize(width: state.compactWindow, height: state.barHeight)
        let width = min(size.width, screen.frame.width)
        panel.setFrame(NSRect(x: (screen.frame.midX - width / 2).rounded(), y: screen.frame.maxY - size.height, width: width, height: size.height), display: true)
        updateBlank()
    }
    private func updateBlank() {
        let shift = state.isOpen || shrink != nil ? 0 : state.compactShift
        (panel.contentView as? StripHost)?.blank = (max(0, shift * 2), max(0, -shift * 2))
    }

    // MARK: 開閉

    private func hover(_ inside: Bool) {
        pending?.cancel(); pending = nil
        if !inside, !mouseInside { staysInside = false }
        guard resize == nil, widthsAtStart == nil, !isBehind else { return }   // 高さや幅を変えている間は、カーソルが外れても閉じない。設定・ヘルプを出している間は、キーを取らない
        if inside, !state.isOpen {
            guard UserDefaults.standard.bool(forKey: "hoverOpens"), !staysInside, !Self.holdsOption else { return }   // option＋クリックの途中では開かない
            // 通り過ぎただけでは開かない
            later(0.18) { [weak self] in if self?.mouseInside == true, !Self.holdsOption { self?.open(takingKey: true) } }
        } else if inside, !panel.isKeyWindow {
            // カーソルがパネルの上にある間だけ、キーを受け取る
            later(0.18) { [weak self] in if let self, self.state.isOpen, self.mouseInside { self.panel.makeKey() } }
        } else if !inside, state.isOpen, !isEditing() {
            if state.pinned { releaseKey() } else { closeSoon() }
        }
    }
    private func closeSoon() {
        guard !state.pinned else { return }
        later(0.35) { [weak self] in
            guard let self, self.state.isOpen, !self.state.pinned, !self.mouseInside, !self.isEditing(), self.resize == nil, self.widthsAtStart == nil else { return }
            self.close()
        }
    }
    private func later(_ delay: Double, _ work: @escaping @MainActor () -> Void) {
        let item = DispatchWorkItem { MainActor.assumeIsolated { work() } }
        pending = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }
    private var mouseInside: Bool {
        var frame = panel.frame
        if let blank = (panel.contentView as? StripHost)?.blank { frame.origin.x += blank.left; frame.size.width -= blank.left + blank.right }
        return frame.insetBy(dx: -2, dy: -2).contains(NSEvent.mouseLocation)
    }

    /// 変換中の文字を確定し、日本語入力の側にも残さない（残すと次の入力に混ざる）
    func commitText() {
        guard let text = panel.firstResponder as? NSTextView, text.hasMarkedText() else { return }
        text.unmarkText(); text.inputContext?.discardMarkedText()
    }
    func takeKey() { if state.isOpen { panel.makeKey() } }
    private static var holdsOption: Bool { NSEvent.modifierFlags.contains(.option) }
    /// 閉じているときの表示のクリック。option を押していれば、開かずに表示を切り替える
    func click() {
        guard !state.isOpen, NSApp.currentEvent?.modifierFlags.contains(.option) == true || Self.holdsOption else { toggle(); return }
        staysInside = true   // 幅が変わっても、カーソルが外れるまで開かない
        let mode = UserDefaults.standard.string(forKey: CompactMode.key).flatMap(CompactMode.init) ?? .range
        UserDefaults.standard.set(mode.next.rawValue, forKey: CompactMode.key)
    }
    func toggle() { state.isOpen ? close() : open(takingKey: true) }

    /// takingKey：キー操作で開いたとき。Esc で閉じられるようにする
    func open(takingKey: Bool = false) {
        pending?.cancel(); shrink?.cancel(); shrink = nil
        staysInside = false
        if !state.isOpen {
            leftForOtherApp = false
            heightWhileOpen = nil; fitWeek()
            onOpen?()
            // 先にウインドウを広げ、中身だけを動かす
            let size = state.openSize
            if let screen { let width = min(size.width, screen.frame.width); panel.setFrame(NSRect(x: (screen.frame.midX - width / 2).rounded(), y: screen.frame.maxY - size.height, width: width, height: size.height), display: true) }
            withAnimation(Self.animation) { state.isOpen = true }
            updateBlank()
            updateCapture()
            updateBackdrop()
            // ほかの場所をクリックしたら閉じる（マウスの監視に権限は要らない）
            if outside == nil {
                outside = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
                    MainActor.assumeIsolated { guard let self, !self.state.pinned, !self.mouseInside, !self.isEditing() else { return }; self.close() }
                }
            }
        }
        panel.orderFrontRegardless()
        if takingKey || mouseInside { panel.makeKey() }   // カーソルの真下に開くと mouseEntered が来ない
    }
    func close() {
        pending?.cancel(); pending = nil
        guard state.isOpen else { return }
        endDragHeight(); widthsAtStart = nil; state.movingWidths = nil
        if let outside { NSEvent.removeMonitor(outside) }; outside = nil
        withAnimation(Self.animation) { state.isOpen = false }
        state.pinned = false   // 閉じてから外す（先に外すと、一瞬背景が覆われる）
        updateBackdrop()
        releaseKey()
        let item = DispatchWorkItem { [weak self] in MainActor.assumeIsolated { self?.shrink = nil; self?.place(); if self?.mouseInside == false { self?.staysInside = false }; self?.updateCapture(); self?.onClose?() } }
        shrink = item
        DispatchQueue.main.asyncAfter(deadline: .now() + (Self.animation == nil ? 0 : 0.32), execute: item)
    }
    /// 元のアプリにキー入力を返す
    private func releaseKey() {
        guard panel.isKeyWindow else { return }
        panel.resignKey(); panel.orderOut(nil); panel.orderFrontRegardless()
    }
    static var animation: Animation? { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? nil : .snappy(duration: 0.28) }
}
