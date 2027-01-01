import AppKit
import EventKit

/// macOS のカレンダーに登録されている予定を読み、追加・編集・削除する
@MainActor final class CalendarStore: ObservableObject {
    enum Access { case unknown, granted, denied }
    struct Source: Identifiable, Equatable { let id: String; let title: String; let account: String; var color: UInt32; var isWritable = false
        /// カレンダーAppで付けている色
        var original: UInt32 = 0
    }

    @Published private(set) var access = Access.unknown
    @Published private(set) var events: [DayEvent] = []
    @Published private(set) var today: [DayEvent] = []
    @Published private(set) var weekEvents: [DayEvent] = []
    @Published var showsWeek = UserDefaults.standard.object(forKey: "showsWeek") as? Bool ?? true { didSet { UserDefaults.standard.set(showsWeek, forKey: "showsWeek"); onLayout?() } }
    /// 週の表に出す時間帯
    @Published private(set) var weekHours = WeekLayout.hours(start: UserDefaults.standard.object(forKey: "weekStartHour") as? Int, end: UserDefaults.standard.object(forKey: "weekEndHour") as? Int)
    /// 週の始まりの曜日（1＝日曜）。0 は macOS の「言語と地域」に従う
    @Published private(set) var weekStart = { (0...7).contains($0) ? $0 : 0 }(UserDefaults.standard.integer(forKey: "weekStartDay"))
    var onLayout: (() -> Void)?
    /// リマインド用：今日と、日付が変わってから3時間までの予定
    private(set) var coming: [DayEvent] = []
    var onCheck: (() -> Void)?
    /// 予定ごとのリマインドの分。0 は知らせない、ないものは設定どおり。この Mac だけに残し、カレンダーには書かない
    private(set) var reminders = UserDefaults.standard.dictionary(forKey: "eventReminders") as? [String: Int] ?? [:]
    var onReminder: ((DayEvent) -> Void)?
    func reminder(for event: DayEvent) -> Int? { event.reminderKeys.lazy.compactMap { self.reminders[$0] }.first }
    private func setReminder(_ minutes: Int?, keys: [String]) {
        guard let key = keys.first else { return }
        for key in keys { reminders[key] = nil }
        reminders[key] = minutes
        if !Self.demo { UserDefaults.standard.set(reminders, forKey: "eventReminders") }
    }
    /// 変えたのがリマインドだけか。予定は書き換えないので、編集できない予定でも保存できる
    var changesOnlyReminder: Bool {
        guard var draft, let before, draft.edit != nil, draft.reminder != before.reminder else { return false }
        draft.reminder = before.reminder
        return draft == before
    }
    nonisolated private static func reminderKeys(_ event: EKEvent) -> [String] { [event.calendarItemExternalIdentifier, event.eventIdentifier].compactMap { $0 }.filter { !$0.isEmpty } }
    var isWeekShown: Bool { showsWeek && access == .granted }
    @Published private(set) var sources: [Source] = []
    @Published private(set) var hidden = Set(UserDefaults.standard.stringArray(forKey: "hiddenCalendars") ?? [])
    /// 設定で選んだ、カレンダーごとの色。カレンダーAppの色は変えない
    @Published private(set) var colors = (UserDefaults.standard.dictionary(forKey: "calendarColors") as? [String: Int] ?? [:]).compactMapValues(UInt32.init(exactly:))
    @Published private(set) var month = Date()
    @Published private(set) var selected = Date()
    @Published private(set) var now = Date()
    /// 入力中の新しい予定
    @Published var draft: EventDraft?
    @Published private(set) var saveError: String?
    private var before: EventDraft?   // 編集を始めたときの内容
    private var edited: [String: DayEvent] = [:]   // 見本モードで編集したもの
    private var removed = Set<String>()             // 見本モードで削除したもの
    /// 削除してよいかを確かめている間
    @Published var confirmsDelete = false
    var onEdit: (() -> Void)?
    var commitText: (() -> Void)?
    private var added: [DayEvent] = []   // 見本モードで追加したもの

    var calendar: Calendar {
        var calendar = Calendar.autoupdatingCurrent
        if weekStart > 0 { calendar.firstWeekday = weekStart }
        return calendar
    }
    func setWeekHours(_ hours: Range<Int>) {
        guard hours != weekHours else { return }
        weekHours = hours
        UserDefaults.standard.set(hours.lowerBound, forKey: "weekStartHour"); UserDefaults.standard.set(hours.upperBound, forKey: "weekEndHour")
    }
    func setWeekStart(_ weekday: Int) {
        guard weekday != weekStart else { return }
        weekStart = weekday
        UserDefaults.standard.set(weekday, forKey: "weekStartDay")
        reload()   // 週と月の表に入る日が変わる
    }
    private let store = EKEventStore()
    private var minute: Timer?
    private var loading: Task<Void, Never>?

