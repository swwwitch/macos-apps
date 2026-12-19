import AppKit
import SwiftUI

/// 一覧の1行（検索結果、またはフォルダーの中身）
struct Row: Identifiable {
    let catalog: Catalog
    let item: CatalogItem
    /// ドライブの一番上からの、入っているフォルダーのパス
    let folderPath: String
    var driveID: String { catalog.info.driveID }
    var id: String { "\(driveID)/\(item.id)" }
    var relativePath: String { folderPath.isEmpty ? item.name : folderPath + "/" + item.name }
}

/// 左の一覧の1台（カタログがある・つないでいる、のどちらか、または両方）
struct Drive: Identifiable {
    let id: String
    var catalog: Catalog?
    var volume: Volume?
    var memo = ""
    var name: String { volume?.name ?? catalog?.info.name ?? "" }
    var isConnected: Bool { volume != nil }
    var capacity: Int64 { volume?.capacity ?? catalog?.info.capacity ?? 0 }
}

struct Status: Equatable {
    var text: String
    var isWarning = false
}

@MainActor
final class AppModel: ObservableObject {
    static let allDrives = ""
    nonisolated static let rowLimit = 5000
    static let sharedKeys: Set<String> = ["autoUpdate", "includePackageContents"]

    struct Scan { let cancel = CancelFlag(); let done = DispatchSemaphore(value: 0); var count = 0 }
    enum Mode: Equatable { case noCatalogs, prompt, notCataloged, browse, results }

    @Published private(set) var drives: [Drive] = []
    @Published private(set) var scans: [String: Scan] = [:]
    /// 取り出している最中のドライブ
    @Published private(set) var ejecting: Set<String> = []
    @Published private(set) var rows: [Row] = []
    @Published private(set) var total = 0
    @Published private(set) var mode = Mode.noCatalogs
    /// 開いているフォルダーまでの並び（一番上は含めない）
    @Published private(set) var crumbs: [CatalogItem] = []
    @Published private(set) var status: Status?
    @Published private(set) var focusRequests = 0
    @Published var selectedRow: Row.ID?
    @Published var query = "" { didSet { if query != oldValue { status = nil; refresh(after: 0.12) } } }
    @Published var kind = KindFilter.all { didSet { if kind != oldValue { refresh() } } }
    @Published private(set) var sort = SortKey.name
    @Published private(set) var ascending = true
    @Published var selection = AppModel.allDrives { didSet { if selection != oldValue { folder = CatalogWriter.rootID; status = nil; refresh() } } }

    private let store: CatalogStore
    private let defaults = UserDefaults.standard
    private var catalogs: [String: Catalog] = [:]
    private var memos: [String: String] = [:]
    private var pendingMemos: [String: DispatchWorkItem] = [:]
    private var folder = CatalogWriter.rootID
    private var rowToSelect: Row.ID?
    private var searching: Task<Void, Never>?
    private var observers: [NSObjectProtocol] = []

