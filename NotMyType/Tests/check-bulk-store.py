from pathlib import Path
import tempfile,subprocess
root=Path(__file__).resolve().parents[2]
for app,mod in [('NotMyType','NotMyType'),('NotMyType Lite','NotMyTypeLite')]:
 s=(root/app/'Sources'/mod/'LibraryStore.swift').read_text()
 def method(name):
  a=s.index('    func '+name+'(');b=s.index('\n    ///',a);return s[a:b]
 operation=method('setActive');notification=method('scheduleFontsChanged')
 ownership=(root/'NotMyType/Sources/NotMyType/ActivationOwnership.swift').read_text()
 ownership=ownership[:ownership.index('    func save()')] + '    func save() {}\n}\n'
 harness=r'''import Foundation
import CoreText
func L(_ s: String, _ args: CVarArg...) -> String { s }
struct FontFile: Sendable { let id: UUID; let fileName: String; let installed: Bool; var activatedAt: Date?; var deactivatedAt: Date? }
struct LibraryData { var files: [FontFile]; var active: Set<UUID> }
enum State { case active, conflict(String) }
@MainActor final class TaskProgress {
 static let shared = TaskProgress(); var final = 0; var updates = 0
 func begin(_ s:String) { final = 0; updates = 0 }
 func end() {}
 func update(_ i:Int, of:Int, detail:String = "") { final=i;updates += 1 }
}
actor Mock {
 static let shared = Mock(); var calls = 0; var scopes = Set<UInt32>()
 func hit(_ scope:CTFontManagerScope) { calls += 1;scopes.insert(scope.rawValue) }
}
enum FontworksRecovery { static func remember(_ files:[FontFile]) {} }
enum BulkFontUnregistration { static let batchSize = 64 }
enum FontActivation {
 static func deactivateBatch(_ files:[FontFile],scope:CTFontManagerScope) async -> [UUID:String] {
  await Mock.shared.hit(scope)
  await MainActor.run { LibraryStore.shared.scheduleFontsChanged() }
  await Task.yield()
  return Dictionary(uniqueKeysWithValues: files.filter { $0.fileName == "fail" }.map { ($0.id,"failure") })
 }
 static func activate(_ f:FontFile,scope:CTFontManagerScope)->String? { f.fileName == "fail" ? "failure" : nil }
 static func deactivate(_ f:FontFile,scope:CTFontManagerScope)->String? { nil }
 static func state(of f:FontFile)->State { f.fileName == "conflict" ? .conflict("other") : .active }
}
@MainActor final class LibraryStore {
 static let shared = LibraryStore()
 var activationOwnership = ActivationOwnership()
 func reconcileOwnership() {}
 func isActive(_ file: FontFile) -> Bool { data.active.contains(file.id) }
 func beginSearchCheck(deactivating: Bool) {}
 func finishSearchCheck(changed: Bool) {}
 var writes = 0
 var data = LibraryData(files:[],active:[]) { didSet { writes += 1 } }
 var isBusy = false;var fontMutationInProgress = false;var fontMutationGeneration = 0;var fontRefreshPending = false
 var userFontsScan:DispatchWorkItem?;var refreshTask:Task<Void,Never>?
 var status="";var message:(String,String)?;var refreshes=0;var scans=0
 func preferredAmongDuplicates(_ f:[FontFile])->[FontFile] { f }
 static func isLocked(_ f:FontFile)->Bool { f.fileName == "locked" }
 static func lockedReason(_ f:FontFile)->String { "locked" }
 static func isInstalled(_ f:FontFile)->Bool { f.installed }
 func save() {}
 func refreshStates() { precondition(!fontMutationInProgress);refreshes += 1 }
 func scanUserFonts() { precondition(!fontMutationInProgress);scans += 1 }
 func offerForce(_ f:[(file:FontFile,path:String)],title:String,body:String) { message=(title,body) }
'''+operation+'\n'+notification+r'''
}
@main struct Test {
 @MainActor static func main() async throws {
  let store=LibraryStore.shared
  let files=(0..<2436).map { FontFile(id:UUID(),fileName:$0 == 0 ? "fail" : ($0 == 1 ? "locked" : "font"),installed:false) }
  store.data=LibraryData(files:files,active:Set(files.map(\.id)));store.writes=0
  store.setActive(files,false)
  while store.isBusy { try await Task.sleep(for:.milliseconds(1)) }
  try await Task.sleep(for:.milliseconds(650))
  precondition(store.data.active == Set(files.prefix(2).map(\.id)))
  precondition(store.writes==1 && store.refreshes==1 && store.scans==1)
  precondition(TaskProgress.shared.final==2436 && TaskProgress.shared.updates==78)
  let calls=await Mock.shared.calls;precondition(calls==39)
  precondition(store.data.files[0].deactivatedAt==nil && store.data.files[2].deactivatedAt != nil)
  let mixed=[FontFile(id:UUID(),fileName:"font",installed:true),FontFile(id:UUID(),fileName:"font",installed:false)]
  store.data=LibraryData(files:mixed,active:Set(mixed.map(\.id)));store.setActive(mixed,false)
  while store.isBusy { try await Task.sleep(for:.milliseconds(1)) }
  precondition(store.data.active == [mixed[0].id])
  let scopes=await Mock.shared.scopes;precondition(scopes == [CTFontManagerScope.session.rawValue,CTFontManagerScope.persistent.rawValue])
  let activation=[FontFile(id:UUID(),fileName:"font",installed:false),FontFile(id:UUID(),fileName:"fail",installed:false),FontFile(id:UUID(),fileName:"conflict",installed:false)]
  store.data=LibraryData(files:activation,active:[]);store.setActive(activation,true)
  while store.isBusy { try await Task.sleep(for:.milliseconds(1)) }
  precondition(store.data.active == [activation[0].id])
  store.activationOwnership = ActivationOwnership()
  let a=FontFile(id:UUID(),fileName:"a",installed:false)
  let shared=FontFile(id:UUID(),fileName:"shared",installed:false)
  store.data=LibraryData(files:[a,shared],active:[])
  store.setActive([a,shared],true,owner:"A")
  while store.isBusy { try await Task.sleep(for:.milliseconds(1)) }
  store.setActive([shared],true,owner:"B")
  while store.isBusy { try await Task.sleep(for:.milliseconds(1)) }
  store.setActive([a,shared],false,owner:"A")
  while store.isBusy { try await Task.sleep(for:.milliseconds(1)) }
  precondition(store.data.active == [shared.id])
  precondition(store.activationOwnership.groups["A"] == nil)
  store.setActive([shared],false,owner:"B")
  while store.isBusy { try await Task.sleep(for:.milliseconds(1)) }
  precondition(store.data.active.isEmpty)
  precondition(store.activationOwnership.groups["B"] == nil)
  print("PASS real setActive routing: shared font remains until final owner releases")
  print("PASS 2436 targets: 39 batch calls, 1 data update, 1 refresh/scan; partial failure, locked, scope separation, activation conflict")
 }
}
'''
 if app != 'NotMyType':
  start=harness.index('  store.activationOwnership = ActivationOwnership()')
  end=harness.index('  print("PASS 2436 targets:',start)
  harness=harness[:start]+harness[end:]
 harness=harness.replace('\\\\.','\\.')
 with tempfile.TemporaryDirectory() as d:
  p=Path(d)/'Test.swift';p.write_text(ownership + '\n' + harness)
  subprocess.run(['swiftc','-parse-as-library',str(p),'-o',d+'/test'],check=True)
  subprocess.run([d+'/test'],check=True)
