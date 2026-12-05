from pathlib import Path
import subprocess,tempfile
root=Path(__file__).resolve().parents[2]
for app,mod in [('NotMyType','NotMyType'),('NotMyType Lite','NotMyTypeLite')]:
 s=(root/app/'Sources'/mod/'FontLibrary.swift').read_text();a=s.index('    static func deactivateBatch(');b=s.index('\n    ///',a)
 method=s[a:b]
 text=r'''import Foundation
import CoreText
struct FontFile: Sendable { let id = UUID(); let path: String; var url:URL { URL(fileURLWithPath:path) } }
enum SystemFolder { case adobeFonts
 static func of(_ p:String)->SystemFolder? { p.hasPrefix("/adobe/") ? .adobeFonts : nil }
}
final class Calls: @unchecked Sendable {
 static let shared=Calls();let lock=NSLock();var adobe:[String]=[];var ordinary:[String]=[]
 func add(_ p:String) { lock.lock();defer {lock.unlock()};adobe.append(p) }
 func batch(_ p:[String]) { lock.lock();defer {lock.unlock()};ordinary += p }
}
enum AdobeFontActivation {
 static func setEnabled(_ enabled:Bool,url:URL)->String? { precondition(!enabled);Calls.shared.add(url.path);return "adobe failure" }
}
enum BulkFontUnregistration {
 static func unregister(_ urls:[URL],scope:CTFontManagerScope) async -> [String:Int] {
  precondition(scope == .persistent);Calls.shared.batch(urls.map(\.path))
  return Dictionary(uniqueKeysWithValues:urls.filter { $0.path.contains("failure") }.map { ($0.path,999) })
 }
}
enum FontActivation {
 static func reason(_ code:Int)->String { "error \(code)" }
'''+method+r'''
}
@main struct Test {
 static func main() async {
  let ordinary=FontFile(path:"/fonts/normal"),failure=FontFile(path:"/fonts/failure"),adobe=FontFile(path:"/adobe/example")
  let files=INPUT
  let result=await FontActivation.deactivateBatch(files,scope:.persistent)
  precondition(result[ordinary.id]==nil && result[failure.id]=="error 999")
  ADOBE_ASSERT
  print("PASS ordinary and Adobe routing, per-file failure, scope forwarding")
 }
}
'''
 text=text.replace('\\\\.','\\.').replace('INPUT','[ordinary,failure,adobe]' if app=='NotMyType' else '[ordinary,failure]')
 text=text.replace('ADOBE_ASSERT','precondition(result[adobe.id]=="adobe failure" && Calls.shared.adobe==[adobe.path] && !Calls.shared.ordinary.contains(adobe.path))' if app=='NotMyType' else 'precondition(Calls.shared.adobe.isEmpty)')
 with tempfile.TemporaryDirectory() as d:
  p=Path(d)/'test.swift';p.write_text(text);subprocess.run(['swiftc','-parse-as-library',str(p),'-o',d+'/test'],check=True);subprocess.run([d+'/test'],check=True)
