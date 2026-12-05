"""Run each edition's actual scan method against an isolated store and delayed folder scanner."""
from pathlib import Path
import subprocess, tempfile
root=Path(__file__).resolve().parents[2]
for app,mod in [('NotMyType','NotMyType'),('NotMyType Lite','NotMyTypeLite')]:
 s=(root/app/'Sources'/mod/'LibraryStore.swift').read_text()
 a=s.index('    func scanUserFonts() {');b=s.index('\n    /// macOS に登録',a);method=s[a:b]
 assert method.index('let goneFiles = existingFiles.filter') < method.index('await MainActor.run')
 harness=r'''import Foundation
func L(_ s:String,_ args:CVarArg...)->String { s }
struct FontFile: Sendable { var id=UUID();var path:String;var url:URL { URL(fileURLWithPath:path) } }
struct Catalog { var files:[FontFile]=[];var active=Set<UUID>();var departed:[String:UUID]=[:]
 mutating func add(_ files:[FontFile])->Int { let old=Set(self.files.map(\.path));let new=files.filter { !old.contains($0.path) };self.files += new;return new.count }
}
enum SystemFolder { case system, adobeFonts, user
 static var scanned:[Self] { [.user] };var includesHiddenFiles:Bool { false };var path:String { "/tmp" }
 static func of(_ s:String)->Self? { nil }
}
enum AdobeFontActivation { static func wasDisabledHere(_ url:URL)->Bool { false } }
final class Probe: @unchecked Sendable {
 static let shared=Probe();let lock=NSLock();var running=0;var peak=0;var calls=0
 func begin() { lock.lock();running += 1;calls += 1;peak=max(peak,running);lock.unlock() }
 func end() { lock.lock();running -= 1;lock.unlock() }
 func counts()->(Int,Int) { lock.lock();defer {lock.unlock()};return(calls,peak) }
}
enum FontScanner {
 static func fontURLs(in urls:[URL])->[URL] {
  precondition(!Thread.isMainThread);Probe.shared.begin();Thread.sleep(forTimeInterval:0.08);Probe.shared.end()
  return [URL(fileURLWithPath:"/tmp/test-font.otf")]
 }
 static func read(_ url:URL)->FontFile? { precondition(!Thread.isMainThread);return FontFile(path:url.path) }
}
@MainActor final class LibraryStore {
 static let shared=LibraryStore();var data=Catalog();var scanTask:Task<Void,Never>?;var scanAgain=false
 var fontMutationInProgress=false;var fontRefreshPending=false;var fontMutationGeneration=0;var filesRevision=0
 var includeUserFonts=true;var status="";var saves=0;var refreshes=0;var schedules=0
 nonisolated static func registeredAdobeFontPaths()->Set<String> { [] }
 nonisolated static func isInstalled(_ f:FontFile)->Bool { false }
 nonisolated static func isHiddenSystemFont(_ f:FontFile)->Bool { false }
 func save() { saves += 1 };func refreshStates() { refreshes += 1 };func scheduleFontsChanged() { schedules += 1 }
''' + method + r'''
}
@main struct Test {
 @MainActor static func main() async throws {
  let store=LibraryStore.shared
  store.scanUserFonts();store.scanUserFonts();store.scanUserFonts()
  while store.scanTask != nil { try await Task.sleep(for:.milliseconds(5)) }
  precondition(Probe.shared.counts().0 == 2 && Probe.shared.counts().1 == 1)
  precondition(store.data.files.count == 1 && store.saves == 1)
  store.data=Catalog();store.scanUserFonts();store.filesRevision += 1
  while store.scanTask != nil { try await Task.sleep(for:.milliseconds(5)) }
  precondition(store.data.files.isEmpty && store.schedules == 1)
  store.scanUserFonts();store.fontMutationGeneration += 1
  while store.scanTask != nil { try await Task.sleep(for:.milliseconds(5)) }
  precondition(store.data.files.isEmpty && store.schedules == 2)
  store.fontMutationInProgress=true;store.scanUserFonts()
  precondition(store.scanTask == nil && store.fontRefreshPending)
  print("PASS actual scan: background I/O, single flight, one follow-up, stale catalog and mutation rejection")
 }
}
'''
 with tempfile.TemporaryDirectory() as d:
  p=Path(d)/'Test.swift';p.write_text(harness)
  subprocess.run(['swiftc','-parse-as-library',str(p),'-o',d+'/test'],check=True)
  subprocess.run([d+'/test'],check=True)
