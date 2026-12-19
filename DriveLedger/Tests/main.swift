import Foundation

// 一時フォルダーをドライブに見立てて、カタログの作成・検索・更新・中止を確かめる。
var failures = 0
func check(_ condition: Bool, _ name: String, _ detail: @autoclosure () -> String = "") {
    if condition { print("ok   \(name)") } else { failures += 1; print("FAIL \(name) \(detail())") }
}
let fm = FileManager.default
let base = fm.temporaryDirectory.appendingPathComponent("driveledger-test-\(UUID().uuidString)")
let drive = base.appendingPathComponent("drive"), store = CatalogStore(folder: base.appendingPathComponent("catalogs"))
defer { try? fm.removeItem(at: base) }
func make(_ path: String, _ size: Int = 10) {
    let url = drive.appendingPathComponent(path)
    try! fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! Data(count: size).write(to: url)
}
make("2023/ロゴ/LOGO_final.ai", 100)
make("2023/ロゴ/" + "ガイドライン".decomposedStringWithCanonicalMapping + ".pdf", 200)
make("2023/ＡＢＣ　全角.psd", 300)
make("2024/photo.JPG", 1000)
make("2024/a:b.txt", 5)             // Finder では a/b.txt
make("Tool.app/Contents/MacOS/tool", 4000)
make(".hidden/secret.txt"); make(".DS_Store"); make("$RECYCLE.BIN/x.txt"); make("Icon\r")
make("100%_done'x.txt", 7)
try! fm.createSymbolicLink(at: drive.appendingPathComponent("link"), withDestinationURL: drive.appendingPathComponent("2024"))
make("locked/inside.txt")
chmod(drive.appendingPathComponent("locked").path, 0)

var info = CatalogInfo(driveID: "TEST-1", name: "テストHDD"); info.capacity = 1_000_000; info.memo = "棚の2段目"
let scanner = DriveScanner(root: drive)
try store.build(info, scanner: scanner, cancel: CancelFlag(), progress: { _ in })
var loaded = store.load()
check(loaded.catalogs.count == 1 && loaded.broken.isEmpty, "カタログを1つ読める")
var catalog = loaded.catalogs[0]
check(catalog.info.name == "テストHDD" && catalog.info.memo == "棚の2段目" && catalog.info.capacity == 1_000_000, "概要が戻る")
check(catalog.info.files == 8, "ファイル数（パッケージは1つ、隠し項目は数えない）", "\(catalog.info.files)")
check(catalog.info.folders == 4, "フォルダー数", "\(catalog.info.folders)")
check(catalog.info.unreadable == 1, "読めないフォルダーを数える", "\(catalog.info.unreadable)")

func names(_ query: String, _ kind: KindFilter = .all, limit: Int = 100) -> [String] {
    try! CatalogSearch.run(store.load().catalogs, words: SearchText.words(query), kind: kind, sort: .name, ascending: true, limit: limit).hits.map(\.item.displayName)
}
check(names("logo") == ["LOGO_final.ai"], "大文字・小文字の差をなくす", "\(names("logo"))")
check(names("ガイド").count == 1, "NFDの名前を見つける")
check(names("ガイド".decomposedStringWithCanonicalMapping).count == 1, "NFDの検索語でも見つける")
check(names("カイト").isEmpty, "濁点は区別する")
check(names("ｶﾞｲﾄﾞ").count == 1, "半角カナでも見つける")
check(names("abc 全角").count == 1 && names("abc　全角").count == 1, "全角英字と空白区切り（AND）")
check(names("a/b").count == 1, "Finderの「/」を含む名前")
check(names("100%_").count == 1 && names("'x").count == 1 && names("%").count == 1, "記号をそのまま探す")
check(names("secret").isEmpty && names("RECYCLE").isEmpty && names("DS_Store").isEmpty, "隠し項目は入らない")
check(names("tool") == ["Tool.app"], "パッケージの中は入らない", "\(names("tool"))")
check(names("", .image) == ["photo.JPG"] && names("", .adobe).count == 2, "種類で絞る")
check(names("", .folder).count == 4, "フォルダーだけ", "\(names("", .folder))")
check(names("テストHDD").isEmpty, "ドライブ自身は出ない")

