import Foundation
import SQLite3

// カタログ＝ドライブ1台につき1つの SQLite ファイル（<ドライブID>.drivecatalog）。
// 更新は別のファイルに作り終えてから入れ替えるので、途中で失敗しても前のカタログが残る。

func L(_ key: String) -> String { NSLocalizedString(key, comment: "") }
func LF(_ key: String, _ args: CVarArg...) -> String { String(format: L(key), arguments: args) }

enum ItemKind: Int { case file = 0, folder = 1, package = 2 }

/// ドライブ1台分のカタログの概要（meta 表の内容）
struct CatalogInfo: Equatable {
    var driveID: String
    var name: String
    var format = ""
    var capacity: Int64 = 0
    var free: Int64 = 0
    var scannedAt = Date(timeIntervalSince1970: 0)
    var files = 0
    var folders = 0
    /// 読めなかったフォルダー・ファイルの数
    var unreadable = 0
    /// 保管場所などのメモ（更新しても引き継ぐ）
    var memo = ""
}

struct CatalogItem {
    var id: Int64
    var parent: Int64
    var kind: ItemKind
    /// ディスク上の名前（POSIX。Finder の「/」は「:」）
    var name: String
    var size: Int64
    var modified: Date
    var displayName: String { SearchText.display(name) }
}

enum SearchText {
    /// Finder で見える名前にする
    static func display(_ name: String) -> String {
        name.contains(":") ? name.replacingOccurrences(of: ":", with: "/") : name
    }
    /// 比べるための文字列。大文字・小文字、全角・半角、濁点の分解（NFD）の差をなくす
    static func fold(_ text: String) -> String {
        if text.utf8.allSatisfy({ $0 < 0x80 }) { return text.lowercased() }
        return text.folding(options: [.caseInsensitive, .widthInsensitive], locale: nil).precomposedStringWithCanonicalMapping
    }
    /// 空白（全角も）で区切った検索語
    static func words(_ query: String) -> [String] {
        query.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.map(fold)
    }
}

enum KindFilter: String, CaseIterable {
    case all, folder, image, video, audio, document, adobe, font, archive
    var extensions: [String] {
        switch self {
        case .all, .folder: return []
        case .image: return ["jpg", "jpeg", "png", "gif", "tif", "tiff", "heic", "heif", "webp", "avif", "bmp", "svg", "dng", "cr2", "cr3", "nef", "arw", "orf", "raf", "rw2", "pef", "pict", "pct", "icns", "tga", "exr", "hdr"]
        case .video: return ["mov", "mp4", "m4v", "avi", "mkv", "mpg", "mpeg", "m2ts", "mts", "wmv", "flv", "webm", "dv", "mxf", "vob", "3gp", "ts", "fcpbundle", "fcpproject", "screenflow", "imovielibrary"]
        case .audio: return ["mp3", "m4a", "wav", "aif", "aiff", "aac", "flac", "ogg", "wma", "caf", "m4b", "m4p", "mid", "midi", "band", "logicx"]
        case .document: return ["pdf", "txt", "rtf", "rtfd", "md", "csv", "doc", "docx", "xls", "xlsx", "xlsm", "ppt", "pptx", "key", "pages", "numbers", "epub", "html", "htm", "webarchive", "jtd", "odt", "ods", "odp"]
        case .adobe: return ["ai", "ait", "eps", "psd", "psb", "indd", "indt", "indb", "idml", "inx", "incx", "xd", "fla", "aep", "prproj", "lrcat", "lrcatx", "fh8", "fh9", "fh10", "fh11"]
        case .font: return ["otf", "ttf", "ttc", "otc", "dfont", "suit", "woff", "woff2", "pfb", "pfm"]
        case .archive: return ["zip", "sit", "sitx", "dmg", "iso", "rar", "7z", "tar", "gz", "tgz", "bz2", "xz", "lzh", "hqx", "pkg", "toast", "cdr", "sparsebundle", "sparseimage", "img"]
        }
    }
}

enum SortKey: String { case name, size, modified }

enum CatalogError: LocalizedError, Equatable {
    case cancelled
    /// ドライブの一番上を読めない（許可がない・壊れている）
    case unreadable(String)
    /// 読んでいる途中で外された
    case disconnected
    case database(String)
    var errorDescription: String? {
        switch self {
        case .cancelled: return L("error.cancelled")
        case .unreadable(let reason): return LF("error.unreadable", reason)
        case .disconnected: return L("error.disconnected")
        case .database(let reason): return LF("error.database", reason)
        }
    }
}

// MARK: - SQLite

private let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

final class Database {
    private var handle: OpaquePointer?

    init(path: String, writable: Bool) throws {
        let flags = (writable ? SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE : SQLITE_OPEN_READONLY) | SQLITE_OPEN_FULLMUTEX
        guard sqlite3_open_v2(path, &handle, flags, nil) == SQLITE_OK else {
            let reason = message
            sqlite3_close_v2(handle); handle = nil
            throw CatalogError.database(reason)
        }
        sqlite3_busy_timeout(handle, 3000)
    }
    deinit { close() }
    func close() { sqlite3_close_v2(handle); handle = nil }
    var message: String { handle.map { String(cString: sqlite3_errmsg($0)) } ?? "?" }