    init(store: CatalogStore = .standard) {
        self.store = store
        store.removeLeftovers()
        let loaded = store.load()
        for catalog in loaded.catalogs { adopt(catalog) }
        if !loaded.broken.isEmpty { status = Status(text: LF("status.broken", loaded.broken.count), isWarning: true) }
        refreshDrives(); refresh()
        let center = NSWorkspace.shared.notificationCenter
        func observe(_ name: Notification.Name, _ action: @escaping @MainActor (URL?) -> Void) {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { note in
                let url = note.userInfo?[NSWorkspace.volumeURLUserInfoKey] as? URL
                MainActor.assumeIsolated { action(url) }
            })
        }
        observe(NSWorkspace.didMountNotification) { [weak self] in self?.mounted($0) }
        observe(NSWorkspace.didUnmountNotification) { [weak self] _ in self?.refreshDrives() }
        observe(NSWorkspace.didRenameVolumeNotification) { [weak self] _ in self?.refreshDrives() }
        observe(NSWorkspace.willUnmountNotification) { [weak self] in self?.willUnmount($0) }
    }

    // MARK: ドライブ

    var selectedDrive: Drive? { drives.first { $0.id == selection } }
    var isScanning: Bool { !scans.isEmpty }
    var catalogedCount: Int { catalogs.count }

    private func adopt(_ catalog: Catalog) {
        let id = catalog.info.driveID
        catalogs[id] = catalog
        if pendingMemos[id] == nil { memos[id] = catalog.info.memo }
    }

    private func refreshDrives() {
        let volumes = Dictionary(Volumes.external().map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        drives = Set(volumes.keys).union(catalogs.keys)
            .map { Drive(id: $0, catalog: catalogs[$0], volume: volumes[$0], memo: memos[$0] ?? "") }
            .sorted { $0.name == $1.name ? $0.id < $1.id : $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        // カタログのないドライブを外したら「すべて」へ戻す
        if selection != Self.allDrives, !drives.contains(where: { $0.id == selection }) { selection = Self.allDrives }
    }

    private func mounted(_ url: URL?) {
        refreshDrives()
        refresh()
        guard defaults.bool(forKey: "autoUpdate"), let url, let drive = drives.first(where: { $0.volume?.url.standardizedFileURL == url.standardizedFileURL }),
              let catalog = drive.catalog, Date().timeIntervalSince(catalog.info.scannedAt) > 600 else { return }   // スリープ復帰のつなぎ直しで読み直さない
        build(drive.id, byUser: false)
    }

    /// 取り出しを妨げないよう、読むのをやめて少しだけ待つ
    private func willUnmount(_ url: URL?) {
        guard let url, let id = drives.first(where: { $0.volume?.url.standardizedFileURL == url.standardizedFileURL })?.id, let scan = scans[id] else { return }
        scan.cancel.cancel()
        _ = scan.done.wait(timeout: .now() + 2)
    }

    // MARK: 取り出し

    func canEject(_ id: String) -> Bool {
        scans[id] == nil && !ejecting.contains(id) && drives.first { $0.id == id }?.isConnected == true
    }

    func eject(_ id: String) {
        guard canEject(id), let volume = drives.first(where: { $0.id == id })?.volume else { return }
        ejecting.insert(id)
        status = nil
        Volumes.eject(volume) { [weak self] remaining, error in
            DispatchQueue.main.async { MainActor.assumeIsolated { self?.ejected(id, volume.name, remaining, error as NSError?) } }
        }
    }

    /// 取り出しが終わったら1回だけ呼ぶ（終了を待たせるため）
    var onEjectFinished: (() -> Void)?

    private func ejected(_ id: String, _ name: String, _ remaining: [String], _ error: NSError?) {
        ejecting.remove(id)
        if ejecting.isEmpty { onEjectFinished?(); onEjectFinished = nil }
        refreshDrives(); refresh()
        guard let error else {
            status = remaining.isEmpty ? Status(text: LF("status.ejected", name))
                : Status(text: LF("status.unmounted", name, remaining.joined(separator: L("list.separator"))), isWarning: true)
            return
        }
        // 使っているアプリがわかれば、その名前を出す
        let pid = (error.userInfo[NSFileManagerUnmountDissentingProcessIdentifierErrorKey] as? NSNumber)?.int32Value
        if let app = pid.flatMap({ NSRunningApplication(processIdentifier: $0)?.localizedName }) {
            status = Status(text: LF("status.ejectInUseBy", name, app), isWarning: true)
        } else if error.domain == NSCocoaErrorDomain, error.code == CocoaError.Code.fileManagerUnmountBusy.rawValue {
            status = Status(text: LF("status.ejectInUse", name), isWarning: true)
        } else { status = Status(text: LF("status.ejectFailed", name, error.localizedDescription), isWarning: true) }
    }

    // MARK: カタログの作成・更新・削除

    func build(_ id: String, byUser: Bool = true) {
        guard scans[id] == nil, !ejecting.contains(id), let volume = drives.first(where: { $0.id == id })?.volume else { return }
        flushMemo(id)
        let scan = Scan()
        scans[id] = scan
        status = nil
        let store = store, hadCatalog = catalogs[id] != nil
        var scanner = DriveScanner(root: volume.url)
        scanner.includesPackageContents = defaults.bool(forKey: "includePackageContents")
        DispatchQueue.global(qos: .userInitiated).async { [weak self, scanner] in
            let result = Result {
                try store.build(volume.catalogInfo, scanner: scanner, cancel: scan.cancel) { count in
                    DispatchQueue.main.async { MainActor.assumeIsolated { self?.scans[id]?.count = count } }
                }
                return try Catalog(url: store.url(for: id))
            }
            scan.done.signal()
            DispatchQueue.main.async { MainActor.assumeIsolated { self?.finished(id, volume.name, result, hadCatalog: hadCatalog, byUser: byUser) } }
        }
    }

    func cancelBuild(_ id: String) { scans[id]?.cancel.cancel() }

    /// 終了の前に、作成中のものを止めて待つ
    func cancelAll() {
        for scan in scans.values { scan.cancel.cancel() }
        for scan in scans.values { _ = scan.done.wait(timeout: .now() + 2) }
    }

    private func finished(_ id: String, _ name: String, _ result: Result<Catalog, Error>, hadCatalog: Bool, byUser: Bool) {
        scans[id] = nil
        switch result {
        case .success(let catalog):
            adopt(catalog)
            refreshDrives()
            if selection == id { keepFolder(in: catalog) }
            refresh()
            var text = LF(hadCatalog ? "status.updated" : "status.created", name, number(catalog.info.files), number(catalog.info.folders))
            if catalog.info.unreadable > 0 { text += " " + LF("status.unreadable", number(catalog.info.unreadable)) }
            status = Status(text: text, isWarning: catalog.info.unreadable > 0)
            notify(LF(hadCatalog ? "notify.updated" : "notify.created", name), LF("drive.counts", number(catalog.info.files), number(catalog.info.folders)))
        case .failure(let error):
            refreshDrives()
            if error as? CatalogError == .cancelled { status = Status(text: LF("status.cancelled", name)); return }
            status = Status(text: LF("status.failed", name) + " " + error.localizedDescription, isWarning: true)
            notify(LF("status.failed", name), error.localizedDescription)
            if byUser { alertFailure(name, error) }
        }
    }

    private func notify(_ title: String, _ body: String) {
        NotificationPreferences.shared.post(title: title, body: body, enabledKey: "notifyCompletion", enabledDefault: false)
    }

    private func alertFailure(_ name: String, _ error: Error) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = LF("status.failed", name)
        alert.informativeText = error.localizedDescription
        alert.addButton(withTitle: L("button.ok"))
        if case .unreadable = error as? CatalogError { alert.addButton(withTitle: L("button.privacy")) }
        if alert.runModal() == .alertSecondButtonReturn { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_FilesAndFolders")!) }
    }

    /// カタログだけをゴミ箱へ（ドライブの中身には触れない）
    func deleteCatalog(_ id: String) {
        guard scans[id] == nil, let drive = drives.first(where: { $0.id == id }), drive.catalog != nil else { return }
        let alert = NSAlert()
        alert.messageText = LF("delete.title", drive.name)
        alert.informativeText = L("delete.detail")
        alert.addButton(withTitle: L("button.cancel"))
        alert.addButton(withTitle: L("button.delete"))
        alert.buttons[0].keyEquivalent = "\u{1b}"
        alert.buttons[1].keyEquivalent = ""
        guard alert.runModal() == .alertSecondButtonReturn else { return }
        flushMemo(id)
        do {
            try store.trash(id)
            catalogs[id] = nil; memos[id] = nil
            refreshDrives(); refresh()
            status = Status(text: LF("status.deleted", drive.name))
        } catch { status = Status(text: error.localizedDescription, isWarning: true) }
    }

    func showStoreFolder() {
        try? store.prepare()
        NSWorkspace.shared.open(store.folder)
    }

    // MARK: メモ

    func setMemo(_ memo: String, for id: String) {
        guard catalogs[id] != nil, memos[id] != memo else { return }
        memos[id] = memo
        if let index = drives.firstIndex(where: { $0.id == id }) { drives[index].memo = memo }
        pendingMemos[id]?.cancel()
        let work = DispatchWorkItem { [weak self] in MainActor.assumeIsolated { self?.flushMemo(id) } }
        pendingMemos[id] = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6, execute: work)
    }

    private func flushMemo(_ id: String) {
        guard let work = pendingMemos[id] else { return }
        work.cancel()
        // 入れ替えの最中は、作り終えてから書く
        if scans[id] != nil { DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in self?.flushMemo(id) }; return }
        pendingMemos[id] = nil
        guard let memo = memos[id] else { return }
        do { try Catalog.saveMemo(memo, at: store.url(for: id)) } catch { status = Status(text: error.localizedDescription, isWarning: true) }
    }

    func flushMemos() { for id in pendingMemos.keys { flushMemo(id) } }

    // MARK: 検索とフォルダーの中身

    private func refresh(after delay: Double = 0) {
        searching?.cancel()
        let words = SearchText.words(query), kind = kind, sort = sort, ascending = ascending, folder = folder
        let scope = selection == Self.allDrives ? Array(catalogs.values) : [catalogs[selection]].compactMap { $0 }
        if catalogs.isEmpty && selection == Self.allDrives { show(.noCatalogs); return }
        if scope.isEmpty { show(.notCataloged); return }
        let isSearch = !words.isEmpty || kind != .all
        if !isSearch && selection == Self.allDrives { show(.prompt); return }
        searching = Task { [weak self] in
            if delay > 0 { try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000)) }
            if Task.isCancelled { return }
            let result = await Task.detached(priority: .userInitiated) { () -> Result<([Row], Int, [CatalogItem]), Error> in
                Result {
                    if isSearch {
                        let found = try CatalogSearch.run(scope, words: words, kind: kind, sort: sort, ascending: ascending, limit: Self.rowLimit)
                        return (found.hits.map { Row(catalog: $0.catalog, item: $0.item, folderPath: $0.folderPath) }, found.total, [])
                    }
                    let path = try scope[0].path(of: folder)
                    let items = try scope[0].children(of: folder).sorted { CatalogSearch.precedes($0, $1, sort, ascending) }
                    return (items.map { Row(catalog: scope[0], item: $0, folderPath: path) }, items.count, try scope[0].ancestors(of: folder))
                }
            }.value
            guard let self, !Task.isCancelled else { return }
            switch result {
            case .success(let (rows, total, crumbs)): self.show(isSearch ? .results : .browse, rows: rows, total: total, crumbs: crumbs)
            case .failure(let error): self.status = Status(text: error.localizedDescription, isWarning: true)
            }
        }
    }

    private func show(_ mode: Mode, rows: [Row] = [], total: Int = 0, crumbs: [CatalogItem] = []) {
        self.mode = mode; self.rows = rows; self.total = total; self.crumbs = crumbs
        let wanted = rowToSelect ?? selectedRow
        rowToSelect = nil
        selectedRow = rows.contains { $0.id == wanted } ? wanted : nil
    }

    func setSort(_ key: SortKey, ascending: Bool) {
        guard key != sort || ascending != self.ascending else { return }
        sort = key; self.ascending = ascending
        refresh()
    }

    func openFolder(_ id: Int64) {
        guard folder != id else { return }
        folder = id; status = nil
        refresh()
    }

    /// 更新でカタログの番号が変わるので、同じ場所のフォルダーを開き直す（無くなっていれば一番上）
    private func keepFolder(in catalog: Catalog) {
        var current = CatalogWriter.rootID
        for crumb in crumbs {
            guard let next = try? catalog.children(of: current).first(where: { $0.name == crumb.name && $0.kind != .file }) else { current = CatalogWriter.rootID; break }
            current = next.id
        }
        folder = current
    }

    var canGoUp: Bool { mode == .browse && !crumbs.isEmpty }
    func goUp() {
        guard canGoUp, let current = crumbs.last else { return }
        rowToSelect = "\(selection)/\(current.id)"
        openFolder(current.parent)
    }

    /// 検索結果から、カタログの中のその場所を開く
    func showInCatalog(_ row: Row) { go(to: row.item.parent, in: row, selecting: row.id) }

    private func go(to target: Int64, in row: Row, selecting: Row.ID?) {
        selection = row.driveID
        query = ""; kind = .all
        folder = target; status = nil; rowToSelect = selecting
        refresh()
    }

    func requestSearchFocus() { focusRequests += 1 }

    // MARK: 項目を開く

    var currentRow: Row? { rows.first { $0.id == selectedRow } }
    func volume(of row: Row) -> Volume? { drives.first { $0.id == row.driveID }?.volume }

    /// ダブルクリック・Return：フォルダーはカタログの中で開く。ファイルは Finder で表示する
    func activate(_ row: Row) {
        if row.item.kind == .folder { go(to: row.item.id, in: row, selecting: nil) } else { reveal(row) }
    }

    func reveal(_ row: Row) { withFile(row) { NSWorkspace.shared.activateFileViewerSelecting([$0]) } }
    func open(_ row: Row) { withFile(row) { NSWorkspace.shared.open($0) } }

    private func withFile(_ row: Row, _ action: (URL) -> Void) {
        let name = row.catalog.info.name, memo = memos[row.driveID] ?? ""
        guard let volume = volume(of: row) else {
            status = Status(text: LF("status.connect", name) + (memo.isEmpty ? "" : " " + LF("status.memo", memo)), isWarning: true)
            return
        }
        let url = volume.url.appendingPathComponent(row.relativePath)
        guard (try? url.checkResourceIsReachable()) == true else { status = Status(text: LF("status.moved", row.item.displayName), isWarning: true); return }
        status = nil
        action(url)
    }

    func copyPath(_ row: Row) {
        let base = volume(of: row)?.url.path ?? "/Volumes/" + row.catalog.info.name
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(base + "/" + row.relativePath, forType: .string)
        status = Status(text: L("status.copied"))
    }
}

func number(_ value: Int) -> String { NumberFormatter.localizedString(from: NSNumber(value: value), number: .decimal) }
func byteText(_ value: Int64) -> String { ByteCountFormatter.string(fromByteCount: value, countStyle: .file) }
