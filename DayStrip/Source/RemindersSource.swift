import AppKit
import EventKit

/// 標準の「リマインダー」から、今日が期限のもの（過ぎたものを含む）を読み、追加・完了する。ほかの変更はしない
@MainActor final class RemindersSource {
    struct List: Identifiable, Equatable { let id: String; let title: String; let account: String }
    private let store = EKEventStore()
    private var observer: Any?

    var access: EKAuthorizationStatus { EKEventStore.authorizationStatus(for: .reminder) }
    /// 変更があったら知らせる（ほかの Mac や iPhone からの同期も含む）
    func watch(_ change: @escaping @MainActor () -> Void) {
        guard observer == nil else { return }
        observer = NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: store, queue: .main) { _ in MainActor.assumeIsolated { change() } }
    }
    func requestAccess(_ done: @escaping @MainActor () -> Void) {
        store.requestFullAccessToReminders { [weak self] _, _ in DispatchQueue.main.async { MainActor.assumeIsolated { self?.store.reset(); done() } } }
    }
    func today() async -> [TodayTask]? { await Self.read(store) }
    /// 返事は別のスレッドで届くので、MainActor の外で組み立てる
    nonisolated private static func read(_ store: EKEventStore) async -> [TodayTask]? {
        let calendar = Calendar.autoupdatingCurrent, now = Date()
        guard let end = calendar.dateInterval(of: .day, for: now)?.end else { return nil }
        let predicate = store.predicateForIncompleteReminders(withDueDateStarting: nil, ending: end.addingTimeInterval(-1), calendars: nil)
        return await withCheckedContinuation { continuation in
            store.fetchReminders(matching: predicate) { found in
                let items = found?.compactMap { reminder -> TodayTask? in
                    guard let parts = reminder.dueDateComponents, let due = calendar.date(from: parts) else { return nil }
                    return TodayTask(id: reminder.calendarItemExternalIdentifier ?? reminder.calendarItemIdentifier, name: reminder.title ?? "", due: due, hasTime: parts.hour != nil, isRepeating: reminder.hasRecurrenceRules)
                }
                continuation.resume(returning: items.map { TodayTask.reminders($0, now: now, calendar) })
            }
        }
    }
    /// 追加できるリスト
    var lists: [List] {
        store.calendars(for: .reminder).filter(\.allowsContentModifications).map { List(id: $0.calendarIdentifier, title: $0.title, account: $0.source?.title ?? "") }
            .sorted { ($0.account, $0.title) < ($1.account, $1.title) }
    }
    var defaultList: String? { store.defaultCalendarForNewReminders()?.calendarIdentifier }
    func add(_ name: String, to list: String?) -> Bool {
        guard let target = list.flatMap({ store.calendar(withIdentifier: $0) }) ?? store.defaultCalendarForNewReminders(), target.allowsContentModifications else { return false }
        let reminder = EKReminder(eventStore: store)
        reminder.title = name; reminder.calendar = target
        reminder.dueDateComponents = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: Date())   // 時刻なしの「今日」
        do { try store.save(reminder, commit: true); return true } catch { store.reset(); return false }
    }
    func setCompleted(_ completed: Bool, id: String) -> Bool {
        guard let reminder = store.calendarItems(withExternalIdentifier: id).compactMap({ $0 as? EKReminder }).first ?? store.calendarItem(withIdentifier: id) as? EKReminder, reminder.calendar?.allowsContentModifications == true else { return false }
        reminder.isCompleted = completed
        do { try store.save(reminder, commit: true); return true } catch { store.reset(); return false }
    }
    static func open(_ task: TodayTask?) {
        if let task, let url = URL(string: "x-apple-reminderkit://REMCDReminder/\(task.id)"), NSWorkspace.shared.open(url) { return }
        guard let app = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.reminders") else { return }
        NSWorkspace.shared.openApplication(at: app, configuration: .init())
    }
}
