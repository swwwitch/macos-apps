import EventKit
import SwiftUI

/// 今日の予定。表示だけで、書き込まない
@MainActor final class PhoneCalendar: ObservableObject {
    enum Access { case unknown, granted, denied }
    struct Source: Identifiable { let id: String, title: String, account: String, color: UInt32 }
    @Published private(set) var access = Access.unknown
    @Published private(set) var events: [DayEvent] = []
    @Published private(set) var sources: [Source] = []
    @Published private(set) var hidden = Set(UserDefaults.standard.stringArray(forKey: "hiddenCalendars") ?? [])
    private let store = EKEventStore()
    private var observer: NSObjectProtocol?

    init() { observer = NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: store, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.refresh() } } }

    /// 状態を見るだけで、許可は求めない
    func refresh() {
        guard !OutfitStore.demo else { access = .granted; events = Self.samples; return }
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess: access = .granted
        case .notDetermined: access = .unknown
        default: access = .denied
        }
        guard access == .granted else { events = []; sources = []; return }
        let all = store.calendars(for: .event)
        sources = all.map { Source(id: $0.calendarIdentifier, title: $0.title, account: $0.source?.title ?? "", color: Self.rgb($0.cgColor)) }.sorted { ($0.account, $0.title) < ($1.account, $1.title) }
        let shown = all.filter { !hidden.contains($0.calendarIdentifier) }, calendar = Calendar.autoupdatingCurrent, start = calendar.startOfDay(for: Date())
        // 空の配列を渡すと、すべてのカレンダーが対象になる
        guard !shown.isEmpty, let end = calendar.date(byAdding: .day, value: 1, to: start) else { events = []; return }
        events = Agenda.events(on: start, from: store.events(matching: store.predicateForEvents(withStart: start, end: end, calendars: shown)).compactMap(Self.convert), calendar)
    }
    func requestAccess() {
        store.requestFullAccessToEvents { [weak self] _, _ in DispatchQueue.main.async { MainActor.assumeIsolated { self?.store.reset(); self?.refresh() } } }
    }
    func setHidden(_ id: String, _ on: Bool) {
        if on { hidden.insert(id) } else { hidden.remove(id) }
        UserDefaults.standard.set(hidden.sorted(), forKey: "hiddenCalendars"); refresh()
    }

    private static func convert(_ event: EKEvent) -> DayEvent? {
        guard let start = event.startDate, let end = event.endDate, event.status != .canceled,
              event.attendees?.first(where: \.isCurrentUser)?.participantStatus != .declined else { return nil }
        return DayEvent(id: "\(event.calendarItemIdentifier)-\(start.timeIntervalSince1970)", title: event.title?.isEmpty == false ? event.title : L("event.untitled"),
                        start: start, end: end, isAllDay: event.isAllDay, location: event.location?.components(separatedBy: .newlines).first, color: rgb(event.calendar?.cgColor),
                        meeting: MeetingLink.find(in: [event.url?.absoluteString, event.location, event.notes]))
    }
    private static func rgb(_ color: CGColor?) -> UInt32 {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB), let parts = color?.converted(to: space, intent: .defaultIntent, options: nil)?.components, parts.count >= 3 else { return 0xE0A81C }
        func byte(_ value: CGFloat) -> UInt32 { UInt32((min(1, max(0, value)) * 255).rounded()) }
        return byte(parts[0]) << 16 | byte(parts[1]) << 8 | byte(parts[2])
    }
    private static var samples: [DayEvent] {
        let base = Calendar.current.startOfDay(for: Date())
        func make(_ hour: Double, _ hours: Double, _ title: String, _ color: UInt32, _ place: String? = nil) -> DayEvent {
            DayEvent(id: title, title: title, start: base.addingTimeInterval(hour * 3600), end: base.addingTimeInterval((hour + hours) * 3600), isAllDay: hours == 24, location: place, color: color)
        }
        return [make(0, 24, "大掃除", 0x63B35C), make(10, 1, "定例ミーティング", 0xE0A81C, "オンライン"), make(14, 1.5, "とても長い件名の予定が入ったときに折り返すかの確認用", 0x4A90D9, "会議室A"), make(23.5, 0.4, "見本の予定", 0xC65BC0)]
    }
}
