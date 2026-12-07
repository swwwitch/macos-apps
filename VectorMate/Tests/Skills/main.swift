import Foundation

// ./test.sh で実行する単体テスト（SKILL.md の先頭の読み取りとフォルダーの一覧）
var failures = 0
func check(_ condition: Bool, _ message: String, line: Int = #line) {
    if !condition { failures += 1; print("FAIL (line \(line)): \(message)") }
}

let meta = SkillStore.frontMatter("""
---
name: テキスト複製-ランダムフォント
version: "1.0.0"
description: "選択したテキストを複製し、\\"見本\\"を作る。"
created: 2026-12-07T07:24:31.951837
---

# 見出し
version: 9.9.9
""")
check(meta["name"] == "テキスト複製-ランダムフォント", "name \(meta)")
check(meta["version"] == "1.0.0", "version \(meta["version"] ?? "")")
check(meta["description"] == "選択したテキストを複製し、\"見本\"を作る。", "description \(meta["description"] ?? "")")
check(meta["created"] == "2026-12-07T07:24:31.951837", "colon in value")
check(SkillStore.frontMatter("# no front matter\nname: x").isEmpty, "no front matter")
check(SkillStore.frontMatter("---\r\nversion: '2.0'\r\n---\r\n")["version"] == "2.0", "CRLF and single quotes")

// 一覧：フォルダーだけを名前順に、SKILL.md の有無も
let root = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("skillshelf-test-\(getpid())")
let fm = FileManager.default
try? fm.removeItem(at: root)
for name in ["スキル10", "スキル2", "SKILLなし"] { try! fm.createDirectory(at: root.appendingPathComponent(name), withIntermediateDirectories: true) }
try! "---\nversion: 1.2\ndescription: 二\n---\n".write(to: root.appendingPathComponent("スキル2/SKILL.md"), atomically: true, encoding: .utf8)
try! "---\nversion: 3\n---\n".write(to: root.appendingPathComponent("スキル10/SKILL.md"), atomically: true, encoding: .utf8)
try! "x".write(to: root.appendingPathComponent("file.txt"), atomically: true, encoding: .utf8)
try! "x".write(to: root.appendingPathComponent(".DS_Store"), atomically: true, encoding: .utf8)
let skills = SkillStore.load(from: root)
check(skills.map(\.folderName) == ["SKILLなし", "スキル2", "スキル10"], "order \(skills.map(\.folderName))")
check(skills[1].version == "1.2" && skills[1].description == "二" && skills[1].hasSkillFile, "skill 2")
check(!skills[0].hasSkillFile && skills[0].version.isEmpty, "no SKILL.md")
check(SkillStore.load(from: root.appendingPathComponent("missing")).isEmpty, "missing folder")
try? fm.removeItem(at: root)

// 保存場所：リンクの作成・移動・向き先の変更・マージ（一時フォルダーの中だけで試す）
let opsRoot = URL(fileURLWithPath: SkillsFolderMover.canonicalPath(NSTemporaryDirectory())).appendingPathComponent("skillshelf-ops-\(getpid())")
try? fm.removeItem(at: opsRoot)
let prefs = opsRoot.appendingPathComponent("prefs/Adobe Illustrator")
let link = prefs.appendingPathComponent("skills")
let mover = SkillsFolderMover(linkURL: link)
func dir(_ path: String) -> URL { opsRoot.appendingPathComponent(path, isDirectory: true) }
func makeSkill(_ folder: URL, _ name: String, _ body: String, age: TimeInterval) {
    let skill = folder.appendingPathComponent(name)
    try! fm.createDirectory(at: skill, withIntermediateDirectories: true)
    let file = skill.appendingPathComponent("SKILL.md")
    try! body.write(to: file, atomically: true, encoding: .utf8)
    try! fm.setAttributes([.modificationDate: Date(timeIntervalSinceNow: -age)], ofItemAtPath: file.path)
}
func expectError(_ expected: SkillsFolderError, _ body: () throws -> Void, line: Int = #line) {
    do { try body(); check(false, "no error, expected \(expected)", line: line) }
    catch { check(error as? SkillsFolderError == expected, "\(error) != \(expected)", line: line) }
}
func names(_ folder: URL) -> [String] { SkillStore.load(from: folder).map(\.folderName) }

// 無いとき：リンクだけを作る（リンク先が無ければ作る）
try! fm.createDirectory(at: dir("dropbox"), withIntermediateDirectories: true)
check(mover.location == .missing, "missing \(mover.location)")
expectError(.noSource) { try mover.move(to: dir("elsewhere/skills")) }
check(SkillsFolderMover.skillsTarget(for: dir("dropbox")).lastPathComponent == "skills", "chosen + skills")
check(SkillsFolderMover.skillsTarget(for: dir("x/skills")) == dir("x/skills"), "chosen skills folder itself")
expectError(.noTarget(dir("nowhere/skills").path)) { try mover.link(to: dir("nowhere/skills")) }
let linked = try! mover.link(to: dir("dropbox/skills"))
check(linked.path == dir("dropbox/skills").path && mover.location == .linked(target: linked), "link \(mover.location)")
expectError(.alreadyLinked(linked.path)) { try mover.link(to: dir("dropbox/skills")) }
try! fm.removeItem(at: link)

