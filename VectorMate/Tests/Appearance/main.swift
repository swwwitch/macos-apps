import Foundation
import JavaScriptCore
func L(_ key: String) -> String { key }
let commands = Catalog.all
precondition(commands.count == 49 && Set(commands.map(\.id)).count == 49)
let context = JSContext()!
let action = try! String(contentsOfFile: "Resources/Actions/strokeRound1pt.aia", encoding: .utf8)
var scripts = 0
for command in commands {
    for dialog in [false, true] {
        guard let source = ScriptBuilder.source(for: command, values: [:], dialog: dialog,
                                                recorded: { _ in action }, resourceFile: { _ in "/tmp/openpath.ai" }) else { continue }
        context.exception = nil
        context.setObject(source, forKeyedSubscript: "src" as NSString)
        context.evaluateScript("new Function(src)")
        precondition(context.exception == nil, command.id)
        scripts += 1
    }
}
// The new sign-inversion key must not shadow an appearance command's default.
precondition(!commands.compactMap(\.defaultKey).contains { $0.code == 27 && $0.modifiers == DefaultKey.control })
print("Appearance: 49 unique commands, \(scripts) generated scripts parsed; Control-minus is free")

func expect(_ condition: Bool, _ message: String) { precondition(condition, message) }
// Offset Path must open Illustrator's dialog for both ordinary and Option execution.
let offsetCommand = Catalog.all.first { $0.id == "offsetPath" }!
expect(offsetCommand.opensDialog, "Offset Path advertises its dialog")
expect(offsetCommand.params.isEmpty, "Offset Path does not offer unused immediate-apply values")
expect(offsetCommand.defaultKey == DefaultKey(code: 1, modifiers: DefaultKey.shift), "Offset Path preserves its hotkey")
for optionDialog in [false, true] {
    let offsetSource = ScriptBuilder.source(for: offsetCommand, values: ["offset": 99], dialog: optionDialog)!
    expect(offsetSource.contains("app.executeMenuCommand(\"Live Offset Path\");"), "Offset Path opens the effect dialog")
    expect(!offsetSource.contains("applyEffect"), "Offset Path never silently applies stored values")
}


print("Offset Path dialog regression passed")