    var isTodaySelected: Bool { calendar.isDate(selected, inSameDayAs: now) }
    /// 選んでいる日を含む週
    var week: [Date] { WeekLayout.days(containing: selected, calendar) }
    var days: [Date] { MonthGrid.days(of: month, calendar) }
    var selectedEvents: [DayEvent] { Agenda.events(on: selected, from: isTodaySelected ? today : events, calendar) }
    var next: DayEvent? { Agenda.next(after: now, in: today, calendar) }

    func start() {
        let center = NotificationCenter.default
        center.addObserver(forName: .EKEventStoreChanged, object: store, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.reload() } }
        center.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.checkAccess() } }
        for name in [NSNotification.Name.NSCalendarDayChanged, .NSSystemTimeZoneDidChange, NSLocale.currentLocaleDidChangeNotification] {
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.showToday() } }
        }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.tick(); self?.reload() } }
        // 「次の予定」と、終わった予定の表示を分の変わり目に更新する
        minute = Timer(fire: Date(timeIntervalSince1970: (Date().timeIntervalSince1970 / 60).rounded(.up) * 60), interval: 60, repeats: true) { [weak self] _ in MainActor.assumeIsolated { self?.tick() } }
        minute?.tolerance = 2
        RunLoop.main.add(minute!, forMode: .common)
        checkAccess()
    }
    private func tick() {
        let before = now; now = Date()
        if !calendar.isDate(before, inSameDayAs: now) { showToday() }
        onCheck?()
    }

    /// 状態を見るだけで、許可は求めない
    func checkAccess() {
        guard !Self.demo else { access = .granted; reload(); onLayout?(); return }
        let state: Access
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess: state = .granted
        case .notDetermined: state = .unknown
        default: state = .denied
        }
        guard state != access else { return }
        access = state
        reload()
        onLayout?()
    }
    func requestAccess() {
        guard access == .unknown else { openPrivacySettings(); return }
        store.requestFullAccessToEvents { [weak self] _, _ in DispatchQueue.main.async { MainActor.assumeIsolated { self?.store.reset(); self?.checkAccess() } } }
    }
    func openPrivacySettings() { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars")!) }

    func reload() {
        loading?.cancel()
        guard access == .granted else { events = []; today = []; weekEvents = []; sources = []; coming = []; onCheck?(); return }
        guard !Self.demo else { sources = Self.demoSources.map { var source = $0; source.original = source.color; return source }; events = (demoEvents() + added).filter { !removed.contains($0.id) }.map { edited[$0.id] ?? $0 }; today = events; coming = events; defer { onCheck?() }; weekEvents = events; recolor(); return }
        let grid = days, calendar = calendar, store = store, hidden = hidden, start = calendar.startOfDay(for: Date())
        let week = self.week
        guard let monday = week.first, let sunday = week.last, let weekEnd = calendar.date(byAdding: .day, value: 1, to: sunday) else { return }
        guard let from = grid.first, let last = grid.last, let to = calendar.date(byAdding: .day, value: 1, to: last), let tomorrow = calendar.date(byAdding: .day, value: 1, to: start) else { return }
        loading = Task {
            let result = await Task.detached(priority: .userInitiated) { () -> ([Source], [DayEvent], [DayEvent], [DayEvent], [DayEvent]) in
                let all = store.calendars(for: .event)
                let sources = all.map { Source(id: $0.calendarIdentifier, title: $0.title, account: $0.source?.title ?? "", color: Self.rgb($0.cgColor), isWritable: $0.allowsContentModifications, original: Self.rgb($0.cgColor)) }
                    .sorted { ($0.account, $0.title) < ($1.account, $1.title) }
                let shown = all.filter { !hidden.contains($0.calendarIdentifier) }
                guard !shown.isEmpty else { return (sources, [], [], [], []) }   // 空の配列を渡すと、すべてのカレンダーが対象になる
                func read(_ a: Date, _ b: Date) -> [DayEvent] { store.events(matching: store.predicateForEvents(withStart: a, end: b, calendars: shown)).compactMap(Self.convert) }
                return (sources, read(from, to), read(start, tomorrow), read(monday, weekEnd), read(start, tomorrow.addingTimeInterval(3 * 3600)))
            }.value
            guard !Task.isCancelled else { return }
            (sources, events, today, weekEvents, coming) = result
            recolor()
            onCheck?()
        }
    }
    /// 色を選ぶ。nil でカレンダーAppの色に戻す
    func setColor(_ id: String, _ color: UInt32?) {
        guard colors[id] != color else { return }
        colors[id] = color
        if !Self.demo { UserDefaults.standard.set(colors.mapValues { Int($0) }, forKey: "calendarColors") }
        recolor()
    }
    var travelColor: UInt32 { colors[Travel.colorKey] ?? Travel.defaultColor }
    /// 予定を読み直さずに、選んだ色を当てる
    private func recolor() {
        sources = sources.map { var source = $0; source.color = colors[source.id] ?? source.original; return source }
        let table = Dictionary(sources.map { ($0.id, $0.color) }, uniquingKeysWith: { first, _ in first })
        func paint(_ list: [DayEvent]) -> [DayEvent] { list.map { var event = $0; if event.isTravel { event.color = travelColor } else if let color = event.calendarID.flatMap({ table[$0] }) { event.color = color }; return event } }
        events = paint(events); today = paint(today); weekEvents = paint(weekEvents); coming = paint(coming)
    }

    /// 画面写真・表示の確認用（起動の引数 -demoEvents YES）。実際の予定は読まない
    static let demo = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)["demoEvents"] != nil
    private static let demoSources = [Source(id: "a", title: "仕事", account: "Google（仕事用）", color: 0x4A90D9, isWritable: true), Source(id: "b", title: "セミナー・イベント", account: "Google（仕事用）", color: 0xE0A81C, isWritable: true),
        Source(id: "c", title: "とても長い名前のカレンダーが入ったときに折り返しや省略がどうなるかの確認用", account: "Google（仕事用）", color: 0xC65BC0, isWritable: true), Source(id: "d", title: "家族", account: "iCloud", color: 0x63B35C, isWritable: true),
        Source(id: "e", title: "ホーム", account: "iCloud", color: 0x9A7FC0, isWritable: true), Source(id: "f", title: "日本の祝日", account: "その他", color: 0xD0504A)]
    private func demoEvents() -> [DayEvent] {
        let base = calendar.startOfDay(for: Date())
        func make(_ day: Int, _ from: Double, _ hours: Double, _ title: String, _ color: UInt32, _ place: String? = nil) -> DayEvent {
            let start = base.addingTimeInterval(Double(day) * 86400 + from * 3600)
            return DayEvent(id: "\(day)-\(from)-\(title)", title: title, start: start, end: start.addingTimeInterval(hours * 3600), isAllDay: hours == 24, location: place, color: color,
                            calendarID: [0x4A90D9: "a", 0xE0A81C: "b", 0xC65BC0: "c", 0x63B35C: "d", 0x9A7FC0: "e"][color],
                            edit: EditTarget(eventID: title, start: start, calendarName: "見本", lock: title == "歯科" ? .readOnly : title == "取材" ? .invited : nil, isRecurring: title == "定例ミーティング", hasGuests: title == "電話会議"),
                            meeting: ["オンライン", "東銀座ルーム"].contains(place) ? URL(string: "https://meet.google.com/abc-defg-hij") : nil, reminderKeys: [title])
        }
        let now = (Date().timeIntervalSince(base) / 1800).rounded(.down) / 2
        return [make(0, 0, 24, "大掃除", 0x63B35C), make(0, now - 2, 1, "原稿の確認", 0x4A90D9), make(0, now, 1, "定例ミーティング", 0xE0A81C, "オンライン"),
                make(0, now + 2, 1.5, "デザインの打ち合わせ", 0x4A90D9, "会議室A"), make(0, now + 5, 1, "とても長い件名の予定が入ったときに末尾が省略されるかの確認用", 0xC65BC0), make(-3, 10, 1, "打ち合わせ", 0x4A90D9), make(6, 13, 2, "取材", 0xC65BC0),
                make(-2, 11, 1, "歯科", 0x4A90D9), make(-2, 13.33, 2, "パーソナル", 0x4A90D9, "東銀座ルーム"), make(-1, 16, 1, "撮影", 0x4A90D9), make(-1, 16, 1.5, "電話会議", 0x63B35C), make(-1, 16.5, 0.25, "短い予定", 0xE0A81C),
                make(4, 7, 1, "早朝の予定", 0x4A90D9), make(1, 21, 8, "朝までイベント", 0x9A7FC0), make(3, 0, 24, "休み", 0x63B35C), make(3, 0, 24, "旅行", 0x4A90D9), make(3, 0, 24, "記念日", 0xC65BC0)]
    }

    nonisolated private static func convert(_ event: EKEvent) -> DayEvent? {
        guard let start = event.startDate, let end = event.endDate, event.status != .canceled,
              event.attendees?.first(where: \.isCurrentUser)?.participantStatus != .declined else { return nil }
        let stamp = DateFormatter()
        stamp.locale = Locale(identifier: "en_US_POSIX"); stamp.timeZone = TimeZone(identifier: "UTC"); stamp.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        let title = event.calendar?.title ?? ""
        return DayEvent(id: "\(event.calendarItemIdentifier)-\(start.timeIntervalSince1970)", title: event.title?.isEmpty == false ? event.title : L("event.untitled"),
                        start: start, end: end, isAllDay: event.isAllDay, location: event.location?.components(separatedBy: .newlines).first,
                        color: rgb(event.calendar?.cgColor), isHoliday: event.isAllDay && ["祝日", "Holidays", "节假日", "공휴일"].contains { title.localizedCaseInsensitiveContains($0) }, isTravel: Travel.isTravel(notes: event.notes),
                        link: URL(string: "ical://ekevent/\(stamp.string(from: start))/\(event.calendarItemIdentifier)?method=show&options=more"), calendarID: event.calendar?.calendarIdentifier, edit: target(event, start), meeting: MeetingLink.find(in: [event.url?.absoluteString, event.location, event.notes]), reminderKeys: reminderKeys(event))
    }
    nonisolated private static func target(_ event: EKEvent, _ start: Date) -> EditTarget? {
        guard let id = event.eventIdentifier else { return nil }
        let invited = event.organizer.map { !$0.isCurrentUser } ?? false
        return EditTarget(eventID: id, start: start, calendarName: event.calendar?.title ?? "", lock: event.calendar?.allowsContentModifications != true ? .readOnly : invited ? .invited : nil,
                          isRecurring: event.hasRecurrenceRules || event.isDetached, hasGuests: event.hasAttendees)
    }
    nonisolated private static func rgb(_ color: CGColor?) -> UInt32 {
        guard let color = color.flatMap({ NSColor(cgColor: $0) })?.usingColorSpace(.sRGB) else { return 0xE0A81C }
        func byte(_ value: CGFloat) -> UInt32 { UInt32((min(1, max(0, value)) * 255).rounded()) }
        return byte(color.redComponent) << 16 | byte(color.greenComponent) << 8 | byte(color.blueComponent)
    }

    // MARK: 操作

    func select(_ day: Date) {
        let before = week.first
        selected = day; hovered = nil
        if !calendar.isDate(day, equalTo: month, toGranularity: .month) { month = day; reload() } else if week.first != before { reload() }
    }
    /// 前後の週の同じ曜日へ
    func moveWeek(_ delta: Int) {
        guard let day = calendar.date(byAdding: .day, value: delta * 7, to: selected) else { return }
        select(day)
    }
    // MARK: 予定の追加

    /// 書き込めるカレンダーを、アカウントごとに。追加した予定が見えるよう、表示しているものだけ
    var writableAccounts: [(name: String, calendars: [Source])] {
        let writable = sources.filter { $0.isWritable && !hidden.contains($0.id) }
        return Dictionary(grouping: writable, by: \.account).map { ($0.key, $0.value) }.sorted { $0.0 < $1.0 }
    }
    func beginDraft(day: Date, start: Int, end: Int) {
        if draft?.edit != nil { guard leaveDraft() else { return } }
        saveError = nil; jump = nil
        let choices = writableAccounts.flatMap(\.calendars).map(\.id)
        // 前回の保存先 → macOS の「デフォルトのカレンダー」→ 先頭
        let last = UserDefaults.standard.string(forKey: "newEventCalendar"), standard = Self.demo ? nil : store.defaultCalendarForNewEvents?.calendarIdentifier
        let target = [last, standard].compactMap { $0 }.first(where: choices.contains) ?? choices.first
        if target == nil { saveError = L("new.noCalendar") }
        draft = EventDraft(title: draft?.title ?? "", day: day, startMinute: start, endMinute: end, calendarID: draft?.calendarID ?? target)
        onEdit?()
    }
    /// ［＋］から：選んでいる日の、次の正時
    func beginDraft() {
        let hour = min(weekHours.upperBound - 1, max(weekHours.lowerBound, calendar.component(.hour, from: Date()) + 1))
        beginDraft(day: selected, start: hour * 60, end: (hour + 1) * 60 % 1440)
    }
    // MARK: 予定の編集

    /// 週の表で予定を選んだとき。カレンダーAppは開かず、この中で編集する
    func beginEdit(_ event: DayEvent) {
        guard var next = EventDraft(editing: event, untitled: L("event.untitled"), calendar) else { open(event); return }
        if draft?.edit == next.edit { return }
        guard leaveDraft() else { return }
        next.edit?.start = event.start
        next.reminder = reminder(for: event)
        confirmsDelete = false; plansTravel = false; jump = nil
        before = next; editing = event; draft = next
        onEdit?()
    }
    private(set) var editing: DayEvent?
    /// 編集欄で、移動の予定を計算しているか
    @Published var plansTravel = false
    /// 移動の予定の追加先（設定）。nil なら自動
    @Published var travelCalendarID = UserDefaults.standard.string(forKey: "travelCalendar") { didSet { UserDefaults.standard.set(travelCalendarID, forKey: "travelCalendar") } }
    /// 設定で選んだもの → 名前が合うもの（「移動・宿泊」など）→ 編集中の予定と同じカレンダー → 前回の保存先 → 先頭
    var travelCalendar: Source? {
        let all = writableAccounts.flatMap(\.calendars)
        if let chosen = all.first(where: { $0.id == travelCalendarID }) ?? autoCalendar(CalendarNames.travel) { return chosen }
        return [draft?.calendarID, UserDefaults.standard.string(forKey: "newEventCalendar")].compactMap { $0 }.lazy.compactMap { id in all.first { $0.id == id } }.first ?? all.first
    }
    func autoCalendar(_ names: [String]) -> Source? {
        let all = writableAccounts.flatMap(\.calendars)
        return CalendarNames.match(all.map(\.title), names).map { all[$0] }
    }
    /// 移動を別の予定として追加する。編集中の予定には触れない
    func addTravel(_ trip: TravelPlanner.Trip, eventStart: Date) -> Bool {
        saveError = nil
        guard let source = travelCalendar else { saveError = L("new.noCalendar"); return false }
        let title = LF("travel.event", trip.from, trip.to)
        if Self.demo {
            added.append(DayEvent(id: UUID().uuidString, title: title, start: trip.departure, end: trip.arrival, isAllDay: false, color: source.color, isTravel: true, calendarID: source.id, reminderKeys: [title]))
        } else {
            guard let target = store.calendar(withIdentifier: source.id), target.allowsContentModifications else { saveError = L("new.failed"); return false }
            let event = EKEvent(eventStore: store)
            event.calendar = target; event.title = title; event.startDate = trip.departure; event.endDate = trip.arrival
            event.notes = [L("travel.estimate"), trip.link?.absoluteString].compactMap { $0 }.joined(separator: "\n")
            do { try store.save(event, span: .thisEvent, commit: true) } catch { saveError = L("new.failed") + "\n" + error.localizedDescription; return false }
        }
        reload(); return true
    }
    /// 入力したものを黙って捨てない。変えていなければ閉じる
    private func leaveDraft() -> Bool {
        guard let draft else { return true }
        let isTouched = draft.edit != nil ? draft != before : !draft.title.isEmpty
        if isTouched { saveError = L("edit.unsaved"); return false }
        cancelDraft(); return true
    }
    private func saveEdit(_ draft: EventDraft, _ target: EditTarget) {
        guard draft != before else { cancelDraft(); return }
        guard let time = draft.interval(calendar), let id = draft.calendarID else { return }
        if Self.demo, let event = editing {
            edited[event.id] = DayEvent(id: event.id, title: draft.title.isEmpty ? L("event.untitled") : draft.title, start: time.start, end: draft.isAllDay ? time.end.addingTimeInterval(86399) : time.end, isAllDay: draft.isAllDay, location: event.location,
                                        color: sources.first { $0.id == id }?.color ?? event.color, isTravel: event.isTravel, calendarID: id, edit: event.edit, meeting: event.meeting, reminderKeys: event.reminderKeys)
            if draft.reminder != before?.reminder { setReminder(draft.reminder, keys: event.reminderKeys) }
        } else {
            guard let event = Self.find(target, in: store) else { saveError = L("edit.missing"); return }
            do {
                try Self.apply(draft, before: before, to: event, in: store, calendar)
                try store.save(event, span: .thisEvent, commit: true)   // 繰り返しは、この回だけ
                // カレンダーを移すと ID が変わることがあるので、決めてあるものは付け直す
                if draft.reminder != nil || before?.reminder != nil { setReminder(draft.reminder, keys: Self.reminderKeys(event)) }
            } catch {
                event.rollback()
                saveError = L("edit.failed") + "\n" + error.localizedDescription
                return   // 入力は残す
            }
        }
        cancelDraft()
        select(draft.day); reload()
    }
    /// 繰り返しの予定は同じ ID なので、開始の時刻でその回を探す
    nonisolated static func find(_ target: EditTarget, in store: EKEventStore) -> EKEvent? {
        let predicate = store.predicateForEvents(withStart: target.start.addingTimeInterval(-1), end: target.start.addingTimeInterval(1), calendars: nil)
        return store.events(matching: predicate).first { $0.eventIdentifier == target.eventID && $0.startDate == target.start }
    }
    /// 変えた項目だけを書く（秒・時差・ほかで変わった項目を壊さない）
    nonisolated static func apply(_ draft: EventDraft, before: EventDraft?, to event: EKEvent, in store: EKEventStore, _ calendar: Calendar) throws {
        let title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        if title != before?.title { event.title = title }
        if draft.isAllDay != before?.isAllDay || draft.day != before?.day || draft.startMinute != before?.startMinute || draft.endMinute != before?.endMinute || draft.extraDays != before?.extraDays, let time = draft.interval(calendar) {
            event.isAllDay = draft.isAllDay; event.startDate = time.start; event.endDate = time.end
        }
        if let id = draft.calendarID, id != before?.calendarID {
            guard let target = store.calendar(withIdentifier: id), target.allowsContentModifications else { throw CocoaError(.fileWriteNoPermission) }
            event.calendar = target
        }
    }
    /// 編集中の予定を削除する。繰り返しは、この回だけ
    func deleteEditing() {
        guard let target = draft?.edit, target.lock == nil, let event = editing else { return }
        if Self.demo { removed.insert(event.id) } else {
            guard let found = Self.find(target, in: store) else { confirmsDelete = false; saveError = L("edit.missing"); return }
            do { try store.remove(found, span: .thisEvent, commit: true) } catch {
                store.reset(); confirmsDelete = false
                saveError = L("delete.failed") + "\n" + error.localizedDescription
                return
            }
        }
        if !target.isRecurring { setReminder(nil, keys: event.reminderKeys); onDelete?(target.eventID) }
        undoStack.removeAll { $0.moved.edit?.eventID == target.eventID && $0.moved.start == target.start }
        cancelDraft()
        weekEvents.removeAll { $0.id == event.id }; events.removeAll { $0.id == event.id }; today.removeAll { $0.id == event.id }
        show(Notice(text: LF("delete.done", event.title)))
        reload()
    }

    // MARK: Things のタスクと同時に作る予定

    /// この中で予定を削除したとき（予定の ID）
    var onDelete: ((String) -> Void)?
    /// Things と同時に作る予定の保存先（設定）。nil なら自動：名前が合うもの（「リマインダー」など）→ 前回の保存先 → デフォルトのカレンダー → 先頭
    @Published var linkCalendarID = UserDefaults.standard.string(forKey: "linkCalendar") { didSet { UserDefaults.standard.set(linkCalendarID, forKey: "linkCalendar") } }
    var linkCalendar: Source? {
        guard access == .granted else { return nil }
        let all = writableAccounts.flatMap(\.calendars)
        if let chosen = all.first(where: { $0.id == linkCalendarID }) ?? autoCalendar(CalendarNames.tasks) { return chosen }
        return [UserDefaults.standard.string(forKey: "newEventCalendar"), Self.demo ? nil : store.defaultCalendarForNewEvents?.calendarIdentifier].compactMap { $0 }.lazy.compactMap { id in all.first { $0.id == id } }.first ?? all.first
    }
    /// 予定を作り、組の記録を返す。作れなければ nil
    func addLinked(_ title: String, at start: Date, taskID: String) -> LinkedTask? {
        guard let source = linkCalendar else { return nil }
        let end = start.addingTimeInterval(Double(LinkedTask.minutes) * 60)
        if Self.demo {
            added.append(DayEvent(id: taskID, title: title, start: start, end: end, isAllDay: false, color: source.color, calendarID: source.id, reminderKeys: [title])); reload()
            return LinkedTask(taskID: taskID, eventID: taskID, externalID: "", calendarID: source.id, title: title, start: start)
        }
        guard let target = store.calendar(withIdentifier: source.id), target.allowsContentModifications else { return nil }
        let event = EKEvent(eventStore: store)
        event.calendar = target; event.title = title; event.startDate = start; event.endDate = end
        event.url = LinkedTask.link(taskID)   // カレンダーからタスクを開ける。ID が変わったときの目印にもなる
        do { try store.save(event, span: .thisEvent, commit: true) } catch { event.rollback(); return nil }
        reload()
        return Self.linked(event, taskID: taskID)
    }
    private static func linked(_ event: EKEvent, taskID: String) -> LinkedTask? {
        guard let id = event.eventIdentifier, let calendar = event.calendar, let start = event.startDate else { return nil }
        return LinkedTask(taskID: taskID, eventID: id, externalID: event.calendarItemExternalIdentifier ?? "", calendarID: calendar.calendarIdentifier, title: event.title ?? "", start: start)
    }
    enum Look { case found(LinkedTask), gone(isEmpty: Bool), unknown }
    /// 組の予定を探す。日時・件名・カレンダーを変えても追いかける
    func look(for pair: LinkedTask) -> Look {
        guard access == .granted, !Self.demo else { return .unknown }
        if let event = findLinked(pair) {
            guard var next = Self.linked(event, taskID: pair.taskID) else { return .unknown }
            next.taskDone = pair.taskDone
            return .found(next)
        }
        // アカウントをオフにしたときなど、カレンダーごと見えないなら判断しない
        guard let home = store.calendar(withIdentifier: pair.calendarID) else { return .unknown }
        let around = store.predicateForEvents(withStart: pair.start.addingTimeInterval(-180 * 86400), end: pair.start.addingTimeInterval(180 * 86400), calendars: [home])
        return .gone(isEmpty: store.events(matching: around).isEmpty)
    }
    private func findLinked(_ pair: LinkedTask) -> EKEvent? {
        if let event = store.event(withIdentifier: pair.eventID) { return event }
        if !pair.externalID.isEmpty, let event = store.calendarItems(withExternalIdentifier: pair.externalID).lazy.compactMap({ $0 as? EKEvent }).first { return event }
        // 別のカレンダーに移すと、どちらの ID も変わることがある
        let link = LinkedTask.link(pair.taskID)
        let range = store.predicateForEvents(withStart: pair.start.addingTimeInterval(-60 * 86400), end: pair.start.addingTimeInterval(365 * 86400), calendars: nil)
        return store.events(matching: range).first { $0.url == link || $0.title == pair.title && $0.startDate == pair.start }
    }
    /// タスクを完了したので、予定を削除する。組を終えてよければ true
    func removeLinked(_ pair: LinkedTask) -> Bool {
        guard access == .granted, !Self.demo, let event = findLinked(pair) else { return false }
        // 繰り返しや参加者を後から付けた予定は、ほかの回や相手に影響するので残す
        guard !event.hasRecurrenceRules, !event.hasAttendees else { return true }
        let id = event.eventIdentifier, keys = Self.reminderKeys(event)
        do { try store.remove(event, span: .thisEvent, commit: true) } catch { store.reset(); return false }
        setReminder(nil, keys: keys)
        undoStack.removeAll { $0.moved.edit?.eventID == id }
        reload()
        return true
    }

    // MARK: オンライン会議

    var openLink: (URL) -> Void = { NSWorkspace.shared.open($0) }   // 試験で差し替える
    var onJoin: (() -> Void)?
    func join(_ event: DayEvent) {
        guard let url = event.meeting else { return }
        openLink(url)
        if leaveDraft() { onJoin?() }   // 入力中の内容があれば、パネルを閉じずに残す
    }

    // MARK: ショートカット

    /// カーソルを重ねている予定。E と Delete の対象
    private var hovered: DayEvent?
    func hover(_ event: DayEvent, _ inside: Bool) {
        if inside { hovered = event } else if hovered?.id == event.id { hovered = nil }
    }
    /// いま表示している予定に限る（週を移ったあとの、見えない予定を対象にしない）
    private var target: DayEvent? { hovered.flatMap { event in (weekEvents + selectedEvents).first { $0.id == event.id } } }
    /// 編集欄を開く。deleting なら、削除の確認まで進める
    func editHovered(deleting: Bool = false) {
        guard let event = target else { show(Notice(text: L("keys.noTarget"))); return }
        beginEdit(event)
        if deleting, let edit = draft?.edit, edit.lock == nil, edit.eventID == event.edit?.eventID { confirmsDelete = true }
    }
    /// ⌘S。編集中の予定がなければ false
    func saveByKey() -> Bool {
        guard let draft else { return false }
        if !confirmsDelete, draft.edit?.lock == nil || changesOnlyReminder { saveDraft() }
        return true
    }
    func reloadByKey() {
        if !Self.demo { store.refreshSourcesIfNecessary() }   // Google などの変更も取りにいく。届いたら EKEventStoreChanged で読み直す
        reload(); show(Notice(text: L("keys.reloaded")))
    }
    /// 日付を指定して移動する欄の入力。nil なら欄を出さない
    @Published var jump: String?
    func beginJump() { jump = ""; onJump?() }
    var onJump: (() -> Void)?
    func cancelJump() { if jump != nil { commitText?(); jump = nil } }
    func goToEntry() {
        commitText?()   // 変換中の文字を確定する
        DispatchQueue.main.async { [weak self] in MainActor.assumeIsolated {
            guard let self, let text = self.jump, let day = DateEntry.parse(text, near: self.now, month: self.month, self.calendar) else { return }
            self.jump = nil; self.select(day)
        } }
    }
    /// ショートカットの一覧を出しているか
    @Published var showsKeys = false

    // MARK: 予定のドラッグ

    /// ドラッグ中の予定と、放したときの時刻
    @Published private(set) var moving: DayEvent?
    private var movingFrom: DayEvent?
    @Published private(set) var notice: Notice?
    struct Notice: Equatable { let id = UUID(); let text: String; var canUndo = false }
    private var undoStack: [(moved: DayEvent, back: DayEvent)] = []

    func canDrag(_ event: DayEvent) -> Bool { draft == nil && event.edit != nil }
    /// 動かせない予定なら、理由を出して false
    func beginMove(_ event: DayEvent) -> Bool {
        guard canDrag(event), let edit = event.edit else { return false }
        if let lock = edit.lock { show(Notice(text: L(lock == .readOnly ? "edit.readOnly" : "edit.invited"))); return false }
        movingFrom = event; moving = event; notice = nil
        return true
    }
    func updateMove(_ time: (start: Date, end: Date)) {
        guard var event = movingFrom, moving != nil else { return }
        event.start = time.start; event.end = time.end
        if event != moving { moving = event }
    }
    func cancelMove() { moving = nil; movingFrom = nil }
    func endMove() {
        guard let to = moving, let from = movingFrom else { return }
        cancelMove()
        guard to.start != from.start || to.end != from.end else { return }
        // 参加者に知らせが届くことがあるので、編集欄で確かめてから保存する
        if from.edit?.hasGuests == true {
            beginEdit(from)
            if let edit = draft?.edit, var next = EventDraft(editing: to, untitled: L("event.untitled"), calendar) { next.edit = edit; next.reminder = draft?.reminder; draft = next }
            return
        }
        guard let moved = reschedule(from, to.start, to.end) else { return }
        undoStack.append((moved, from))
        show(Notice(text: LF("move.done", from.title, Self.text(moved, calendar)), canUndo: true))
    }
    /// 取り消すものがなければ false
    func undoMove() -> Bool {
        guard draft == nil, moving == nil, let last = undoStack.popLast() else { return false }
        guard let back = reschedule(last.moved, last.back.start, last.back.end) else { return true }
        // 同じ予定を続けて動かしていたら、手前の控えも今の ID に合わせる
        for index in undoStack.indices where undoStack[index].moved.start == back.start && undoStack[index].moved.title == back.title { undoStack[index].moved = back }
        show(Notice(text: LF("move.undone", back.title, Self.text(back, calendar))))
        return true
    }
    func forgetMoves() { cancelMove(); undoStack = []; notice = nil }
    private func reschedule(_ event: DayEvent, _ start: Date, _ end: Date) -> DayEvent? {
        guard let target = event.edit else { return nil }
        var moved = event
        moved.start = start; moved.end = end; moved.edit?.start = start
        if Self.demo { edited[event.id] = moved } else {
            guard let found = Self.find(target, in: store) else { show(Notice(text: L("edit.missing"))); return nil }
            found.startDate = start; found.endDate = end
            do { try store.save(found, span: .thisEvent, commit: true) } catch {
                found.rollback()
                show(Notice(text: L("edit.failed") + " " + error.localizedDescription)); return nil
            }
            moved.edit?.eventID = found.eventIdentifier ?? target.eventID   // 繰り返しの1回だけを変えると、変わることがある
        }
        // 読み直しを待たずに、放した位置に出す
        for path in [\CalendarStore.weekEvents, \CalendarStore.events, \CalendarStore.today] { if let index = self[keyPath: path].firstIndex(where: { $0.id == event.id }) { self[keyPath: path][index] = moved } }
        reload()
        return moved
    }
    private func show(_ next: Notice) {
        notice = next
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) { [weak self] in MainActor.assumeIsolated { if self?.notice?.id == next.id { self?.notice = nil } } }
    }
    private static func text(_ event: DayEvent, _ calendar: Calendar) -> String {
        event.start.formatted(.dateTime.month(.defaultDigits).day().weekday(.abbreviated)) + " " + event.start.formatted(date: .omitted, time: .shortened) + "–" + event.end.formatted(date: .omitted, time: .shortened)
    }

    func openEditing() { if let event = editing { cancelDraft(); open(event) } }

    func cancelDraft() { if draft != nil || jump != nil { commitText?() }; jump = nil; draft = nil; saveError = nil; before = nil; editing = nil; confirmsDelete = false; plansTravel = false }
    func saveDraft() {
        commitText?()   // 変換中の文字を確定する
        DispatchQueue.main.async { [weak self] in MainActor.assumeIsolated { self?.save() } }
    }
    private func save() {
        if changesOnlyReminder, let draft, let event = editing {
            setReminder(draft.reminder, keys: event.reminderKeys)
            cancelDraft(); onReminder?(event)
            return
        }
        if let draft, let target = draft.edit { if draft.isValid { saveEdit(draft, target) }; return }
        guard draft?.isValid != false else { saveError = L("new.needsTitle"); onEdit?(); return }
        guard let draft, let id = draft.calendarID, let time = draft.interval(calendar) else { return }
        let title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        if Self.demo {
            added.append(DayEvent(id: UUID().uuidString, title: title, start: time.start, end: draft.isAllDay ? time.start.addingTimeInterval(86399) : time.end, isAllDay: draft.isAllDay, color: sources.first { $0.id == id }?.color ?? 0, calendarID: id, reminderKeys: [title]))
            if draft.reminder != nil { setReminder(draft.reminder, keys: [title]) }
        } else {
            guard let target = store.calendar(withIdentifier: id), target.allowsContentModifications else { saveError = L("new.failed"); return }
            let event = EKEvent(eventStore: store)
            event.calendar = target; event.title = title
            event.isAllDay = draft.isAllDay; event.startDate = time.start; event.endDate = time.end
            do { try store.save(event, span: .thisEvent, commit: true) } catch {
                saveError = L("new.failed") + "\n" + error.localizedDescription
                return   // 入力は残す
            }
            UserDefaults.standard.set(id, forKey: "newEventCalendar")
            if draft.reminder != nil { setReminder(draft.reminder, keys: Self.reminderKeys(event)) }
        }
        cancelDraft()
        select(draft.day); reload()
    }

    func moveMonth(_ delta: Int) {
        guard let first = calendar.dateInterval(of: .month, for: month)?.start, let moved = calendar.date(byAdding: .month, value: delta, to: first) else { return }
        month = moved; reload()
    }
    func showToday() { hovered = nil; now = Date(); month = now; selected = now; reload() }
    func setShown(_ id: String, _ shown: Bool) {
        if shown { hidden.remove(id) } else { hidden.insert(id) }
        UserDefaults.standard.set(hidden.sorted(), forKey: "hiddenCalendars")
        reload()
    }
    func open(_ event: DayEvent) {
        if let link = event.link, NSWorkspace.shared.open(link) { return }
        openCalendarApp()
    }
    func openCalendarApp() { NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/Calendar.app")) }
}
