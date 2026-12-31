import Foundation

/// 同時に作った、カレンダーの予定と Things のタスクの組を見張る。
/// Things で完了したら予定を削除し、予定を削除したらタスクを Things のゴミ箱に入れる。組の記録は、作った Mac だけに残す
@MainActor final class TaskLinks {
    private static let key = "linkedTasks"
    private let calendar: CalendarStore
    private var pairs: [LinkedTask] = [] { didSet { if pairs != oldValue { UserDefaults.standard.set(try? JSONEncoder().encode(pairs), forKey: Self.key) } } }
    private var timer: Timer?
    private var busy = false
    /// タスクをゴミ箱に入れたあと（一覧を読み直す）
    var onTrash: (() -> Void)?

    init(calendar: CalendarStore) { self.calendar = calendar }
    func start() {
        guard !CalendarStore.demo else { return }
        pairs = UserDefaults.standard.data(forKey: Self.key).flatMap { try? JSONDecoder().decode([LinkedTask].self, from: $0) } ?? []
        timer = Timer(timeInterval: 60, repeats: true) { [weak self] _ in MainActor.assumeIsolated { self?.check() } }
        timer?.tolerance = 5
        RunLoop.main.add(timer!, forMode: .common)
        check()
    }
    func add(_ pair: LinkedTask) { pairs.append(pair) }
    /// DayStrip の中で予定を削除したとき。消えたことが確かなので、待たない
    func eventDeleted(_ eventID: String) {
        guard let index = pairs.firstIndex(where: { $0.eventID == eventID }) else { return }
        pairs[index].eventGone = .distantPast
        check()
    }

    private func check() {
        let now = Date()
        pairs.removeAll { $0.isOld(now) }
        guard !busy, !pairs.isEmpty else { return }
        checkEvents(now)
        busy = true
        let ids = pairs.map(\.taskID), gone = pairs.filter { $0.isEventGone(now) }.map(\.taskID)
        Task {
            // Things を勝手に起動しない。起動していないときは、次に起動したあとで行う
            let (states, trashed) = await Task.detached(priority: .utility) { () -> ([String: String], [String: String]) in
                guard TaskStore.blocked(asking: false) == nil else { return ([:], [:]) }
                return (Self.ask(Self.statusScript, ids), gone.isEmpty ? [:] : Self.ask(Self.trashScript, gone))
            }.value
            busy = false
            // trashed：入れた、closed：完了などで入れる必要がない、missing：Things にない。どれも組を終える
            pairs.removeAll { ["trashed", "closed", "missing"].contains(trashed[$0.taskID]) }
            if trashed.values.contains("trashed") { onTrash?() }
            removeEvents(states, Date())
        }
    }
    private func checkEvents(_ now: Date) {
        for index in pairs.indices where pairs[index].eventGone != .distantPast {
            switch calendar.look(for: pairs[index]) {
            case .found(let current): pairs[index] = current; pairs[index].eventGone = nil
            case .unknown: pairs[index].eventGone = nil   // カレンダーごと見えないときは、削除とみなさない
            case .gone(let isEmpty): pairs[index].noteGone(now, isEmpty: isEmpty)
            }
        }
    }
    private func removeEvents(_ states: [String: String], _ now: Date) {
        for pair in pairs {
            guard let state = states[pair.taskID], let index = pairs.firstIndex(where: { $0.taskID == pair.taskID }) else { continue }
            // 押し間違いを戻せるように、少し待ってから削除する
            if pairs[index].noteTask(isDone: state == "completed", now), pair.eventGone == nil, calendar.removeLinked(pair) { pairs.remove(at: index) }
        }
    }

    nonisolated private static func ask(_ script: String, _ ids: [String]) -> [String: String] {
        TaskStore.run(["-l", "JavaScript", "-e", script, "--"] + ids).flatMap { try? JSONDecoder().decode([String: String].self, from: $0) } ?? [:]
    }
    nonisolated private static let statusScript = """
    function run(ids) {
        const a = Application("\(TaskStore.bundleID)"), out = {};
        for (const id of ids) { try { out[id] = a.toDos.byId(id).status() } catch (e) {} }
        return JSON.stringify(out);
    }
    """
    /// 未完了のものだけをゴミ箱に入れる。すでにゴミ箱にあるものには触れない（完全に消さない）
    nonisolated private static let trashScript = """
    function run(ids) {
        const a = Application("\(TaskStore.bundleID)"), out = {}, trash = () => a.lists.byId("TMTrashListSource").toDos.id();
        const before = trash();
        for (const id of ids) {
            try {
                if (before.includes(id)) { out[id] = "closed"; continue }
                const t = a.toDos.byId(id);
                if (t.status() !== "open") { out[id] = "closed"; continue }
                a.delete(t);
                out[id] = trash().includes(id) ? "trashed" : "failed";
            } catch (e) { out[id] = e.errorNumber === -1728 ? "missing" : "failed" }
        }
        return JSON.stringify(out);
    }
    """
}
