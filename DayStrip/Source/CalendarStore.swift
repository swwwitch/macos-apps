import AppKit
import EventKit

/// macOS のカレンダーに登録されている予定を読む（書き込みはしない）
@MainActor final class CalendarStore: ObservableObject {
    enum Access { case unknown, granted, denied }
    struct Source: Identifiable, Equatable { let id: String; let title: String; let account: String; let color: UInt32 }

    @Published private(set) var access = Access.unknown
    @Published private(set) var events: [DayEvent] = []
    @Published private(set) var today: [DayEvent] = []
    @Published private(set) var weekEvents: [DayEvent] = []
    @Published var showsWeek = UserDefaults.standard.object(forKey: "showsWeek") as? Bool ?? true { didSet { UserDefaults.standard.set(showsWeek, forKey: "showsWeek"); onLayout?() } }
    var onLayout: (() -> Void)?
    var isWeekShown: Bool { showsWeek && access == .granted }
    @Published private(set) var sources: [Source] = []
    @Published private(set) var hidden = Set(UserDefaults.standard.stringArray(forKey: "hiddenCalendars") ?? [])
    @Published private(set) var month = Date()
    @Published private(set) var selected = Date()
    @Published private(set) var now = Date()

    var calendar: Calendar { Calendar.autoupdatingCurrent }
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
        guard access == .granted else { events = []; today = []; weekEvents = []; sources = []; return }
        guard !Self.demo else { events = demoEvents(); today = events; weekEvents = events; return }
        let grid = days, calendar = calendar, store = store, hidden = hidden, start = calendar.startOfDay(for: Date())
        let week = self.week
        guard let monday = week.first, let sunday = week.last, let weekEnd = calendar.date(byAdding: .day, value: 1, to: sunday) else { return }
        guard let from = grid.first, let last = grid.last, let to = calendar.date(byAdding: .day, value: 1, to: last), let tomorrow = calendar.date(byAdding: .day, value: 1, to: start) else { return }
        loading = Task {
            let result = await Task.detached(priority: .userInitiated) { () -> ([Source], [DayEvent], [DayEvent], [DayEvent]) in
                let all = store.calendars(for: .event)
                let sources = all.map { Source(id: $0.calendarIdentifier, title: $0.title, account: $0.source?.title ?? "", color: Self.rgb($0.cgColor)) }
                    .sorted { ($0.account, $0.title) < ($1.account, $1.title) }
                let shown = all.filter { !hidden.contains($0.calendarIdentifier) }
                guard !shown.isEmpty else { return (sources, [], [], []) }   // 空の配列を渡すと、すべてのカレンダーが対象になる
                func read(_ a: Date, _ b: Date) -> [DayEvent] { store.events(matching: store.predicateForEvents(withStart: a, end: b, calendars: shown)).compactMap(Self.convert) }
                return (sources, read(from, to), read(start, tomorrow), read(monday, weekEnd))
            }.value
            guard !Task.isCancelled else { return }
            (sources, events, today, weekEvents) = result
        }
    }

    /// 画面写真・表示の確認用（起動の引数 -demoEvents YES）。実際の予定は読まない
    private static let demo = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)["demoEvents"] != nil
    private func demoEvents() -> [DayEvent] {
        let base = calendar.startOfDay(for: Date())
        func make(_ day: Int, _ from: Double, _ hours: Double, _ title: String, _ color: UInt32, _ place: String? = nil) -> DayEvent {
            let start = base.addingTimeInterval(Double(day) * 86400 + from * 3600)
            return DayEvent(id: "\(day)-\(from)-\(title)", title: title, start: start, end: start.addingTimeInterval(hours * 3600), isAllDay: hours == 24, location: place, color: color)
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
                        color: rgb(event.calendar?.cgColor), isHoliday: event.isAllDay && ["祝日", "Holidays", "节假日", "공휴일"].contains { title.localizedCaseInsensitiveContains($0) },
                        link: URL(string: "ical://ekevent/\(stamp.string(from: start))/\(event.calendarItemIdentifier)?method=show&options=more"))
    }
    nonisolated private static func rgb(_ color: CGColor?) -> UInt32 {
        guard let color = color.flatMap({ NSColor(cgColor: $0) })?.usingColorSpace(.sRGB) else { return 0xE0A81C }
        func byte(_ value: CGFloat) -> UInt32 { UInt32((min(1, max(0, value)) * 255).rounded()) }
        return byte(color.redComponent) << 16 | byte(color.greenComponent) << 8 | byte(color.blueComponent)
    }

    // MARK: 操作

    func select(_ day: Date) {
        let before = week.first
        selected = day
        if !calendar.isDate(day, equalTo: month, toGranularity: .month) { month = day; reload() } else if week.first != before { reload() }
    }
    /// 前後の週の同じ曜日へ
    func moveWeek(_ delta: Int) {
        guard let day = calendar.date(byAdding: .day, value: delta * 7, to: selected) else { return }
        select(day)
    }
    func moveMonth(_ delta: Int) {
        guard let first = calendar.dateInterval(of: .month, for: month)?.start, let moved = calendar.date(byAdding: .month, value: delta, to: first) else { return }
        month = moved; reload()
    }
    func showToday() { now = Date(); month = now; selected = now; reload() }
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
