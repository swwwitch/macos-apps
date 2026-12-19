import Foundation

/// カタログのファイルを置くフォルダー
struct CatalogStore {
    let folder: URL

    /// ~/Library/Application Support/DriveLedger/Catalogs
    /// （試すときは起動の引数 -CatalogFolder <パス> で別の場所にできる。設定には残さない）
    static let standard: CatalogStore = {
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "-CatalogFolder"), index + 1 < arguments.count {
            return CatalogStore(folder: URL(fileURLWithPath: arguments[index + 1], isDirectory: true))
        }
        return CatalogStore(folder: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("DriveLedger/Catalogs", isDirectory: true))
    }()

    func url(for driveID: String) -> URL { folder.appendingPathComponent(driveID).appendingPathExtension(Catalog.fileExtension) }

    func prepare() throws { try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true) }

    /// 前回の強制終了などで残った作りかけを片づける（起動時に1回。二重起動は main.swift で止めている）
    func removeLeftovers() {
        for url in contents() where url.pathExtension == "scanning" { try? FileManager.default.removeItem(at: url) }
    }

    /// 読めるカタログと、壊れていて読めないファイル
    func load() -> (catalogs: [Catalog], broken: [URL]) {
        var catalogs: [Catalog] = [], broken: [URL] = []
        for url in contents() where url.pathExtension == Catalog.fileExtension {
            if let catalog = try? Catalog(url: url) { catalogs.append(catalog) } else { broken.append(url) }
        }
        return (catalogs, broken)
    }

    private func contents() -> [URL] {
        (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
    }

    /// ドライブを読んでカタログを作る・更新する（バックグラウンドで呼ぶ）
    func build(_ base: CatalogInfo, scanner: DriveScanner, cancel: CancelFlag, progress: (Int) -> Void) throws {
        try prepare()
        let writer = try CatalogWriter(folder: folder, driveID: base.driveID)
        var info = try scanner.scan(base, into: writer, cancel: cancel, progress: progress)
        let destination = url(for: base.driveID)
        // 読んでいる間に書き換えられたメモも引き継ぐ
        if let old = try? Catalog(url: destination) { info.memo = old.info.memo }
        try writer.finish(info, to: destination)
    }

    /// カタログをゴミ箱へ（ドライブの中身には触れない）
    func trash(_ driveID: String) throws { try FileManager.default.trashItem(at: url(for: driveID), resultingItemURL: nil) }
}

/// 複数のカタログをまとめて検索する
enum CatalogSearch {
    struct Hit { let catalog: Catalog; let item: CatalogItem; let folderPath: String }
    struct Result { var hits: [Hit] = []; var total = 0 }

    static func run(_ catalogs: [Catalog], words: [String], kind: KindFilter, sort: SortKey, ascending: Bool, limit: Int) throws -> Result {
        guard !catalogs.isEmpty else { return Result() }
        let lock = NSLock()
        var found: [(Catalog, CatalogItem)] = []
        var total = 0
        var failure: Error?
        DispatchQueue.concurrentPerform(iterations: catalogs.count) { index in
            do {
                let result = try catalogs[index].search(words: words, kind: kind, sort: sort, ascending: ascending, limit: limit)
                lock.lock(); found += result.items.map { (catalogs[index], $0) }; total += result.total; lock.unlock()
            } catch { lock.lock(); failure = error; lock.unlock() }
        }
        if let failure { throw failure }
        found.sort { precedes($0.1, $1.1, sort, ascending) }
        let hits = try found.prefix(limit).map { Hit(catalog: $0.0, item: $0.1, folderPath: try $0.0.path(of: $0.1.parent)) }
        return Result(hits: hits, total: total)
    }

    static func precedes(_ a: CatalogItem, _ b: CatalogItem, _ sort: SortKey, _ ascending: Bool) -> Bool {
        switch sort {
        case .size where a.size != b.size: return (a.size < b.size) == ascending
        case .modified where a.modified != b.modified: return (a.modified < b.modified) == ascending
        case .name:
            let order = a.displayName.localizedStandardCompare(b.displayName)
            return order == .orderedSame ? a.id < b.id : (order == .orderedAscending) == ascending
        default: return a.displayName.localizedStandardCompare(b.displayName) == .orderedAscending
        }
    }
}