    func execute(_ sql: String) throws {
        guard sqlite3_exec(handle, sql, nil, nil, nil) == SQLITE_OK else { throw CatalogError.database(message) }
    }
    func prepare(_ sql: String) throws -> Statement {
        var pointer: OpaquePointer?
        guard sqlite3_prepare_v2(handle, sql, -1, &pointer, nil) == SQLITE_OK, let pointer else { throw CatalogError.database(message) }
        return Statement(pointer, database: self)
    }
}

final class Statement {
    private let pointer: OpaquePointer
    private let database: Database
    fileprivate init(_ pointer: OpaquePointer, database: Database) { self.pointer = pointer; self.database = database }
    deinit { sqlite3_finalize(pointer) }

    @discardableResult func bind(_ index: Int32, _ value: String) -> Statement { sqlite3_bind_text(pointer, index, value, -1, transient); return self }
    @discardableResult func bind(_ index: Int32, _ value: Int64) -> Statement { sqlite3_bind_int64(pointer, index, value); return self }
    /// 次の行へ。行が無くなったら false
    func step() throws -> Bool {
        switch sqlite3_step(pointer) {
        case SQLITE_ROW: return true
        case SQLITE_DONE: return false
        default: throw CatalogError.database(database.message)
        }
    }
    func run() throws { _ = try step(); sqlite3_reset(pointer) }
    func reset() { sqlite3_reset(pointer) }
    func int(_ column: Int32) -> Int64 { sqlite3_column_int64(pointer, column) }
    func text(_ column: Int32) -> String { sqlite3_column_text(pointer, column).map { String(cString: $0) } ?? "" }
}

// MARK: - 書き込み

/// 新しいカタログを一時ファイルに作り、finish で正式な場所へ入れ替える
final class CatalogWriter {
    static let rootID: Int64 = 1
    private let temporary: URL
    private let database: Database
    private let insert: Statement
    private var finished = false

    init(folder: URL, driveID: String) throws {
        temporary = folder.appendingPathComponent(".\(driveID)-\(UUID().uuidString).scanning")
        database = try Database(path: temporary.path, writable: true)
        try database.execute("""
            PRAGMA journal_mode=MEMORY; PRAGMA synchronous=OFF; PRAGMA locking_mode=EXCLUSIVE;
            CREATE TABLE meta(key TEXT PRIMARY KEY, value TEXT) WITHOUT ROWID;
            CREATE TABLE items(id INTEGER PRIMARY KEY, parent INTEGER, kind INTEGER, name TEXT, key TEXT, ext TEXT, size INTEGER, mtime INTEGER);
            BEGIN;
            """)
        insert = try database.prepare("INSERT INTO items VALUES(?,?,?,?,?,?,?,?)")
    }
    deinit {
        if !finished { database.close(); try? FileManager.default.removeItem(at: temporary) }
    }

    func add(id: Int64, parent: Int64, kind: ItemKind, name: String, size: Int64, mtime: Int64) throws {
        let display = SearchText.display(name)
        insert.bind(1, id).bind(2, parent).bind(3, Int64(kind.rawValue)).bind(4, name).bind(5, SearchText.fold(display))
            .bind(6, kind == .folder ? "" : (name as NSString).pathExtension.lowercased()).bind(7, size).bind(8, mtime)
        try insert.run()
    }

    func finish(_ info: CatalogInfo, to destination: URL) throws {
        try database.execute("CREATE INDEX items_parent ON items(parent);")
        try Catalog.write(info, into: database)
        try database.execute("COMMIT; PRAGMA user_version=\(Catalog.schemaVersion);")
        insert.reset()
        database.close()
        let descriptor = open(temporary.path, O_RDONLY)
        if descriptor >= 0 { fsync(descriptor); Darwin.close(descriptor) }
        guard rename(temporary.path, destination.path) == 0 else { throw CatalogError.database(String(cString: strerror(errno))) }
        finished = true
    }
}

// MARK: - 読み出し

final class Catalog: @unchecked Sendable {
    static let schemaVersion = 1
    static let fileExtension = "drivecatalog"
    let url: URL
    let info: CatalogInfo
    private let database: Database
    private let lock = NSLock()
    /// フォルダーの id → ドライブの一番上からのパス（一番上は ""）
    private var paths: [Int64: String] = [CatalogWriter.rootID: ""]

