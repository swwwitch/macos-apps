import AppKit
import Carbon

/// Things の「今日」のタスクを AppleScript（JXA）で読む。読み取りだけで、変更はしない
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
    private let demo = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)["demoEvents"] != nil

    nonisolated private static let script = """
    const d = Application("\(bundleID)").lists.byId("TMTodayListSource").toDos;
    JSON.stringify({ids: d.id(), names: d.name(), statuses: d.status(), due: d.dueDate().map(x => x ? x.getTime() / 1000 : null)})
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
        if demo { tasks = Self.samples; state = .ready; return }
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
        let target = NSAppleEventDescriptor(bundleIdentifier: bundleID)
        switch AEDeterminePermissionToAutomateTarget(target.aeDesc, typeWildCard, typeWildCard, asking) {
        case noErr: break
        case OSStatus(errAEEventWouldRequireUserConsent): return .failure(Reason(state: .unlinked))
        case OSStatus(errAEEventNotPermitted): return .failure(Reason(state: .denied))
        case OSStatus(procNotFound): return .failure(Reason(state: .notRunning))
        default: return .failure(Reason(state: .failed))
        }
        let process = Process(), pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-l", "JavaScript", "-e", script]
        process.standardOutput = pipe; process.standardError = FileHandle.nullDevice
        do { try process.run() } catch { return .failure(Reason(state: .failed)) }
        // Things が応答しないときは、待ち続けない
        let limit = DispatchWorkItem { process.terminate() }
        DispatchQueue.global().asyncAfter(deadline: .now() + 20, execute: limit)
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit(); limit.cancel()
        guard process.terminationStatus == 0, let list = try? ThingsTask.parse(data) else { return .failure(Reason(state: .failed)) }
        return .success(list)
    }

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
