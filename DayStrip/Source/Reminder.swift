import AppKit
import SwiftUI

/// 予定の〓分前に、画面全体（全ディスプレイ）へ表示する
@MainActor final class ReminderCenter: ObservableObject {
    @Published var enabled = UserDefaults.standard.bool(forKey: "reminderEnabled") { didSet { UserDefaults.standard.set(enabled, forKey: "reminderEnabled"); if !enabled { close() }; check() } }
    @Published private(set) var minutes = Reminder.minutes(UserDefaults.standard.object(forKey: "reminderMinutes") as? Int)
    @Published private(set) var shown: [DayEvent] = []
    private let calendar: CalendarStore
    /// 一度知らせた予定。時刻が変わると ID も変わるので、もう一度知らせる
    private var done = Set<String>()
    private var isSample = false
    private var windows: [ReminderWindow] = []
    private weak var before: NSWindow?
    private var openedAt = 0.0
    /// 表示中だけ Esc を受ける。ほかのアプリがキーを受け取っていても閉じられるように（許可は要らない）
    private let escape = HotkeySet(signature: "DyEs")
    var now: () -> Date = { Date() }   // 試験で差し替える
    /// 録画・画面共有の間は、予定が写らないように出さない（上端の表示と同じ設定に従う）
    var isHeld: () -> Bool = { UserDefaults.standard.bool(forKey: "hidesFromCapture") && CaptureWatch.isRecording }

    init(calendar: CalendarStore) {
        self.calendar = calendar
        escape.action = { [weak self] _ in self?.pressEscape() }
    }
    /// 直前まで打っていた Esc で閉じないよう、少しの間は受け流す
    private func pressEscape() { if !windows.isEmpty, ProcessInfo.processInfo.systemUptime - openedAt > 0.7 { close() } }

    func setMinutes(_ value: Int) {
        let value = Reminder.minutes(value)
        guard value != minutes else { return }
        minutes = value; UserDefaults.standard.set(value, forKey: "reminderMinutes")
        check()
    }
    /// 予定を読み直したとき、分の変わり目、録画の開始・終了のときに呼ぶ
    func check() {
        let now = now()
        if !shown.isEmpty {
            // 消えた・動いた予定と、始まってしばらくたった予定は下げる
            let ids = Set(calendar.coming.map(\.id))
            let kept = shown.filter { (isSample || ids.contains($0.id)) && now < $0.start.addingTimeInterval(Reminder.stays) }
            if kept != shown { shown = kept }
            if isHeld(), !isSample { done.subtract(shown.map(\.id)); shown = [] }
            if shown.isEmpty { close() }
        }
        guard enabled, !isHeld() else { return }
        let due = Reminder.due(calendar.coming, at: now, done: done) { Reminder.effective(self.calendar.reminder(for: $0), standard: self.minutes) }
        guard !due.isEmpty else { return }
        done.formUnion(due.map(\.id))
        if isSample { close() }   // 見本のウインドウは写るので、作り直す
        show(shown + due)
    }
    /// 予定ごとの分を変えたとき。新しい時刻がこれからなら、もう一度知らせる
    func changed(_ event: DayEvent) {
        if let minutes = Reminder.effective(calendar.reminder(for: event), standard: minutes), event.start.addingTimeInterval(-Double(minutes) * 60) > now() { done.remove(event.id) }
        check()
    }
    /// 設定の［表示を試す］
    func showSample() {
        let start = now().addingTimeInterval(Double(minutes) * 60)
        show([DayEvent(id: "sample", title: L("reminder.sample"), start: start, end: start.addingTimeInterval(3600), isAllDay: false)], sample: true)
    }
    func show(_ events: [DayEvent], sample: Bool = false) {
        if sample { close() }
        isSample = sample
        shown = events.sorted { $0.start < $1.start }
        if windows.isEmpty { before = NSApp.keyWindow; openedAt = ProcessInfo.processInfo.systemUptime; build(); escape.register(1, KeyCombo(code: 53, modifiers: 0)) }
        NSAccessibility.post(element: NSApp as Any, notification: .announcementRequested, userInfo: [.announcement: events.map(\.title).joined(separator: ", "), .priority: NSAccessibilityPriorityLevel.high.rawValue])
    }
    func join(_ event: DayEvent) { close(); calendar.join(event) }
    func close() {
        shown = []; isSample = false
        escape.unregisterAll()
        guard !windows.isEmpty else { return }
        for window in windows { window.orderOut(nil) }
        windows = []
        if let before, before.isVisible { before.makeKey() }
        before = nil
    }
    /// ディスプレイの構成が変わったとき
    func layout() { guard !windows.isEmpty, windows.map(\.frame) != NSScreen.screens.map(\.frame) else { return }; for window in windows { window.orderOut(nil) }; build() }