// 実フォルダー：移すとリンクになる。リンクにはできない
makeSkill(link, "A", "a", age: 100)
check(mover.location == .real(link), "real")
expectError(.sourceExists) { try mover.link(to: dir("dropbox/skills")) }
expectError(.insideSource) { try mover.move(to: link.appendingPathComponent("A/skills")) }
expectError(.destinationExists(dir("dropbox/skills").path)) { try mover.move(to: dir("dropbox/skills")) }
try! fm.createDirectory(at: dir("d1"), withIntermediateDirectories: true)
let moved = try! mover.move(to: dir("d1/skills"))
check(mover.location == .linked(target: moved) && names(moved) == ["A"], "moved \(mover.location)")
check((try? fm.destinationOfSymbolicLink(atPath: link.path)) == dir("d1/skills").path, "link points to d1")

// リンク：向き先を変える（リンク先を移す）
try! fm.createDirectory(at: dir("d2"), withIntermediateDirectories: true)
try! mover.move(to: dir("d2/skills"))
check(mover.location == .linked(target: dir("d2/skills")) && !fm.fileExists(atPath: dir("d1/skills").path) && names(dir("d2/skills")) == ["A"], "changed")
// リンクを作り直せないとき（元の場所に書けない）は、移したフォルダーを元に戻す
try! fm.createDirectory(at: dir("d5"), withIntermediateDirectories: true)
try! fm.setAttributes([.posixPermissions: 0o555], ofItemAtPath: prefs.path)
do { try mover.move(to: dir("d5/skills")); check(false, "read-only link folder") }
catch { if case .linkFailed? = error as? SkillsFolderError {} else { check(false, "\(error)") } }
try! fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: prefs.path)
check(mover.location == .linked(target: dir("d2/skills")) && names(dir("d2/skills")) == ["A"] && !fm.fileExists(atPath: dir("d5/skills").path), "rolled back")
expectError(.sameFolder) { _ = try mover.merge(into: dir("d2/skills")) }
expectError(.insideSource) { _ = try mover.merge(into: dir("d2")) }

// マージ：無いものは写す、新しい方を残す、同じものは数えるだけ。.DS_Store は比べない
let current = dir("d2/skills")
try! fm.removeItem(at: current.appendingPathComponent("A"))
makeSkill(current, "Newer", "mine", age: 10)
makeSkill(current, "Older", "mine", age: 1000)
makeSkill(current, "Only", "only", age: 10)
makeSkill(current, "Same", "same", age: 10)
try! "x".write(to: current.appendingPathComponent("Same/.DS_Store"), atomically: true, encoding: .utf8)
let target = dir("d3/skills")
makeSkill(target, "Newer", "theirs", age: 500)
makeSkill(target, "Older", "theirs", age: 500)
makeSkill(target, "Same", "same", age: 500)
makeSkill(target, "Theirs", "t", age: 500)
check(SkillsFolderMover.sameContents(current.appendingPathComponent("Same"), target.appendingPathComponent("Same")), "same ignores .DS_Store")
let now = Date(timeIntervalSince1970: 1_800_000_000)
let result = try! mover.merge(into: target, now: now)
check((result.added, result.replaced, result.kept, result.same) == (1, 1, 1, 1), "counts \(result)")
check(mover.location == .linked(target: target) && names(target) == ["Newer", "Older", "Only", "Same", "Theirs"], "merged \(names(target))")
check((try? String(contentsOf: target.appendingPathComponent("Newer/SKILL.md"), encoding: .utf8)) == "mine", "newer wins")
check((try? String(contentsOf: target.appendingPathComponent("Older/SKILL.md"), encoding: .utf8)) == "theirs", "older kept")
check(result.backup.deletingLastPathComponent() == dir("d2") && result.backup.lastPathComponent.hasPrefix("skills-merge-backup-"), "backup \(result.backup.path)")
check(names(result.backup.appendingPathComponent("source")) == ["Newer", "Older", "Only", "Same"], "backup keeps the old skills")
check((try? String(contentsOf: result.backup.appendingPathComponent("overwritten/Newer/SKILL.md"), encoding: .utf8)) == "theirs", "replaced one kept")
check(!fm.fileExists(atPath: current.path), "old folder moved into backup")

// リンク切れ：移せない。リンクは作り直せる
try! fm.moveItem(at: dir("d3"), to: dir("d3-gone"))
check(mover.location == .broken(target: target.path), "broken \(mover.location)")
expectError(.brokenLink(target.path)) { try mover.move(to: dir("d4/skills")) }
try! mover.link(to: dir("d3-gone/skills"))
check(mover.location == .linked(target: dir("d3-gone/skills")) && names(dir("d3-gone/skills")).count == 5, "relinked")
try? fm.removeItem(at: opsRoot)

if failures == 0 { print("PASS: front matter, skill folder listing and folder moves") } else { print("\(failures) failure(s)"); exit(1) }
