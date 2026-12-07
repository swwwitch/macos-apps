import Foundation

/// skills フォルダーの今の状態
enum SkillsLocation: Equatable {
    /// 実フォルダー（移していない）
    case real(URL)
    /// シンボリックリンク（リンク先がある）
    case linked(target: URL)
    /// シンボリックリンクだがリンク先が無い
    case broken(target: String)
    /// 何も無い
    case missing

    /// 中身を読むフォルダー（無ければ nil）
    var folder: URL? {
        switch self {
        case .real(let url): return url
        case .linked(let target): return target
        case .broken, .missing: return nil
        }
    }
    var isLinked: Bool { if case .linked = self { return true } else { return false } }
    /// 無い・リンク切れ（リンクを作るとき）
    var needsLink: Bool {
        switch self {
        case .broken, .missing: return true
        default: return false
        }
    }
}

/// フォルダーの移動・マージ・リンク作成の失敗
enum SkillsFolderError: LocalizedError, Equatable {
    case noSource
    case brokenLink(String)
    case sourceExists
    case alreadyLinked(String)
    case noTarget(String)
    case sameFolder
    case insideSource
    case destinationExists(String)
    case failed(String)
    case linkFailed(String)

    var errorDescription: String? {
        switch self {
        case .noSource: return SL("error.noSource")
        case .brokenLink(let path): return SLF("error.brokenLink", path)
        case .sourceExists: return SL("error.sourceExists")
        case .alreadyLinked(let path): return SLF("error.alreadyLinked", path)
        case .noTarget(let path): return SLF("error.noTarget", path)
        case .sameFolder: return SL("error.sameFolder")
        case .insideSource: return SL("error.insideSource")
        case .destinationExists(let path): return SLF("error.destinationExists", path)
        case .failed(let detail): return SLF("error.failed", detail)
        case .linkFailed(let detail): return SLF("error.linkFailed", detail)
        }
    }
}

/// マージの結果
struct MergeResult: Equatable {
    var target: URL
    var backup: URL
    var added = 0
    var replaced = 0
    var kept = 0
    var same = 0
}

/// skills フォルダーを別の場所に置き、元の場所にシンボリックリンクを作る（すべて元に戻せる形で行い、何も消さない）
struct SkillsFolderMover {
    /// ~/Library/Preferences/Adobe Illustrator/skills（試験では別の場所）
    let linkURL: URL
    private let fm = FileManager.default

    init(linkURL: URL = SkillStore.folder) { self.linkURL = linkURL }

    // MARK: 状態

    var location: SkillsLocation {
        let path = linkURL.path
        if let attributes = try? fm.attributesOfItem(atPath: path), attributes[.type] as? FileAttributeType == .typeSymbolicLink {
            let destination = (try? fm.destinationOfSymbolicLink(atPath: path)) ?? ""
            var isDirectory: ObjCBool = false
            if fm.fileExists(atPath: path, isDirectory: &isDirectory), isDirectory.boolValue {
                return .linked(target: URL(fileURLWithPath: Self.canonicalPath(path), isDirectory: true))
            }
            let absolute = destination.hasPrefix("/") ? destination : linkURL.deletingLastPathComponent().appendingPathComponent(destination).path
            return .broken(target: absolute)
        }
        var isDirectory: ObjCBool = false
        if fm.fileExists(atPath: path, isDirectory: &isDirectory), isDirectory.boolValue { return .real(linkURL) }
        return .missing
    }

    /// 選んだフォルダーから使う skills フォルダーを決める（名前が skills ならそのもの、そうでなければその中の skills）
    static func skillsTarget(for chosen: URL) -> URL {
        chosen.lastPathComponent == "skills" ? chosen : chosen.appendingPathComponent("skills", isDirectory: true)
    }

    /// シンボリックリンクをすべてたどった絶対パス（無ければそのまま）
    static func canonicalPath(_ path: String) -> String {
        guard let resolved = realpath(path, nil) else { return (path as NSString).standardizingPath }
        defer { free(resolved) }
        return String(cString: resolved)
    }

