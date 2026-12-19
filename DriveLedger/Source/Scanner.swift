import Foundation

/// 別のスレッドから中止を伝える
final class CancelFlag: @unchecked Sendable {
    private let lock = NSLock()
    private var value = false
    var isCancelled: Bool { lock.lock(); defer { lock.unlock() }; return value }
    func cancel() { lock.lock(); value = true; lock.unlock() }
}

/// ドライブの中を読んで（書き込みはしない）カタログを作る
struct DriveScanner {
    let root: URL
    /// パッケージ（.app・写真ライブラリなど）の中も記録する
    var includesPackageContents = false
    var isPackage: (String) -> Bool = DriveScanner.systemIsPackage

    /// カタログに入れない名前（macOS・Windows が作る管理用）
    static let skippedNames: Set<String> = ["Icon\r", "$RECYCLE.BIN", "System Volume Information", "RECYCLER", "Backups.backupdb", "TheVolumeSettingsFolder", "Desktop DB", "Desktop DF"]

    static func systemIsPackage(_ path: String) -> Bool {
        if path.hasSuffix(".app") { return true }
        return (try? URL(fileURLWithPath: path, isDirectory: true).resourceValues(forKeys: [.isPackageKey]).isPackage) ?? false
    }

    private struct Frame {
        let id: Int64
        let parent: Int64
        let level: Int
        let name: String
        let kind: ItemKind
        /// パッケージの中（項目は記録せず、大きさだけ足す）
        let hidden: Bool
        let mtime: Int64
        var size: Int64 = 0
    }

    /// base に件数などを足して返す。progress には読んだ項目の数（記録しないものも含む）を渡す。失敗・中止では何も残さず投げる
    func scan(_ base: CatalogInfo, into writer: CatalogWriter, cancel: CancelFlag, progress: (Int) -> Void) throws -> CatalogInfo {
        var info = base
        guard let device = Self.device(of: root) else { throw CatalogError.disconnected }
        guard let path = strdup(root.path) else { throw CatalogError.unreadable("memory") }
        defer { free(path) }
        var paths: [UnsafeMutablePointer<CChar>?] = [path, nil]
        guard let stream = fts_open(&paths, FTS_PHYSICAL | FTS_NOCHDIR | FTS_XDEV, nil) else { throw CatalogError.unreadable(String(cString: strerror(errno))) }
        defer { fts_close(stream) }

        var stack: [Frame] = []
        var nextID = CatalogWriter.rootID
        var seen = 0
        var reported = Date()

        func close(_ frame: Frame) throws {
            if !frame.hidden {
                try writer.add(id: frame.id, parent: frame.parent, kind: frame.kind, name: frame.name, size: frame.size, mtime: frame.mtime)
                if frame.kind == .package { info.files += 1 } else if frame.level > 0 { info.folders += 1 }
            }
            if !stack.isEmpty { stack[stack.count - 1].size += frame.size }
        }

        while true {
            errno = 0
            guard let entry = fts_read(stream) else {
                if errno != 0 { throw Self.device(of: root) == device ? CatalogError.unreadable(String(cString: strerror(errno))) : CatalogError.disconnected }
                break
            }
            seen += 1
            if seen % 256 == 0 {
                if cancel.isCancelled { throw CatalogError.cancelled }
                if Date().timeIntervalSince(reported) > 0.2 { reported = Date(); progress(seen) }
            }
            let level = Int(entry.pointee.fts_level)
            let kind = Int32(entry.pointee.fts_info)
            // 後から来る「フォルダーを読み終えた・読めなかった」は、開いたときの枠を閉じる
            if kind == FTS_DP || kind == FTS_DNR, stack.last?.level == level {
                if kind == FTS_DNR {
                    if level == 0 { throw CatalogError.unreadable(String(cString: strerror(entry.pointee.fts_errno))) }
                    info.unreadable += 1
                }
                try close(stack.removeLast())
                continue
            }
            if kind == FTS_DP { continue }
            let name = level == 0 ? base.name : String(cString: entry.pointee.fts_path + Int(entry.pointee.fts_pathlen) - Int(entry.pointee.fts_namelen))
            let stat = entry.pointee.fts_statp?.pointee
            let hasStat = kind != FTS_NS && kind != FTS_ERR && kind != FTS_DNR
            if level > 0, name.hasPrefix(".") || Self.skippedNames.contains(name) || (hasStat && (stat?.st_flags ?? 0) & UInt32(UF_HIDDEN) != 0) {
                if kind == FTS_D { fts_set(stream, entry, FTS_SKIP) }
                continue
            }
            let parent = stack.last
            // パッケージの中か（includesPackageContents のときは記録する）
            let hidden = parent.map { $0.hidden || ($0.kind == .package && !includesPackageContents) } ?? false
            let mtime = hasStat ? Int64(stat?.st_mtimespec.tv_sec ?? 0) : 0
            func newID() -> Int64 { defer { nextID += 1 }; return nextID }
            switch kind {
            case FTS_D:
                let isPackage = level > 0 && !hidden && name.contains(".") && self.isPackage(String(cString: entry.pointee.fts_path))
                stack.append(Frame(id: hidden ? 0 : newID(), parent: parent?.id ?? 0, level: level, name: name, kind: isPackage ? .package : .folder, hidden: hidden, mtime: mtime))
            case FTS_DNR, FTS_ERR, FTS_NS:
                if level == 0 { throw CatalogError.unreadable(String(cString: strerror(entry.pointee.fts_errno))) }
                info.unreadable += 1
            default:
                let size = kind == FTS_F ? Int64(stat?.st_size ?? 0) : 0
                if !hidden {
                    try writer.add(id: newID(), parent: parent?.id ?? CatalogWriter.rootID, kind: .file, name: name, size: size, mtime: mtime)
                    info.files += 1
                }
                if !stack.isEmpty { stack[stack.count - 1].size += size }
            }
        }
        if cancel.isCancelled { throw CatalogError.cancelled }
        // 途中で外れると、読めない項目が続いたまま終わることがある
        guard Self.device(of: root) == device else { throw CatalogError.disconnected }
        info.scannedAt = Date()
        return info
    }

    private static func device(of url: URL) -> dev_t? {
        var value = stat()
        return lstat(url.path, &value) == 0 ? value.st_dev : nil
    }
}