    private func build() {
        windows = NSScreen.screens.map { screen in
            let window = ReminderWindow(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            window.isOpaque = false; window.hasShadow = false; window.backgroundColor = NSColor.black.withAlphaComponent(0.8)
            window.level = .screenSaver
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]   // フルスクリーンのアプリにも重ねる
            window.hidesOnDeactivate = false; window.isReleasedWhenClosed = false; window.animationBehavior = .none
            window.appearance = NSAppearance(named: .darkAqua)
            window.title = "DayStrip"
            if !isSample, UserDefaults.standard.bool(forKey: "hidesFromCapture") { window.sharingType = .none }   // ［表示を試す］は、スクリーンショットに写せるように
            let host = NSHostingView(rootView: ReminderView(center: self)); host.sizingOptions = []
            window.contentView = host
            window.setFrame(screen.frame, display: true)
            Backdrop.blur(window)
            // 直前まで打っていたキーで閉じないよう、少しの間は受け流す
            window.pressed = { [weak self] event in
                guard let self, ProcessInfo.processInfo.systemUptime - self.openedAt > 0.7 else { return false }
                if event.keyCode == 53 { self.pressEscape(); return false }
                return event.keyCode == 48 || event.keyCode == 49   // Tab と Space：ボタンの選択
            }
            window.orderFrontRegardless()
            return window
        }
        (windows.first { $0.frame.contains(NSEvent.mouseLocation) } ?? windows.first)?.makeKey()
    }
}

private final class ReminderWindow: NSPanel {
    /// キーを中身に渡すなら true
    var pressed: ((NSEvent) -> Bool)?
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }   // メニューバーも覆う
    override func sendEvent(_ event: NSEvent) {
        if event.type == .keyDown, pressed?(event) != true { return }
        super.sendEvent(event)
    }
}

struct ReminderView: View {
    @ObservedObject var center: ReminderCenter
    private let limit = 3
    var body: some View {
        let events = center.shown.prefix(limit), isSingle = center.shown.count == 1
        VStack(spacing: isSingle ? 56 : 40) {
            TimelineView(.periodic(from: .now, by: 1)) { _ in
                VStack(spacing: 44) { ForEach(events) { row($0, isSingle) } }
            }
            if center.shown.count > limit { Text(LF("week.more", center.shown.count - limit)).font(.system(size: 20)).foregroundStyle(.white.opacity(0.75)) }
            ReminderButton(title: L("edit.close"), hint: "esc") { center.close() }
        }
        .padding(60).frame(maxWidth: .infinity, maxHeight: .infinity).foregroundStyle(.white)
    }
    private func row(_ event: DayEvent, _ isSingle: Bool) -> some View {
        VStack(spacing: isSingle ? 18 : 10) {
            Text(status(event)).font(.system(size: isSingle ? 34 : 22, weight: .bold)).foregroundStyle(mustard)
            Text(event.title).font(.system(size: isSingle ? 72 : 40, weight: .bold)).multilineTextAlignment(.center).lineLimit(isSingle ? 3 : 2).minimumScaleFactor(0.5)
            HStack(spacing: 12) {
                Capsule().fill(Color(rgb: event.color)).frame(width: 6, height: isSingle ? 28 : 20)
                Text(verbatim: "\(event.start.formatted(date: .omitted, time: .shortened))–\(event.end.formatted(date: .omitted, time: .shortened))").monospacedDigit()
                if let place = event.location, !place.isEmpty { Text(place).lineLimit(1).foregroundStyle(.white.opacity(0.75)) }
            }.font(.system(size: isSingle ? 28 : 20, weight: .medium))
            if event.meeting != nil {
                ReminderButton(title: L("join.meeting"), symbol: "video.fill", isMain: true) { center.join(event) }.padding(.top, isSingle ? 14 : 4)
            }
        }.frame(maxWidth: 1100)
    }
    private func status(_ event: DayEvent) -> String {
        let left = Reminder.minutesLeft(until: event.start, at: center.now())
        return left > 0 ? LF("reminder.in", left) : L("reminder.started")
    }
}

private struct ReminderButton: View {
    let title: String
    var symbol: String?
    var hint: String?
    var isMain = false
    let action: () -> Void
    @State private var hovering = false
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let symbol { Image(systemName: symbol) }
                Text(title)
                if let hint { Text(hint).font(.system(size: 13)).opacity(0.7) }
            }
            .font(.system(size: 18, weight: .semibold)).foregroundStyle(isMain ? .black : .white)
            .padding(.horizontal, 26).frame(height: 46)
            .background(isMain ? AnyShapeStyle(mustard.opacity(hovering ? 0.85 : 1)) : AnyShapeStyle(.white.opacity(hovering ? 0.3 : 0.18)), in: Capsule()).contentShape(Capsule())
        }.buttonStyle(.plain).onHover { hovering = $0 }.accessibilityLabel(title)
    }
}

struct ReminderSettings: View {
    @ObservedObject var center: ReminderCenter
    var body: some View {
        SettingsSection(L("reminder.title")) {
            Toggle(L("reminder.enable"), isOn: $center.enabled)
            HStack(spacing: 6) {
                TextField(L("reminder.minutes"), value: Binding(get: { center.minutes }, set: { center.setMinutes($0) }), format: .number)
                    .textFieldStyle(.roundedBorder).multilineTextAlignment(.trailing).frame(width: 52).accessibilityLabel(L("reminder.minutes"))
                Stepper(L("reminder.minutes"), value: Binding(get: { center.minutes }, set: { center.setMinutes($0) }), in: Reminder.range).labelsHidden()
                Text(L("reminder.before"))
            }.disabled(!center.enabled).padding(.leading, 20)
            Button(L("reminder.try")) { center.showSample() }.padding(.leading, 20)
            Explanation(L("reminder.eachHint"))
            Explanation(L("reminder.hint"))
        }
    }
}
