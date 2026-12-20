from pathlib import Path
import subprocess,tempfile
root=Path(__file__).resolve().parents[2]
for app,mod in [('NotMyType','NotMyType'),('NotMyType Lite','NotMyTypeLite')]:
 s=(root/app/'Sources'/mod/'MenuShortcuts.swift').read_text().split('struct MenuShortcutsSection')[0]
 # Only the model is needed; use a fresh suite to avoid user settings.
 s=s[:s.index('    /// SwiftUI のメニュー')]+ '}\n'
 s=s.replace('UserDefaults.standard','testDefaults')
 harness='''import Foundation
let testDefaults = UserDefaults(suiteName: "NotMyType-Shortcut-Test-" + UUID().uuidString)!
func L(_ s: String) -> String { s }
struct KeyCombo: Codable, Equatable {
 var code: UInt32; var modifiers: UInt32
 static let command = UInt32(cmdKey), shift = UInt32(shiftKey), option = UInt32(optionKey), control = UInt32(controlKey)
}
'''+s+'''
@main struct Tests {
 @MainActor static func main() {
  let model = MenuShortcuts.shared
  precondition(model.combo(.activate) == KeyCombo(code:UInt32(kVK_ANSI_A),modifiers:KeyCombo.command|KeyCombo.shift))
  precondition(model.combo(.deactivate) == KeyCombo(code:UInt32(kVK_ANSI_D),modifiers:KeyCombo.command|KeyCombo.shift))
  let custom = KeyCombo(code:UInt32(kVK_ANSI_E),modifiers:KeyCombo.command|KeyCombo.option)
  precondition(model.combo(.allFonts) == nil)
  precondition(model.combo(.reveal)==KeyCombo(code:UInt32(kVK_ANSI_R),modifiers:KeyCombo.command|KeyCombo.option))
  model.set(.reveal,custom)
  precondition(model.combo(.reveal)==custom)
  model.set(.allFonts, custom)
  precondition(model.combo(.allFonts) == custom)
  precondition(try! JSONDecoder().decode(KeyCombo.self,from:testDefaults.data(forKey:"menuShortcut.allFonts")!) == custom)
  model.set(.allFonts,nil)
  model.set(.activate,custom); model.set(.deactivate,nil)
  precondition(model.combo(.activate)==custom && model.combo(.deactivate)==nil)
  precondition(try! JSONDecoder().decode(KeyCombo.self,from:testDefaults.data(forKey:"menuShortcut.activate")!)==custom)
  precondition(testDefaults.data(forKey:"menuShortcut.deactivate")!.isEmpty)
  model.resetAll()
  precondition(model.combo(.activate)==MenuShortcuts.Command.activate.defaultCombo)
  precondition(model.combo(.deactivate)==MenuShortcuts.Command.deactivate.defaultCombo)
  print("PASS defaults, custom setting, cleared setting, reset")
 }
}
'''
 with tempfile.TemporaryDirectory() as d:
  p=Path(d)/'test.swift';p.write_text(harness)
  subprocess.run(['swiftc','-parse-as-library',str(p),'-o',d+'/test'],check=True)
  subprocess.run([d+'/test'],check=True)