    private static func isInside(_ path: String, _ folder: String) -> Bool {
        (path + "/").hasPrefix(folder + "/")
    }

    // MARK: 移動（移動先に skills が無いとき）

    /// skills（リンクならリンク先）を target へ移し、元の場所に target を指すリンクを作る（向き先を変える）
    @discardableResult
    func move(to target: URL) throws -> URL {
        let current = try currentFolder()
        let parent = target.deletingLastPathComponent()
        var isDirectory: ObjCBool = false
        guard fm.fileExists(atPath: parent.path, isDirectory: &isDirectory), isDirectory.boolValue else { throw SkillsFolderError.noTarget(parent.path) }
        let realCurrent = Self.canonicalPath(current.path)
        let destination = URL(fileURLWithPath: Self.canonicalPath(parent.path), isDirectory: true).appendingPathComponent(target.lastPathComponent, isDirectory: true)
        if Self.isInside(destination.path, realCurrent) { throw SkillsFolderError.insideSource }
        if fm.fileExists(atPath: destination.path) || (try? fm.destinationOfSymbolicLink(atPath: destination.path)) != nil {
            throw SkillsFolderError.destinationExists(destination.path)
        }
        do { try fm.moveItem(at: current, to: destination) } catch { throw SkillsFolderError.failed(error.localizedDescription) }
        do {
            try pointLink(to: destination)
        } catch {
            try? fm.moveItem(at: destination, to: current)
            throw error
        }
        return destination
    }

    // MARK: マージ（移動先に skills があるとき）

    /// skills（リンクならリンク先）の中身を target へマージし、元の場所に target を指すリンクを作る（向き先を変える）。
    /// target に無い項目は写す。同じ名前で中身が異なるときは、中のファイルの更新日が新しい方を残す。
    /// 今の skills は丸ごと隣の skills-merge-backup-<日時>/source へ、置き換えた target の項目は同じフォルダーの overwritten へ移す
    func merge(into target: URL, now: Date = Date()) throws -> MergeResult {
        let current = try currentFolder()
        var isDirectory: ObjCBool = false
        guard fm.fileExists(atPath: target.path, isDirectory: &isDirectory), isDirectory.boolValue else { throw SkillsFolderError.noTarget(target.path) }
        let realTarget = URL(fileURLWithPath: Self.canonicalPath(target.path), isDirectory: true)
        let realCurrent = Self.canonicalPath(current.path)
        if realTarget.path == realCurrent { throw SkillsFolderError.sameFolder }
        if Self.isInside(realTarget.path, realCurrent) || Self.isInside(realCurrent, realTarget.path) { throw SkillsFolderError.insideSource }

        let stamp = Self.stampFormatter.string(from: now)
        let backup = current.deletingLastPathComponent().appendingPathComponent("skills-merge-backup-\(stamp)", isDirectory: true)
        let source = backup.appendingPathComponent("source", isDirectory: true)
        do {
            try fm.createDirectory(at: backup, withIntermediateDirectories: false)
            try fm.moveItem(at: current, to: source)
        } catch {
            try? fm.removeItem(at: backup)
            throw SkillsFolderError.failed(error.localizedDescription)
        }

        var result = MergeResult(target: realTarget, backup: backup)
        do {
            for item in try fm.contentsOfDirectory(at: source, includingPropertiesForKeys: nil) where item.lastPathComponent != ".DS_Store" {
                let destination = realTarget.appendingPathComponent(item.lastPathComponent)
                if !fm.fileExists(atPath: destination.path) {
                    try fm.copyItem(at: item, to: destination)
                    result.added += 1
                } else if Self.sameContents(item, destination) {
                    result.same += 1
                } else if Self.latestModification(item) > Self.latestModification(destination) {
                    let overwritten = backup.appendingPathComponent("overwritten", isDirectory: true)
                    try fm.createDirectory(at: overwritten, withIntermediateDirectories: true)
                    try fm.moveItem(at: destination, to: overwritten.appendingPathComponent(item.lastPathComponent))
                    try fm.copyItem(at: item, to: destination)
                    result.replaced += 1
                } else {
                    result.kept += 1
                }
            }
        } catch {
            // 途中で止まっても、今の skills は source に丸ごと残っている。リンクは作らず元の場所へ戻す
            try? fm.moveItem(at: source, to: current)
            throw SkillsFolderError.failed(error.localizedDescription + "\n" + backup.path)
        }
        do {
            try pointLink(to: realTarget)
        } catch {
            try? fm.moveItem(at: source, to: current)
            throw error
        }
        return result
    }

