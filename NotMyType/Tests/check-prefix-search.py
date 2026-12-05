"""Exercise the actual LibraryStore search block with multiple files/faces and FontDB."""
from pathlib import Path
import subprocess,tempfile
root=Path(__file__).resolve().parents[2]
for app, module in [('NotMyType','NotMyType'),('NotMyType Lite','NotMyTypeLite')]:
    src=root/app/'Sources'/module
    source=(src/'LibraryStore.swift').read_text()
    start=source.index('        let query = FontSearchQuery(searchText)')
    end=source.index('\n    }', start)
    block=source[start:end]
    harness='''import Foundation
struct Face { var family: String; var localizedFamily: String?; var postScriptName: String; var fullName: String }
struct File { var fileName: String; var faces: [Face] }
struct Record { var name: String; var menuName: String; var searchText: String }
enum FontDB {
 static func record(for file: File) -> Record? {
  if file.fileName == "metadata" { return Record(name: "Other", menuName: "AH-Menu", searchText: "Other AH-Menu") }
  if file.fileName == "maker" { return Record(name: "Other", menuName: "Other", searchText: "Other AH-Maker") }
  return nil
 }
}
func search(_ searchText: String, _ files: [File]) -> [File] {
''' + block + '''
}
let files = [
 File(fileName:"AH-file.otf",faces:[]),
 File(fileName:"other.otf",faces:[Face(family:"Family",localizedFamily:nil,postScriptName:"Other",fullName:"Other"),Face(family:"Family",localizedFamily:"和文",postScriptName:"AH-PS",fullName:"Other")]),
 File(fileName:"ABC-AH.otf",faces:[]),
 File(fileName:"metadata",faces:[]),File(fileName:"maker",faces:[])]
precondition(search("^AH",files).map(\\.fileName) == EXPECTED)
precondition(search("AH",files).count == COUNT)
precondition(search("^",files).count == files.count)
precondition(search("^和",files).map(\\.fileName) == ["other.otf"])
print("PASS actual store search: names, multi-face, localized name, metadata, empty prefix")
'''
    harness=harness.replace('EXPECTED','["AH-file.otf","other.otf","metadata"]' if app=='NotMyType' else '["AH-file.otf","other.otf"]').replace('COUNT','5' if app=='NotMyType' else '3')
    with tempfile.TemporaryDirectory() as folder:
        p=Path(folder)/'main.swift';p.write_text(harness)
        subprocess.run(['swiftc',str(src/'FontSearchQuery.swift'),str(p),'-o',folder+'/test'],check=True)
        subprocess.run([folder+'/test'],check=True)
