import AppKit
import Carbon

/// 今日のタスクの読み込み元
enum TaskSource: String { case things, reminders, none }

/// 今日のタスクを、Things（AppleScript・JXA）か標準のリマインダー（RemindersSource）から読み、追加・完了する。ほかの変更はしない
@MainActor final class TaskStore: ObservableObject {
    enum State: Equatable { case notRunning, unlinked, loading, ready, denied, failed }
    nonisolated static let bundleID = "com.culturedcode.ThingsMac"
    /// Things の「インボックス」を読むもの。読み込み元はいつも Things
    let isInbox: Bool
    /// インボックスを出しているか。「今日」を読めたときだけ、Delegate がオンにする
    var isActive = false { didSet { if isActive, !oldValue { refresh() } } }
    /// 「今日」の右にインボックスを出すか（設定）
    @Published var wantsInbox = UserDefaults.standard.object(forKey: "showsThingsInbox") as? Bool ?? true { didSet { UserDefaults.standard.set(wantsInbox, forKey: "showsThingsInbox"); onLayout?() } }
    /// Things が起動していなければ、手前に出さずに起動する（設定、既定はオン、Macごと）。DayStrip の起動時とパネルを開いたときだけ
    @Published var launchesThings = UserDefaults.standard.object(forKey: "launchesThings") as? Bool ?? true { didSet { UserDefaults.standard.set(launchesThings, forKey: "launchesThings"); launchIfNeeded() } }
    var showsInbox: Bool { !isInbox && wantsInbox && source == .things && isInstalled && state == .ready }
    init(inbox: Bool = false) {
        isInbox = inbox
        if inbox { source = .things }
    }
    nonisolated private static func listID(_ inbox: Bool) -> String { inbox ? "TMInboxListSource" : "TMTodayListSource" }
    @Published private(set) var state = State.loading { didSet { if (state == .ready) != (oldValue == .ready) { onLayout?() } } }
    @Published private(set) var tasks: [TodayTask] = [] { didSet { if tasks.count != oldValue.count { onLayout?() } } }
    /// 全幅では3列、半分の幅では2列
    func rows(columns: Int) -> Int { (tasks.count + columns - 1) / columns }
    @Published private(set) var isInstalled = false
    /// 選んでいないときは、Things があれば Things、なければリマインダー。1.8.0 までの「Things を表示」がオフなら表示しない
    @Published var source: TaskSource = {
        let defaults = UserDefaults.standard
        if let saved = defaults.string(forKey: "taskSource").flatMap(TaskSource.init) { return saved }
        if defaults.object(forKey: "showsThings") as? Bool == false { return .none }
        return NSWorkspace.shared.urlForApplication(withBundleIdentifier: TaskStore.bundleID) != nil ? .things : .reminders
    }() {
        didSet {
            guard source != oldValue else { return }
            UserDefaults.standard.set(source.rawValue, forKey: "taskSource")
            // 前の読み込み元の一覧や、途中の読み込みの結果を残さない
            generation += 1; busy = false
            cancelAdd(); added = []; done = []; completeFailed = false; tasks = []; state = .loading
            refresh(); onLayout?()
        }
    }
    private var generation = 0
    private let reminders = RemindersSource()
    @Published private(set) var lists: [RemindersSource.List] = []
    /// リマインダーの追加先。選んだリストがなくなったら、リマインダーAppのデフォルトのリスト
    @Published var listID = UserDefaults.standard.string(forKey: "reminderList") { didSet { UserDefaults.standard.set(listID, forKey: "reminderList") } }
    var targetList: String { lists.contains { $0.id == listID } ? listID! : reminders.defaultList ?? lists.first?.id ?? "" }
    var isShown: Bool { isInbox ? isActive : source == .reminders || source == .things && isInstalled }
    var onLayout: (() -> Void)?
    private var timer: Timer?
    private var busy = false
    /// 入力中の新しいタスク。nil なら入力欄を出さない
    @Published var draft: String?
    @Published private(set) var isAdding = false
    @Published private(set) var addFailed = false
    /// 追加できなかった理由。nil なら、ふつうの失敗
    @Published private(set) var addProblem: String?
    /// 新しいタスクの日時（リマインダー）。nil なら日時なし。Things だけ
    @Published var schedule: Date? { didSet { if (schedule == nil) != (oldValue == nil) { onLayout?() } } }
    var canSchedule: Bool { source == .things }
    /// 日時つきで追加したことのお知らせ。先の日付のものは一覧に出ないので、数秒だけ出す
    @Published private(set) var notice: String?
    /// 日時つきで追加したあと（もう一方の一覧も読み直す）
    var onScheduled: (() -> Void)?
    /// 日時つきのタスクと同時に、カレンダーにも予定を作るか。前回の選択を残す（「今日」とインボックスで共通、Macごと）
    static let alsoCalendarKey = "addsToCalendar"
    /// 予定の保存先の名前。nil なら、カレンダーには入れられない
    var calendarName: (() -> String?)?
    /// 予定を作り、組にする（件名、日時、Things の ID）。作れなければ false
    var addEvent: ((String, Date, String) -> Bool)?
    /// Things には入ったが、予定を作れなかった
    @Published private(set) var calendarFailed = false
    var onEdit: (() -> Void)?
    var commitText: (() -> Void)?
    private let demo = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)["demoEvents"] != nil

    nonisolated private static func script(_ inbox: Bool) -> String { """
    const d = Application("\(bundleID)").lists.byId("\(listID(inbox))").toDos;
    JSON.stringify({ids: d.id(), names: d.name(), statuses: d.status(), due: d.dueDate().map(x => x ? x.getTime() / 1000 : null)})
    """ }

    /// 件名は引数で渡し、スクリプトの文には混ぜない
    nonisolated private static func addScript(_ inbox: Bool) -> String { """
    on run argv
        tell application id "\(bundleID)"
            set added to make new to do with properties {name:(item 1 of argv)} at beginning of list id "\(listID(inbox))"
            return id of added
        end tell
    end run
    """ }

    /// 読み書きの両方を確かめるため、書いたあとの状態を返す
    nonisolated private static let statusScript = """
    function run(argv) { const t = Application("\(bundleID)").toDos.byId(argv[0]); t.status = argv[1]; return t.status() }
    """
    private var done: [(index: Int, task: TodayTask)] = []
    @Published private(set) var completeFailed = false
    var openCount: Int { tasks.filter { !$0.isDone }.count }

    /// 完了にする。パネルを閉じるまでは一覧に残り、もう一度押すと未完了に戻る
    func toggle(_ task: TodayTask) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }), !(tasks[index].isDone && tasks[index].isRepeating) else { return }
        let finished = !tasks[index].isDone
        completeFailed = false
        mark(task.id, finished, at: index)
        // 途中の読み込みは、押す前の一覧かもしれないので使わない
        generation += 1; busy = false
        if demo { return }
        if source == .reminders {
            if !reminders.setCompleted(finished, id: task.id) { undoMark(task.id, finished) }
            refresh(); return
        }
        let id = task.id, current = generation
        writing += 1
        Task {
            let wanted = finished ? "completed" : "open"
            let reply = await Task.detached(priority: .userInitiated) { Self.blocked(asking: false) == nil ? Self.run(["-l", "JavaScript", "-e", Self.statusScript, "--", id, wanted]) : nil }.value
            writing -= 1
            if reply.flatMap({ String(data: $0, encoding: .utf8) })?.trimmingCharacters(in: .whitespacesAndNewlines) != wanted, source == .things { undoMark(id, finished) }
            if current == generation { refresh() }
        }
    }
    private var writing = 0   // 書き終わるまでは読み直さない（押す前の状態が返る）
    private func mark(_ id: String, _ finished: Bool, at index: Int) {
        done.removeAll { $0.task.id == id }
        tasks[index].isDone = finished
        if finished { done.append((index, tasks[index])) }
    }
    private func undoMark(_ id: String, _ finished: Bool) {
        completeFailed = true
        if let index = tasks.firstIndex(where: { $0.id == id }) { mark(id, !finished, at: index) }
    }

    func start() {
        checkInstalled()
        let center = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
                guard (note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.bundleIdentifier == Self.bundleID else { return }
                // 起動の直後は、まだ返事ができないことがある
                // 15秒後にもう一度読むのは、Things Cloud からの同期を待つため
                for delay in name == NSWorkspace.didLaunchApplicationNotification ? [2.0, 15] : [2] { DispatchQueue.main.asyncAfter(deadline: .now() + delay) { MainActor.assumeIsolated { self?.refresh() } } }
            }
        }
        reminders.watch { [weak self] in if self?.source == .reminders { self?.refresh() } }
        // 設定で許可して戻ってきたとき
        NotificationCenter.default.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { if self?.source == .reminders { self?.refresh() } } }
        refresh(); launchIfNeeded()
    }
    private func checkInstalled() {
        let found = demo || NSWorkspace.shared.urlForApplication(withBundleIdentifier: Self.bundleID) != nil
        if found != isInstalled { isInstalled = found; onLayout?() }
    }
    /// パネルが開いている間だけ、1分ごとに読み直す
    func opened() {
        checkInstalled(); refresh(); launchIfNeeded()
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in MainActor.assumeIsolated { self?.refresh() } }
    }
    func closed() { timer?.invalidate(); timer = nil; done = []; completeFailed = false; notice = nil; calendarFailed = false; tasks.removeAll(where: \.isDone) }

    /// asking：許可の確認を出してよいのは、ボタンを押したときだけ
    func refresh(asking: Bool = false) {
        if demo {
            tasks = TodayTask.merge((added + (isInbox ? Self.inboxSamples : source == .reminders ? Self.reminderSamples : Self.samples)).filter { task in !done.contains { $0.task.id == task.id } }, done: done); state = .ready
            lists = [.init(id: "a", title: "リマインダー", account: "iCloud"), .init(id: "b", title: "仕事", account: "iCloud")]
            return
        }
        guard isShown, !busy, writing == 0 else { return }
        if source == .reminders { refreshReminders(asking: asking); return }
        // Things を勝手に起動しない
        guard !NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleID).isEmpty else { tasks = []; state = .notRunning; return }
        busy = true
        let current = generation, inbox = isInbox
        Task {
            let result = await Task.detached(priority: .userInitiated) { Self.read(asking: asking, inbox: inbox) }.value
            guard current == generation else { return }
            busy = false
            switch result {
            case .success(let list): tasks = TodayTask.merge(list, done: done); state = .ready
            case .failure(let reason):
                // 一時的な失敗では、前に読んだ一覧を残す
                if reason.state == .failed, !tasks.isEmpty { return }
                tasks = []; state = reason.state
            }
        }
    }

    private func refreshReminders(asking: Bool) {
        switch reminders.access {
        case .fullAccess: break
        case .notDetermined:
            tasks = []; state = .unlinked
            if asking { reminders.requestAccess { [weak self] in if self?.source == .reminders { self?.refresh() } } }
            return
        default: tasks = []; state = .denied; return
        }
        let found = reminders.lists
        if found != lists { lists = found }
        busy = true
        let current = generation
        Task {
            let list = await reminders.today()
            guard current == generation else { return }
            busy = false
            if let list { tasks = TodayTask.merge(list, done: done); state = .ready } else if tasks.isEmpty { state = .failed }
        }
    }

    struct Reason: Error { let state: State }
    nonisolated private static func read(asking: Bool, inbox: Bool) -> Result<[TodayTask], Reason> {
        if let reason = blocked(asking: asking) { return .failure(reason) }
        guard let data = run(["-l", "JavaScript", "-e", script(inbox)]), let list = try? TodayTask.parse(data) else { return .failure(Reason(state: .failed)) }
        return .success(list)
    }
    /// Things に話しかけられない理由。問題がなければ nil
    nonisolated static func blocked(asking: Bool) -> Reason? {
        let target = NSAppleEventDescriptor(bundleIdentifier: bundleID)
        switch AEDeterminePermissionToAutomateTarget(target.aeDesc, typeWildCard, typeWildCard, asking) {
        case noErr: return nil
        case OSStatus(errAEEventWouldRequireUserConsent): return Reason(state: .unlinked)
        case OSStatus(errAEEventNotPermitted): return Reason(state: .denied)
        case OSStatus(procNotFound): return Reason(state: .notRunning)
        default: return Reason(state: .failed)
        }
    }
    nonisolated static func run(_ arguments: [String]) -> Data? {
        let process = Process(), pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = arguments
        process.standardOutput = pipe; process.standardError = FileHandle.nullDevice
        do { try process.run() } catch { return nil }
        // Things が応答しないときは、待ち続けない
        let limit = DispatchWorkItem { process.terminate() }
        DispatchQueue.global().asyncAfter(deadline: .now() + 20, execute: limit)
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit(); limit.cancel()
        return process.terminationStatus == 0 ? data : nil
    }

    // MARK: 追加

    func toggleSchedule() { clearFailure(); schedule = schedule == nil ? ThingsLink.firstTime(after: Date(), .autoupdatingCurrent) : nil }
    private func clearFailure() { addFailed = false; addProblem = nil }
    func beginAdd() { clearFailure(); notice = nil; calendarFailed = false; if draft == nil { draft = "" }; onEdit?() }
    func cancelAdd() { guard draft != nil else { return }; commitText?(); draft = nil; schedule = nil; clearFailure() }
    func add() {
        commitText?()   // 変換中の文字を確定する
        DispatchQueue.main.async { [weak self] in MainActor.assumeIsolated { self?.save() } }
    }
    private func save() {
        guard !isAdding, let name = draft?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else { return }
        clearFailure()
        if canSchedule, let time = schedule { save(name, at: time); return }
        if demo { added.insert(TodayTask(id: UUID().uuidString, name: name, due: nil), at: 0); draft = ""; refresh(); return }
        if source == .reminders {
            guard reminders.access == .fullAccess, reminders.add(name, to: targetList) else { addFailed = true; return }
            draft = ""; refresh(); return
        }
        isAdding = true
        let current = generation, inbox = isInbox
        Task {
            // "--" は、"-" で始まる件名をオプションと間違えさせないため
            let done = await Task.detached(priority: .userInitiated) { Self.blocked(asking: false) == nil && Self.run(["-e", Self.addScript(inbox), "--", name]) != nil }.value
            isAdding = false
            guard current == generation else { return }
            guard done else { addFailed = true; return }   // 入力は残す
            if draft != nil { draft = "" }   // 続けて入力できるように、欄は開いたまま
            refresh()
        }
    }
    /// 日時つきの追加。URL スキームは結果を返さないので、Things を読んで確かめる
    private func save(_ name: String, at time: Date) {
        guard time > Date() else { addProblem = L("tasks.past"); addFailed = true; return }
        guard let link = ThingsLink.add(name, at: time) else { addFailed = true; return }
        calendarFailed = false
        // 確かめている間に切り替えても、押したときの選択に従う
        let addsEvent = UserDefaults.standard.bool(forKey: Self.alsoCalendarKey) && calendarName?() != nil
        if demo {
            let id = UUID().uuidString
            if Calendar.current.isDateInToday(time) { added.insert(TodayTask(id: id, name: name, due: nil), at: 0) }
            finish(name, at: time, id: id, addsEvent); return
        }
        isAdding = true
        Task {
            // Things を勝手に起動しない。確かめられないときも送らない
            let ready = await Task.detached(priority: .userInitiated) { Self.blocked(asking: false) == nil }.value
            let began = Date()
            var id: String?
            if ready, await Self.send(link) { id = await Task.detached(priority: .userInitiated) { await Self.confirm(name, since: began) }.value }
            isAdding = false
            guard let id else {
                if ready { addProblem = L("tasks.linkFailed") }
                addFailed = true; return   // 入力は残す
            }
            finish(name, at: time, id: id, addsEvent)
        }
    }
    private func finish(_ name: String, at time: Date, id: String, _ addsEvent: Bool) {
        // 確かめている間に書き換えた入力は消さない
        if draft?.trimmingCharacters(in: .whitespacesAndNewlines) == name { draft = ""; schedule = nil }
        let hasEvent = addsEvent && addEvent?(name, time, id) == true
        calendarFailed = addsEvent && !hasEvent
        let text = LF(hasEvent ? "tasks.addedBoth" : "tasks.added", time.formatted(.dateTime.month(.defaultDigits).day().weekday(.abbreviated).hour().minute()))
        notice = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in MainActor.assumeIsolated { if self?.notice == text { self?.notice = nil } } }
        refresh(); onScheduled?()
    }
    /// Things を前に出さずに URL を渡す
    private static func send(_ link: URL) async -> Bool {
        guard let app = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return false }
        let configuration = NSWorkspace.OpenConfiguration(); configuration.activates = false
        return (try? await NSWorkspace.shared.open([link], withApplicationAt: app, configuration: configuration)) != nil
    }
    /// 送ったあとに作られた、同じ件名のタスクの ID
    nonisolated private static let findScript = """
    function run(argv) { const t = Application("\(bundleID)").toDos.whose({name: argv[0]}); const dates = t.creationDate(), ids = t.id(); let best = -1; dates.forEach((d, i) => { if (d.getTime() / 1000 >= Number(argv[1]) && (best < 0 || d > dates[best])) best = i }); return best < 0 ? "" : ids[best] }
    """
    nonisolated private static func confirm(_ name: String, since: Date) async -> String? {
        // 作成日時は秒より細かく残らないことがある
        let start = String(Int(since.timeIntervalSince1970) - 1)
        for _ in 0..<8 {
            try? await Task.sleep(nanoseconds: 500_000_000)
            if let id = run(["-l", "JavaScript", "-e", findScript, "--", name, start]).flatMap({ String(data: $0, encoding: .utf8) })?.trimmingCharacters(in: .whitespacesAndNewlines), !id.isEmpty { return id }
        }
        return nil
    }
    private var added: [TodayTask] = []   // 見本モードで追加したもの

    func link() { refresh(asking: true) }
    private func launchIfNeeded() {
        guard launchesThings, !isInbox, !demo, source == .things, isInstalled, NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleID).isEmpty else { return }
        launch(hidden: true)
    }
    func launch(hidden: Bool = false) {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: Self.bundleID) else { return }
        let configuration = NSWorkspace.OpenConfiguration(); configuration.activates = false; configuration.hides = hidden
        state = .loading
        NSWorkspace.shared.openApplication(at: url, configuration: configuration)
    }
    func openPrivacySettings() { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?\(source == .reminders ? "Privacy_Reminders" : "Privacy_Automation")")!) }
    func open(_ task: TodayTask? = nil) {
        if source == .reminders { RemindersSource.open(task); return }
        var link = URLComponents(string: "things:///show")!
        link.queryItems = [URLQueryItem(name: "id", value: task?.id ?? (isInbox ? "inbox" : "today"))]
        if let url = link.url { NSWorkspace.shared.open(url) }
    }
    private static let samples = ["請求書を送る", "スライドの修正", "会場の予約を確認", "領収書の整理", "とても長い名前のタスクが入ったときに末尾が省略されるかの確認用", "メールの返信", "バックアップ", "年賀状", "本を返す", "写真の整理", "11件目", "12件目"].enumerated().map {
        TodayTask(id: "\($0.offset)", name: $0.element, due: $0.offset == 0 ? Date() : $0.offset == 2 ? Date().addingTimeInterval(5 * 86400) : nil)
    }
    private static let inboxSamples = ["アイデアのメモ", "あとで読む記事", "電池を買う", "とても長い名前のタスクがインボックスに入ったときの確認用"].enumerated().map { TodayTask(id: "i\($0.offset)", name: $0.element, due: nil) }
    private static let reminderSamples = [
        TodayTask(id: "r0", name: "期限を過ぎたもの", due: Date().addingTimeInterval(-2 * 86400)),
        TodayTask(id: "r1", name: "時刻のあるもの", due: nil, time: Calendar.current.date(bySettingHour: 23, minute: 30, second: 0, of: Date())),
        TodayTask(id: "r2", name: "時刻のないもの", due: nil),
    ]
}