    init(url: URL) throws {
        self.url = url
        database = try Database(path: url.path, writable: false)
        let version = try database.prepare("PRAGMA user_version")
        guard try version.step(), version.int(0) == Self.schemaVersion else { throw CatalogError.database("version") }
        try? database.execute("PRAGMA mmap_size=1073741824;")
        var values: [String: String] = [:]
        let statement = try database.prepare("SELECT key,value FROM meta")
        while try statement.step() { values[statement.text(0)] = statement.text(1) }
        guard let id = values["driveID"], let name = values["name"] else { throw CatalogError.database("meta") }
        info = CatalogInfo(driveID: id, name: name, format: values["format"] ?? "", capacity: Int64(values["capacity"] ?? "") ?? 0, free: Int64(values["free"] ?? "") ?? 0,
                           scannedAt: Date(timeIntervalSince1970: Double(values["scannedAt"] ?? "") ?? 0), files: Int(values["files"] ?? "") ?? 0,
                           folders: Int(values["folders"] ?? "") ?? 0, unreadable: Int(values["unreadable"] ?? "") ?? 0, memo: values["memo"] ?? "")
    }

    fileprivate static func write(_ info: CatalogInfo, into database: Database) throws {
        let statement = try database.prepare("INSERT OR REPLACE INTO meta VALUES(?,?)")
        for (key, value) in ["driveID": info.driveID, "name": info.name, "format": info.format, "capacity": String(info.capacity), "free": String(info.free),
                             "scannedAt": String(info.scannedAt.timeIntervalSince1970), "files": String(info.files), "folders": String(info.folders),
                             "unreadable": String(info.unreadable), "memo": info.memo] {
            try statement.bind(1, key).bind(2, value).run()
        }
    }

    /// メモだけを書き換える
    static func saveMemo(_ memo: String, at url: URL) throws {
        let database = try Database(path: url.path, writable: true)
        try database.prepare("INSERT OR REPLACE INTO meta VALUES('memo',?)").bind(1, memo).run()
    }

    struct Result { var items: [CatalogItem] = []; var total = 0 }

    private static func order(_ sort: SortKey, _ ascending: Bool) -> String {
        let direction = ascending ? "ASC" : "DESC"
        switch sort {
        case .name: return "key \(direction), id"
        case .size: return "size \(direction), key"
        case .modified: return "mtime \(direction), key"
        }
    }

    /// すべての検索語を名前に含む項目。limit を超えたら total に全体の件数を入れる
    func search(words: [String], kind: KindFilter, sort: SortKey, ascending: Bool, limit: Int) throws -> Result {
        var conditions = ["id<>\(CatalogWriter.rootID)"]
        if kind == .folder { conditions.append("kind=\(ItemKind.folder.rawValue)") }
        else if kind != .all { conditions.append("ext IN (\(kind.extensions.map { "'\($0)'" }.joined(separator: ",")))") }
        conditions += words.indices.map { "instr(key,?\($0 + 1))>0" }
        let filter = " FROM items WHERE " + conditions.joined(separator: " AND ")
        func statement(_ sql: String) throws -> Statement {
            let statement = try database.prepare(sql)
            for (index, word) in words.enumerated() { statement.bind(Int32(index + 1), word) }
            return statement
        }
        lock.lock(); defer { lock.unlock() }
        var result = Result()
        result.items = try read(statement("SELECT id,parent,kind,name,size,mtime" + filter + " ORDER BY \(Self.order(sort, ascending)) LIMIT \(limit)"))
        result.total = result.items.count
        if result.items.count == limit {
            let count = try statement("SELECT count(*)" + filter)
            if try count.step() { result.total = Int(count.int(0)) }
        }
        return result
    }

    /// フォルダーの中身
    func children(of folder: Int64) throws -> [CatalogItem] {
        lock.lock(); defer { lock.unlock() }
        return try read(database.prepare("SELECT id,parent,kind,name,size,mtime FROM items WHERE parent=?").bind(1, folder))
    }

    /// 一番上からこのフォルダーまで（一番上は含めない）
    func ancestors(of folder: Int64) throws -> [CatalogItem] {
        lock.lock(); defer { lock.unlock() }
        var chain: [CatalogItem] = []
        var current = folder
        while current != CatalogWriter.rootID, let item = try item(current) { chain.insert(item, at: 0); current = item.parent }
        return chain
    }

    /// フォルダーのパス（ドライブの一番上からの相対）
    func path(of folder: Int64) throws -> String {
        lock.lock(); defer { lock.unlock() }
        return try resolve(folder)
    }

    private func resolve(_ folder: Int64) throws -> String {
        if let known = paths[folder] { return known }
        guard let item = try item(folder) else { return "" }
        let parent = try resolve(item.parent)
        let path = parent.isEmpty ? item.name : parent + "/" + item.name
        paths[folder] = path
        return path
    }

    private func item(_ id: Int64) throws -> CatalogItem? {
        try read(database.prepare("SELECT id,parent,kind,name,size,mtime FROM items WHERE id=?").bind(1, id)).first
    }

    private func read(_ statement: Statement) throws -> [CatalogItem] {
        var items: [CatalogItem] = []
        while try statement.step() {
            items.append(CatalogItem(id: statement.int(0), parent: statement.int(1), kind: ItemKind(rawValue: Int(statement.int(2))) ?? .file,
                                     name: statement.text(3), size: statement.int(4), modified: Date(timeIntervalSince1970: Double(statement.int(5)))))
        }
        return items
    }
}
