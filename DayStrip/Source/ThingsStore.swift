import AppKit
import Carbon

/// Things の「今日」のタスクを AppleScript（JXA）で読み、新しいタスクを追加する。すでにあるタスクの完了・変更はしない
@MainActor final class ThingsStore: ObservableObject {
    enum State: Equatable { case notRunning, unlinked, loading, ready, denied, failed }
    nonisolated static let bundleID = "com.culturedcode.ThingsMac"
    @Published private(set) var state = State.loading
    @Published private(set) var tasks: [ThingsTask] = [] { didSet { if tasks.count != oldValue.count { onLayout?() } } }
    static let limit = 10
    var shown: [ThingsTask] { Array(tasks.prefix(Self.limit)) }
    /// 全幅では3列、半分の幅では2列
    func rows(columns: Int) -> Int { (shown.count + columns - 1) / columns }
    @Published private(set) var isInstalled = false
    @Published var enabled = UserDefaults.standard.object(forKey: "showsThings") as? Bool ?? true {
        didSet { UserDefaults.standard.set(enabled, forKey: "showsThings"); refresh(); onLayout?() }
    }
    var isShown: Bool { isInstalled && enabled }
    var onLayout: (() -> Void)?
    private var timer: Timer?
    private var busy = false
    /// 入力中の新しいタスク。nil なら入力欄を出さない
    @Published var draft: String?
    @Published private(set) var isAdding = false
    @Published private(set) var addFailed = false
    var onEdit: (() -> Void)?
    var commitText: (() -> Void)?
    private let demo = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)["demoEvents"] != nil

    nonisolated private static let script = """
    const d = Application("\(bundleID)").lists.byId("TMTodayListSource").toDos;
    JSON.stringify({ids: d.id(), names: d.name(), statuses: d.status(), due: d.dueDate().map(x => x ? x.getTime() / 1000 : null)})
    """

    /// 件名は引数で渡し、スクリプトの文には混ぜない
    nonisolated private static let addScript = """
    on run argv
        tell application id "\(bundleID)"
            set added to make new to do with properties {name:(item 1 of argv)} at beginning of list id "TMTodayListSource"
            return id of added
        end tell
    end run
    """

    func start() {
        checkInstalled()
        let center = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
                guard (note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.bundleIdentifier == Self.bundleID else { return }
                // 起動の直後は、まだ返事ができないことがある
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { MainActor.assumeIsolated { self?.refresh() } }
            }
        }
        refresh()
    }
    private func checkInstalled() {
        let found = demo || NSWorkspace.shared.urlForApplication(withBundleIdentifier: Self.bundleID) != nil
        if found != isInstalled { isInstalled = found; onLayout?() }
    }
    /// パネルが開いている間だけ、1分ごとに読み直す
    func opened() {
        checkInstalled(); refresh()
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in MainActor.assumeIsolated { self?.refresh() } }
    }
    func closed() { timer?.invalidate(); timer = nil }

    /// asking：許可の確認を出してよいのは、ボタンを押したときだけ
    func refresh(asking: Bool = false) {
        if demo { tasks = added + Self.samples; state = .ready; return }
        guard isShown, !busy else { return }
        // Things を勝手に起動しない
        guard !NSRunningApplication.runningApplications(withBundleIdentifier: Self.bundleID).isEmpty else { tasks = []; state = .notRunning; return }
        busy = true
        Task {
            let result = await Task.detached(priority: .userInitiated) { Self.read(asking: asking) }.value
            busy = false
            switch result {
            case .success(let list): tasks = list; state = .ready
            case .failure(let reason):
                // 一時的な失敗では、前に読んだ一覧を残す
                if reason.state == .failed, !tasks.isEmpty { return }
                tasks = []; state = reason.state
            }
        }
    }

    private struct Reason: Error { let state: State }
    nonisolated private static func read(asking: Bool) -> Result<[ThingsTask], Reason> {
        if let reason = blocked(asking: asking) { return .failure(reason) }
        guard let data = run(["-l", "JavaScript", "-e", script]), let list = try? ThingsTask.parse(data) else { return .failure(Reason(state: .failed)) }
        return .success(list)
    }
    /// Things に話しかけられない理由。問題がなければ nil
    nonisolated private static func blocked(asking: Bool) -> Reason? {
        let target = NSAppleEventDescriptor(bundleIdentifier: bundleID)
        switch AEDeterminePermissionToAutomateTarget(target.aeDesc, typeWildCard, typeWildCard, asking) {
        case noErr: return nil
        case OSStatus(errAEEventWouldRequireUserConsent): return Reason(state: .unlinked)
        case OSStatus(errAEEventNotPermitted): return Reason(state: .denied)
        case OSStatus(procNotFound): return Reason(state: .notRunning)
        default: return Reason(state: .failed)
        }
    }
    nonisolated private static func run(_ arguments: [String]) -> Data? {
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

    func beginAdd() { addFailed = false; if draft == nil { draft = "" }; onEdit?() }
    func cancelAdd() { guard draft != nil else { return }; commitText?(); draft = nil; addFailed = false }
    func add() {
        commitText?()   // 変換中の文字を確定する
        DispatchQueue.main.async { [weak self] in MainActor.assumeIsolated { self?.save() } }
    }
    private func save() {
        guard !isAdding, let name = draft?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else { return }
        addFailed = false
        if demo { added.insert(ThingsTask(id: UUID().uuidString, name: name, due: nil), at: 0); draft = ""; refresh(); return }
        isAdding = true
        Task {
            // "--" は、"-" で始まる件名をオプションと間違えさせないため
            let done = await Task.detached(priority: .userInitiated) { Self.blocked(asking: false) == nil && Self.run(["-e", Self.addScript, "--", name]) != nil }.value
            isAdding = false
            guard done else { addFailed = true; return }   // 入力は残す
            if draft != nil { draft = "" }   // 続けて入力できるように、欄は開いたまま
            refresh()
        }
    }
    private var added: [ThingsTask] = []   // 見本モードで追加したもの

    func link() { refresh(asking: true) }
    func launch() {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: Self.bundleID) else { return }
        let configuration = NSWorkspace.OpenConfiguration(); configuration.activates = false
        state = .loading
        NSWorkspace.shared.openApplication(at: url, configuration: configuration)
    }
    func openPrivacySettings() { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation")!) }
    func open(_ task: ThingsTask? = nil) {
        var link = URLComponents(string: "things:///show")!
        link.queryItems = [URLQueryItem(name: "id", value: task?.id ?? "today")]
        if let url = link.url { NSWorkspace.shared.open(url) }
    }
    private static let samples = ["請求書を送る", "スライドの修正", "会場の予約を確認", "領収書の整理", "とても長い名前のタスクが入ったときに末尾が省略されるかの確認用", "メールの返信", "バックアップ", "年賀状", "本を返す", "写真の整理", "11件目", "12件目"].enumerated().map {
        ThingsTask(id: "\($0.offset)", name: $0.element, due: $0.offset == 0 ? Date() : $0.offset == 2 ? Date().addingTimeInterval(5 * 86400) : nil)
    }
}
