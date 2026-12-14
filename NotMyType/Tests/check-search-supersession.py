"""Use each edition's real scheduling method; an uncooperative old request must never publish."""
from pathlib import Path
import subprocess,tempfile
root=Path(__file__).resolve().parents[2]
for app,mod in [('NotMyType','NotMyType'),('NotMyType Lite','NotMyTypeLite')]:
 src=root/app/'Sources'/mod;s=(src/'LibraryStore.swift').read_text()
 a=s.index('    private enum SearchPhase');b=s.index('\n    //',a);method=s[a:b].strip()
 # The method is followed by a blank line and the cache comment.
 harness=r'''import Foundation
struct FontFile:Sendable {}
struct DataModel { var files:[FontFile]=[] }
actor FontSearchIndex {
 func search(_ text:String,files:[FontFile],revision:Int) async throws -> Set<UUID> {
  // Deliberately ignore cancellation to verify the caller's latest-generation check.
  await withCheckedContinuation { c in DispatchQueue.global().asyncAfter(deadline:.now()+0.15) { c.resume() } }
  return [UUID(uuidString: text == "old" ? "00000000-0000-0000-0000-000000000001" : "00000000-0000-0000-0000-000000000002")!]
 }
}
@MainActor final class Store {
 var searchTask:Task<Void,Never>?;var searchGeneration=0;var searchIDs=Set<UUID>();var shownCache:Int?;var listVersion=0
 var filesRevision=0;var data=DataModel();let searchIndex=FontSearchIndex()
 var showingComparison = false
 var shownFiles = [1]
 var searchText="" { didSet { deactivationSearch = nil; scheduleSearch() } }
 func simulate(_ changed: Bool, remaining: Int, activating: Bool = false) {
  shownFiles = [1]
  beginSearchCheck(deactivating: !activating)
  scheduleSearch()
  finishSearchCheck(changed: changed)
  shownFiles = Array(repeating: 1, count: remaining)
 }
 func refresh() { checkEmptySearch(statesUpdated: true) }
''' + method + r'''
}
@main struct Test {
 @MainActor static func main() async throws {
  let store=Store();store.searchText="old"
  try await Task.sleep(for:.milliseconds(125))
  store.searchText="new"
  try await Task.sleep(for:.milliseconds(300))
  precondition(store.searchIDs == [UUID(uuidString:"00000000-0000-0000-0000-000000000002")!])
  store.searchText="old"
  try await Task.sleep(for:.milliseconds(125))
  store.searchText=""
  precondition(store.searchIDs.isEmpty)
  try await Task.sleep(for:.milliseconds(200))
  precondition(store.searchIDs.isEmpty)
  store.searchText="^FOT"
  store.simulate(true,remaining:0)
  store.refresh()
  precondition(store.searchText=="^FOT")
  try await Task.sleep(for:.milliseconds(350))
  precondition(store.searchText.isEmpty)
  store.searchText="^AH"
  store.simulate(true,remaining:1)
  try await Task.sleep(for:.milliseconds(350))
  store.refresh()
  precondition(store.searchText=="^AH")
  store.simulate(true,remaining:0)
  store.searchText="new"
  try await Task.sleep(for:.milliseconds(350))
  store.refresh()
  precondition(store.searchText=="new")
  for (changed,activating) in [(false,false),(true,true),(true,false)] {
   store.simulate(changed,remaining:0,activating:activating)
   try await Task.sleep(for:.milliseconds(350))
   precondition(store.searchText=="new")
   store.refresh()
   precondition(store.searchText.isEmpty == (changed && !activating))
  }
  print("PASS deactivation, both completion orders, remaining result, new query, failure, activation")
  print("PASS latest search only; canceled late results cannot replace newer query or cleared filter")
 }
}
'''
 with tempfile.TemporaryDirectory() as d:
  p=Path(d)/'Test.swift';p.write_text(harness)
  subprocess.run(['swiftc','-parse-as-library',str(src/'FontSearchQuery.swift'),str(p),'-o',d+'/test'],check=True)
  subprocess.run([d+'/test'],check=True)
