import ImageIO
import SwiftUI

/// 服装の記録。会った人の名前を含むので、端末の中と、利用者自身の iCloud だけに保存する（設定の書き出し・同期には入れない）。Mac 版と iPhone 版で共用
@MainActor final class OutfitStore: ObservableObject {
    enum Sync: Equatable { case unavailable, waiting(Int), done, failed }
    @Published private(set) var items: [Outfit] = []
    @Published var selection: String?
    @Published private(set) var saveFailed = false
    @Published private(set) var sync = Sync.unavailable
    /// 写真が届くたびに増える
    @Published private(set) var photoRevision = 0
    var isWaiting: Bool { if case .waiting = sync { return true }; return false }
    /// 削除の印を含むすべて
    private var all: [Outfit] = [] { didSet { items = all.filter { !$0.deleted } } }
    private let home: URL?
    private let folder: @Sendable () -> URL?
    private var file: URL? { home?.appendingPathComponent("outfits.json") }
    private var photos: URL? { home?.appendingPathComponent("OutfitPhotos", isDirectory: true) }
    private var isSyncing = false, syncsAgain = false
    private var soon: Task<Void, Never>?
    nonisolated static let demo = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)["demoEvents"] != nil

    init(home: URL? = OutfitStore.defaultHome, folder: @escaping @Sendable () -> URL? = OutfitFolder.locate) {
        self.home = home; self.folder = folder
        load()
    }
    /// init の中では didSet が働かないので、分けて読む
    private func load() {
        guard let file else { all = Self.samples; return }
        guard let data = try? Data(contentsOf: file) else { return }
        if let saved = try? JSONDecoder().decode([Outfit].self, from: data) { all = saved; return }
        // 読めないファイルを上書きして消さないよう、別の名前で残す
        try? FileManager.default.moveItem(at: file, to: file.deletingPathExtension().appendingPathExtension("broken-\(Int(Date().timeIntervalSince1970)).json"))
    }
    nonisolated static var defaultHome: URL? {
        demo ? nil : FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("DayStrip", isDirectory: true)
    }

    @discardableResult func add() -> String {
        var item = Outfit(id: UUID().uuidString, day: Milestone.text(Date())); item.updated = Self.now
        all.append(item); selection = item.id; save()
        return item.id
    }
    func remove(_ id: String) {
        update(id) { $0.erase() }
        if selection == id { selection = nil }
        dropRemovedPhotos()
    }
    /// 何も入れずに閉じた記録を残さない
    func removeIfBlank(_ id: String) { if items.first(where: { $0.id == id })?.isBlank == true { remove(id) } }
    func update(_ id: String, _ change: (inout Outfit) -> Void) {
        guard let index = all.firstIndex(where: { $0.id == id }) else { return }
        var item = all[index]
        change(&item)
        guard item != all[index] else { return }
        item.updated = Self.now
        all[index] = item; save()
    }
    /// 端末の間で、読み書きしても値が変わらないよう、ミリ秒に丸める
    private static var now: Date { Date(timeIntervalSinceReferenceDate: (Date().timeIntervalSinceReferenceDate * 1000).rounded() / 1000) }

    private func save() {
        guard let file else { return }
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try encoder.encode(all).write(to: file, options: .atomic)
            try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
            saveFailed = false
        } catch { saveFailed = true }
        syncSoon()
    }

    // MARK: 写真

    func photoURL(_ name: String) -> URL? { OutfitMerge.isSafe(name) ? photos?.appendingPathComponent(name + ".jpg") : nil }
    /// 保存できたときだけ記録に加える
    @discardableResult func addPhoto(_ jpeg: Data, to id: String) -> Bool {
        let stamp = DateFormatter(); stamp.locale = Locale(identifier: "en_US_POSIX"); stamp.timeZone = TimeZone(identifier: "UTC"); stamp.dateFormat = "yyyyMMddHHmmss"
        let name = stamp.string(from: Date()) + "-" + UUID().uuidString
        guard let photos, let url = photoURL(name) else { return false }
        do {
            try FileManager.default.createDirectory(at: photos, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
            try jpeg.write(to: url, options: .atomic)
        } catch { saveFailed = true; return false }
        update(id) { $0.photos.append(name) }
        return true
    }
    func removePhoto(_ name: String, from id: String) { update(id) { $0.removePhoto(name) }; dropRemovedPhotos() }
    private func dropRemovedPhotos() {
        for name in all.flatMap(\.removedPhotos) { if let url = photoURL(name) { try? FileManager.default.removeItem(at: url) } }
    }

    // MARK: 同期

    /// 入力のたびに書き込まないよう、少し待つ
    func syncSoon() {
        soon?.cancel()
        soon = Task { try? await Task.sleep(for: .seconds(1.5)); if !Task.isCancelled { await syncNow() } }
    }
    func syncNow() async {
        guard let home else { return }
        if isSyncing { syncsAgain = true; return }
        isSyncing = true; defer { isSyncing = false }
        repeat {
            syncsAgain = false
            let local = all, folder = folder, photos = home.appendingPathComponent("OutfitPhotos", isDirectory: true)
            let result = await Task.detached(priority: .utility) { () -> OutfitFolder.Result? in
                folder().map { OutfitFolder(root: $0).exchange(local, photos: photos) }
            }.value
            guard let result else { sync = .unavailable; continue }
            // 待っている間に編集した分を失わないよう、いまの内容ともう一度まとめる
            let merged = OutfitMerge.merged(all, result.items)
            if merged != all { all = merged; save() }
            if result.newPhotos > 0 { photoRevision += 1 }
            dropRemovedPhotos()
            sync = result.failed ? .failed : result.waiting > 0 ? .waiting(result.waiting) : .done
        } while syncsAgain
    }

    private static var samples: [Outfit] {
        [(0, "紺のジャケット、白シャツ", "見本 太郎、見本 花子", "打ち合わせ"), (-6, "グレーのセーター", "見本 花子", "ランチ"), (-20, "黒のコート、タートルネック", "見本 太郎", "セミナー"), (-34, "ベージュのカーディガン", "", "買い物")].map { days, wear, people, place in
            var item = Outfit(id: "\(days)", day: Milestone.text(Calendar.current.date(byAdding: .day, value: days, to: Date())!))
            item.wear = wear; item.people = people; item.place = place
            return item
        }
    }
}