    // MARK: リンクだけ（skills が無い・リンク切れのとき）

    /// 何も移さず、target を指すリンクを作る。target が無ければ作る（親フォルダーは要る）
    @discardableResult
    func link(to target: URL) throws -> URL {
        switch location {
        case .real: throw SkillsFolderError.sourceExists
        case .linked(let current): throw SkillsFolderError.alreadyLinked(current.path)
        case .broken, .missing: break
        }
        var isDirectory: ObjCBool = false
        if !fm.fileExists(atPath: target.path, isDirectory: &isDirectory) {
            guard fm.fileExists(atPath: target.deletingLastPathComponent().path) else { throw SkillsFolderError.noTarget(target.path) }
            do { try fm.createDirectory(at: target, withIntermediateDirectories: false) } catch { throw SkillsFolderError.noTarget(target.path) }
        } else if !isDirectory.boolValue {
            throw SkillsFolderError.noTarget(target.path)
        }
        let realTarget = URL(fileURLWithPath: Self.canonicalPath(target.path), isDirectory: true)
        try? fm.createDirectory(at: linkURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try pointLink(to: realTarget)
        return realTarget
    }

    // MARK: 下請け

    /// 今の skills（リンクならリンク先）
    private func currentFolder() throws -> URL {
        switch location {
        case .real(let url): return url
        case .linked(let target): return target
        case .broken(let target): throw SkillsFolderError.brokenLink(target)
        case .missing: throw SkillsFolderError.noSource
        }
    }

    /// 元の場所のリンクを target に向ける（あるリンクは外してから作る。実フォルダーには触れない）
    private func pointLink(to target: URL) throws {
        let path = linkURL.path
        if let attributes = try? fm.attributesOfItem(atPath: path), attributes[.type] as? FileAttributeType == .typeSymbolicLink {
            do { try fm.removeItem(atPath: path) } catch { throw SkillsFolderError.linkFailed(error.localizedDescription) }
        }
        do {
            try fm.createSymbolicLink(atPath: path, withDestinationPath: target.path)
        } catch {
            throw SkillsFolderError.linkFailed(error.localizedDescription)
        }
    }

    private static let stampFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter
    }()

    /// .DS_Store を除くファイルの相対パス（フォルダーなら中を全部、ファイルならそれ自身）
    private static func files(in url: URL) -> [String: URL] {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) else { return [:] }
        if !isDirectory.boolValue { return ["": url] }
        var result: [String: URL] = [:]
        let base = url.standardizedFileURL.path
        if let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.isRegularFileKey]) {
            for case let file as URL in enumerator where file.lastPathComponent != ".DS_Store" {
                guard (try? file.resourceValues(forKeys: [.isRegularFileKey]))?.isRegularFile == true else { continue }
                result[String(file.standardizedFileURL.path.dropFirst(base.count))] = file
            }
        }
        return result
    }

    /// 中身（.DS_Store を除くファイルの並びと内容）が同じか
    static func sameContents(_ a: URL, _ b: URL) -> Bool {
        let filesA = files(in: a), filesB = files(in: b)
        guard Set(filesA.keys) == Set(filesB.keys) else { return false }
        return filesA.allSatisfy { key, url in FileManager.default.contentsEqual(atPath: url.path, andPath: filesB[key]!.path) }
    }

    /// 中のファイルの最も新しい更新日（ファイルが無ければ遠い過去）
    static func latestModification(_ url: URL) -> Date {
        files(in: url).values.compactMap { try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate }.max() ?? .distantPast
    }
}
