"""Exercise the actual asynchronous search index with multiple files/faces and FontDB."""
from pathlib import Path
import subprocess,tempfile
root=Path(__file__).resolve().parents[2]
for app, module in [('NotMyType','NotMyType'),('NotMyType Lite','NotMyTypeLite')]:
    src=root/app/'Sources'/module
    harness='''import Foundation
struct Face: Sendable { var family: String; var localizedFamily: String?; var postScriptName: String; var fullName: String }
struct FontFile: Sendable { var id = UUID(); var fileName: String; var faces: [Face] }
struct Record { var name: String; var menuName: String; var searchText: String }
enum FontDB {
 static func record(for file: FontFile) -> Record? {
  if file.fileName == "metadata" { return Record(name: "Other", menuName: "AH-Menu", searchText: "Other AH-Menu") }
  if file.fileName == "maker" { return Record(name: "Other", menuName: "Other", searchText: "Other AH-Maker") }
  return nil
 }
}
@main struct Test {
static func main() async throws {
let index = FontSearchIndex()
func search(_ text: String, _ files: [FontFile]) async throws -> [FontFile] {
 let ids = try await index.search(text, files: files, revision: 1)
 return files.filter { ids.contains($0.id) }
}
let files = [
 FontFile(fileName:"AH-file.otf",faces:[]),
 FontFile(fileName:"other.otf",faces:[Face(family:"Family",localizedFamily:nil,postScriptName:"Other",fullName:"Other"),Face(family:"Family",localizedFamily:"和文",postScriptName:"AH-PS",fullName:"Other")]),
 FontFile(fileName:"ABC-AH.otf",faces:[]),
 FontFile(fileName:"metadata",faces:[]),FontFile(fileName:"maker",faces:[])]
let prefix = try await search("^AH",files)
let contains = try await search("AH",files)
let empty = try await search("^",files)
let localized = try await search("^和",files)
precondition(prefix.map(\\.fileName) == EXPECTED)
precondition(contains.count == COUNT)
precondition(empty.count == files.count)
precondition(localized.map(\\.fileName) == ["other.otf"])
print("PASS actual search index: multi-face, localized name, metadata and prefix")
}}
'''
    harness=harness.replace('EXPECTED','["AH-file.otf","other.otf","metadata"]' if app=='NotMyType' else '["AH-file.otf","other.otf"]').replace('COUNT','5' if app=='NotMyType' else '3')
    with tempfile.TemporaryDirectory() as folder:
        p=Path(folder)/'main.swift';p.write_text(harness)
        subprocess.run(['swiftc','-parse-as-library',str(src/'FontSearchQuery.swift'),str(src/'FontSearchIndex.swift'),str(p),'-o',folder+'/test'],check=True)
        subprocess.run([folder+'/test'],check=True)
