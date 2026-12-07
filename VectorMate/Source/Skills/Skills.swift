import Foundation

func SL(_ key: String) -> String { NSLocalizedString(key, tableName: "Skills", comment: "") }
func SLF(_ key: String, _ args: CVarArg...) -> String { String(format: SL(key), arguments: args) }

/// Illustrator の AI アシスタントのスキル1つ（skills フォルダーの中のフォルダー1つ）
struct Skill: Identifiable, Hashable {
    /// フォルダー名（一覧に出す名前）
    let folderName: String
    let folderURL: URL
    /// SKILL.md の先頭（--- で囲んだ部分）の値。無ければ空
    var name = ""
    var description = ""
    var version = ""
    var hasSkillFile = false
    var id: String { folderName }
    var skillFileURL: URL { folderURL.appendingPathComponent(SkillStore.skillFileName) }
}

enum SkillStore {
    static let skillFileName = "SKILL.md"

    /// ~/Library/Preferences/Adobe Illustrator/skills
    /// （試すときは起動の引数 -SkillsFolderPath <パス> で別の場所にできる。設定には残さない）
    static let folder: URL = {
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "-SkillsFolderPath"), index + 1 < arguments.count {
            return URL(fileURLWithPath: arguments[index + 1], isDirectory: true)
        }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Preferences/Adobe Illustrator/skills", isDirectory: true)
    }()


    /// フォルダーの中のフォルダーを名前順に（隠しファイル・ファイルは除く）
    static func load(from folder: URL = folder) -> [Skill] {
        let manager = FileManager.default
        guard let urls = try? manager.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) else { return [] }
        let skills: [Skill] = urls.compactMap { url in
            // スキルのフォルダーがシンボリックリンクでも、リンク先がフォルダーなら並べる
            guard (try? url.resolvingSymlinksInPath().resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true else { return nil }
            var skill = Skill(folderName: url.lastPathComponent, folderURL: url)
            if let text = try? String(contentsOf: skill.skillFileURL, encoding: .utf8) {
                skill.hasSkillFile = true
                let meta = frontMatter(text)
                skill.name = meta["name"] ?? ""
                skill.description = meta["description"] ?? ""
                skill.version = meta["version"] ?? ""
            }
            return skill
        }
        return skills.sorted { $0.folderName.localizedStandardCompare($1.folderName) == .orderedAscending }
    }

    /// 先頭の --- と --- の間の「key: value」を読む（値の前後の引用符は外す）
    static func frontMatter(_ text: String) -> [String: String] {
        let lines = text.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        guard lines.first?.trimmingCharacters(in: .whitespaces) == "---" else { return [:] }
        var result: [String: String] = [:]
        for line in lines.dropFirst() {
            if line.trimmingCharacters(in: .whitespaces) == "---" { break }
            guard let colon = line.firstIndex(of: ":"), !line.hasPrefix(" ") else { continue }
            let key = line[..<colon].trimmingCharacters(in: .whitespaces)
            var value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            if value.count >= 2, let first = value.first, first == "\"" || first == "'", value.last == first {
                value = String(value.dropFirst().dropLast())
                if first == "\"" { value = value.replacingOccurrences(of: "\\\"", with: "\"") }
            }
            result[key] = value
        }
        return result
    }
}