/// iCloud Drive の「DayStrip」フォルダー。1件を1つの JSON、写真を1枚ずつの JPEG にして、端末どうしの書き込みがぶつからないようにする
struct OutfitFolder: Sendable {
    struct Result: Sendable { var items: [Outfit]; var waiting = 0, newPhotos = 0; var failed = false }
    let root: URL
    static let container = "iCloud.jp.dtp-transit.daystrip"

    /// iCloud を使えないとき、Mac で iPhone 版をまだ使っていないときは nil。時間がかかることがあるので、メインスレッドで呼ばない
    static let locate: @Sendable () -> URL? = {
        #if os(macOS)
        // iPhone 版が作ったフォルダーだけを使い、Mac からは作らない
        let base = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Mobile Documents/" + container.replacingOccurrences(of: ".", with: "~"), isDirectory: true)
        guard FileManager.default.fileExists(atPath: base.path) else { return nil }
        #else
        guard let base = FileManager.default.url(forUbiquityContainerIdentifier: container) else { return nil }
        #endif
        return base.appendingPathComponent("Documents/Outfits", isDirectory: true)
    }

    func exchange(_ local: [Outfit], photos: URL) -> Result {
        let files = FileManager.default
        var result = Result(items: local)
        do {
            try files.createDirectory(at: root, withIntermediateDirectories: true)
            try files.createDirectory(at: photos, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        } catch { result.failed = true; return result }
        guard let names = try? files.contentsOfDirectory(atPath: root.path) else { result.failed = true; return result }

        // まだ届いていないものは取り寄せを頼み、次の機会に読む。届くまでは上書きもしない
        var present = Set<String>(), waiting = Set<String>()
        for name in names {
            if name.hasPrefix("."), name.hasSuffix(".icloud") { waiting.insert(String(name.dropFirst().dropLast(7))); continue }
            guard name.hasSuffix(".json") || name.hasSuffix(".jpg") else { continue }
            let status = try? root.appendingPathComponent(name).resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey]).ubiquitousItemDownloadingStatus
            if let status, status != .current { waiting.insert(name) } else { present.insert(name) }
        }
        for name in waiting { try? files.startDownloadingUbiquitousItem(at: root.appendingPathComponent(name)) }

        var current: [String: Outfit] = [:], remote: [Outfit] = [], conflicts: [String: [NSFileVersion]] = [:], unreadable = Set<String>()
        for name in present.sorted() where name.hasSuffix(".json") {
            let url = root.appendingPathComponent(name), id = String(name.dropLast(5))
            guard let data = read(url), let item = try? JSONDecoder().decode(Outfit.self, from: data), item.id == id else { unreadable.insert(id); continue }
            current[id] = item; remote.append(item)
            // 2台で同時に編集したときの、もう一方の版
            for version in NSFileVersion.unresolvedConflictVersionsOfItem(at: url) ?? [] {
                guard let data = try? Data(contentsOf: version.url), let other = try? JSONDecoder().decode(Outfit.self, from: data), other.id == id else { continue }
                remote.append(other); conflicts[id, default: []].append(version)
            }
        }
        result.failed = !unreadable.isEmpty
        result.items = OutfitMerge.merged(local, remote)