let children = try catalog.children(of: CatalogWriter.rootID)
check(Set(children.map(\.name)) == ["2023", "2024", "Tool.app", "link", "locked", "100%_done'x.txt"], "一番上の中身", "\(children.map(\.name))")
check(children.first { $0.name == "2023" }?.size == 600 && children.first { $0.name == "Tool.app" }?.size == 4000, "フォルダー・パッケージの大きさ")
check(children.first { $0.name == "Tool.app" }?.kind == .package, "パッケージと見分ける")
let hit = try CatalogSearch.run([catalog], words: ["logo"], kind: .all, sort: .name, ascending: true, limit: 10).hits[0]
check(hit.folderPath == "2023/ロゴ", "場所のパス", hit.folderPath)
check(try catalog.ancestors(of: hit.item.parent).map(\.name) == ["2023", "ロゴ"], "上のフォルダーの並び")
let limited = try CatalogSearch.run([catalog], words: [], kind: .all, sort: .size, ascending: false, limit: 2)
check(limited.hits.count == 2 && limited.total == 12 && limited.hits[0].item.name == "Tool.app", "上限と全体の件数・大きさ順", "\(limited.total) \(limited.hits.map(\.item.name))")

// パッケージの中も記録
try store.build(info, scanner: DriveScanner(root: drive, includesPackageContents: true), cancel: CancelFlag(), progress: { _ in })
check(names("tool").count == 2, "パッケージの中も記録する設定")

// メモは更新しても残る
try Catalog.saveMemo("青い箱", at: store.url(for: "TEST-1"))
make("2025/new.txt"); try! fm.removeItem(at: drive.appendingPathComponent("2024/photo.JPG")); info.name = "新しい名前"; info.memo = ""
try store.build(info, scanner: scanner, cancel: CancelFlag(), progress: { _ in })
loaded = store.load(); catalog = loaded.catalogs[0]
check(loaded.catalogs.count == 1 && catalog.info.memo == "青い箱" && catalog.info.name == "新しい名前", "更新でメモを引き継ぐ")
check(names("new.txt").count == 1 && names("photo").isEmpty, "更新で中身が入れ替わる")

// 中止・失敗では前のカタログが残り、作りかけも残らない
for i in 0..<600 { make("many/f\(i).txt", 1) }
let cancelled = CancelFlag(); cancelled.cancel()
do { try store.build(info, scanner: scanner, cancel: cancelled, progress: { _ in }); check(false, "中止") } catch { check(error as? CatalogError == .cancelled, "中止") }
do { try store.build(info, scanner: DriveScanner(root: base.appendingPathComponent("none")), cancel: CancelFlag(), progress: { _ in }); check(false, "外れたドライブ") } catch { check(error as? CatalogError == .disconnected, "外れたドライブ") }
do { try store.build(info, scanner: DriveScanner(root: drive.appendingPathComponent("locked")), cancel: CancelFlag(), progress: { _ in }); check(false, "読めないドライブ") } catch {
    if case .unreadable = error as? CatalogError { check(true, "読めないドライブ") } else { check(false, "読めないドライブ", "\(error)") }
}
check(names("new.txt").count == 1, "失敗しても前のカタログが残る")
check(try fm.contentsOfDirectory(atPath: store.folder.path).count == 1, "作りかけが残らない")

// 壊れたファイル・作りかけ
try Data("x".utf8).write(to: store.folder.appendingPathComponent("BAD.drivecatalog"))
try Data("x".utf8).write(to: store.folder.appendingPathComponent(".T.scanning"))
store.removeLeftovers()
check(store.load().broken.count == 1 && store.load().catalogs.count == 1, "壊れたカタログは分けて返す")
check(!fm.fileExists(atPath: store.folder.appendingPathComponent(".T.scanning").path), "作りかけを片づける")
chmod(drive.appendingPathComponent("locked").path, 0o755)

try? fm.removeItem(at: base)
print(failures == 0 ? "PASS" : "\(failures) FAILED")
exit(failures == 0 ? 0 : 1)