        for item in result.items {
            // 写真を先に送る。受け取る側で、写真のない記録が先に見えるのを短くする
            for photo in item.photos where OutfitMerge.isSafe(photo) {
                let name = photo + ".jpg", mine = photos.appendingPathComponent(name), theirs = root.appendingPathComponent(name)
                let hasMine = files.fileExists(atPath: mine.path)
                if hasMine, !present.contains(name), !waiting.contains(name) {
                    guard let data = try? Data(contentsOf: mine), write(data, to: theirs) else { result.failed = true; continue }
                } else if !hasMine, present.contains(name) {
                    guard let data = read(theirs), (try? data.write(to: mine, options: .atomic)) != nil else { result.failed = true; continue }
                    result.newPhotos += 1
                } else if !hasMine { waiting.insert(name) }
            }
            for photo in item.removedPhotos where OutfitMerge.isSafe(photo) && (present.contains(photo + ".jpg") || waiting.contains(photo + ".jpg")) {
                delete(root.appendingPathComponent(photo + ".jpg")); waiting.remove(photo + ".jpg")
            }
            let name = item.id + ".json"
            guard OutfitMerge.isSafe(item.id), !waiting.contains(name), !unreadable.contains(item.id) else { continue }
            if current[item.id] != item {
                let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                guard let data = try? encoder.encode(item), write(data, to: root.appendingPathComponent(name)) else { result.failed = true; continue }
            }
            // まとめた内容を書けたあとで、もう一方の版を片付ける
            conflicts[item.id]?.forEach { $0.isResolved = true; try? $0.remove() }
        }
        result.waiting = waiting.count
        return result
    }

    private func read(_ url: URL) -> Data? {
        var data: Data?, error: NSError?
        NSFileCoordinator().coordinate(readingItemAt: url, options: .withoutChanges, error: &error) { data = try? Data(contentsOf: $0) }
        return data
    }
    private func write(_ data: Data, to url: URL) -> Bool {
        var done = false, error: NSError?
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forReplacing, error: &error) { done = (try? data.write(to: $0, options: .atomic)) != nil }
        return done
    }
    private func delete(_ url: URL) {
        var error: NSError?
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forDeleting, error: &error) { try? FileManager.default.removeItem(at: $0) }
    }
}

/// 服装の写真。必要な大きさだけを読み込む
struct OutfitPhoto: View {
    let url: URL?
    var pixels: CGFloat = 600
    var fills = true
    /// 届いたら読み直す
    var revision = 0
    @State private var image: CGImage?
    private struct Key: Equatable { let url: URL?, revision: Int }

    var body: some View {
        ZStack {
            Rectangle().fill(.quaternary.opacity(fills ? 1 : 0))
            if let image { Image(decorative: image, scale: 1).resizable().aspectRatio(contentMode: fills ? .fill : .fit) }
            else { Image(systemName: "tshirt").font(.title2).foregroundStyle(.secondary) }
        }
        .task(id: Key(url: url, revision: revision)) {
            let url = url, pixels = pixels
            image = await Task.detached(priority: .userInitiated) { url.flatMap { Self.load($0, pixels) } }.value
        }
    }
    nonisolated static func load(_ url: URL, _ pixels: CGFloat) -> CGImage? {
        CGImageSourceCreateWithURL(url as CFURL, nil).flatMap { thumbnail($0, pixels) }
    }
    nonisolated static func load(_ data: Data, _ pixels: CGFloat) -> CGImage? { CGImageSourceCreateWithData(data as CFData, nil).flatMap { thumbnail($0, pixels) } }
    nonisolated private static func thumbnail(_ source: CGImageSource, _ pixels: CGFloat) -> CGImage? {
        CGImageSourceCreateThumbnailAtIndex(source, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true, kCGImageSourceThumbnailMaxPixelSize: pixels] as CFDictionary)
    }
}

/// 同期の状態
struct OutfitSyncLabel: View {
    @ObservedObject var store: OutfitStore
    var body: some View {
        switch store.sync {
        case .unavailable: EmptyView()
        case .waiting(let count): Label(LF("sync.waiting", count), systemImage: "icloud.and.arrow.down").foregroundStyle(.secondary)
        case .done: Label(L("sync.done"), systemImage: "checkmark.icloud").foregroundStyle(.secondary)
        case .failed: Label(L("sync.failed"), systemImage: "exclamationmark.icloud").foregroundStyle(.orange)
        }
    }
}
