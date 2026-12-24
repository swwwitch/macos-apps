import Foundation

var failures = 0
func check(_ condition: Bool, _ message: String, line: Int = #line) {
    if !condition { failures += 1; print("FAIL line \(line): \(message)") }
}

// Matching: exact modifiers, ⇧ carried only where allowed, ⌘ variants kept apart.
let all = CommandTable.all
check(CommandTable.match(code: 3, mods: [], in: all)?.id == "forward", "⌃F")
check(CommandTable.match(code: 3, mods: .shift, in: all)?.id == "forward", "⌃⇧F selects")
check(CommandTable.match(code: 3, mods: .option, in: all) == nil, "⌃⌥F is left alone")
check(CommandTable.match(code: 40, mods: [], in: all)?.id == "killLine", "⌃K")
check(CommandTable.match(code: 6, mods: .command, in: all)?.id == "copyToLineEnd", "⌃⌘Z")
check(CommandTable.match(code: 40, mods: .command, in: all) == nil, "⌃⌘K is free (⌃K means cut)")
check(CommandTable.match(code: 7, mods: [], in: all)?.id == "killToLineStart", "⌃X")
check(CommandTable.match(code: 7, mods: .command, in: all)?.id == "copyToLineStart", "⌃⌘X")
check(CommandTable.match(code: 40, mods: .shift, in: all) == nil, "⌃⇧K is left alone")
check(CommandTable.match(code: 126, mods: [], in: all) == nil, "⌃↑ stays with Mission Control")
check(CommandTable.match(code: 126, mods: .shift, in: all)?.id == "moveParagraphUp", "⌃⇧↑")
// The ⇧ variant has its own switch: ⌃⇧P passes, ⌃P and the other ⇧ variants stay; ⌃P off takes both.
let noShiftP = CommandTable.resolved(bundleID: nil, passthrough: [:], disabled: ["previous.shift"])
check(CommandTable.match(code: 35, mods: [], in: noShiftP)?.id == "previous", "⌃P stays")
check(CommandTable.match(code: 35, mods: .shift, in: noShiftP) == nil, "⌃⇧P passes")
check(CommandTable.match(code: 45, mods: .shift, in: noShiftP)?.id == "next", "⌃⇧N unaffected")
let noP = CommandTable.resolved(bundleID: nil, passthrough: [:], disabled: ["previous"])
check(CommandTable.match(code: 35, mods: [], in: noP) == nil && CommandTable.match(code: 35, mods: .shift, in: noP) == nil, "⌃P off takes ⌃⇧P")
check(CommandTable.match(code: 35, mods: .shift, in: CommandTable.resolved(bundleID: nil, passthrough: [:], disabled: []))?.id == "previous", "⌃⇧P on by default")
check(all.first { $0.id == "previous" }?.shiftID == "previous.shift" && all.first { $0.id == "previous" }?.shiftLabel == "⌃⇧P", "⇧ variant ID and label")
// No two commands on the same key and modifiers.
var seen = Set<String>()
for command in all { check(seen.insert("\(command.key)-\(command.mods.rawValue)").inserted, "duplicate \(command.label)") }
// Arrows carry the Fn and keypad flags, letters do not.
check(CommandTable.right.flags.contains(.maskNumericPad) && CommandTable.right.flags.contains(.maskSecondaryFn), "arrow flags")
check(Stroke(code: 8, mods: .command, label: "").flags == .maskCommand, "⌘C flags")

let suite = "InputMaestro.tests." + UUID().uuidString
let prefs = UserDefaults(suiteName: suite)!
for group in KeyGroup.allCases {
    prefs.set([group == .basic ? "Common" : "common", group.rawValue], forKey: group.passthroughKey)
}
prefs.set(["common", "assist", "com.adobe.Illustrator"], forKey: KeyGroup.assist.passthroughKey)
CommandTable.migrateEditingLists(prefs)
let moved = prefs.stringArray(forKey: CommandTable.allEditingKey) ?? []
check(moved == ["com.adobe.illustrator", "Common"], "Move common apps and Illustrator once")
for group in KeyGroup.allCases {
    check(prefs.stringArray(forKey: group.passthroughKey) == [group.rawValue], "Keep individual entries")
}
for id in ["COM.ADOBE.ILLUSTRATOR", "common"] {
    check(CommandTable.resolved(bundleID: id, passthrough: [:], disabled: [], allEditing: moved).isEmpty, "Pass all editing keys")
}
prefs.set([String](), forKey: CommandTable.allEditingKey)
CommandTable.migrateEditingLists(prefs)
check(prefs.stringArray(forKey: CommandTable.allEditingKey) == [], "Respect removal on relaunch")
prefs.removePersistentDomain(forName: suite)

// Per-app resolution: pass-through groups dropped, VS Code's own keys swapped in, case-insensitive IDs.
let chrome = CommandTable.resolved(bundleID: "com.google.Chrome", passthrough: CommandTable.initialPassthrough, disabled: [])
check(!chrome.contains { $0.group == .basic && !$0.ignoresPassthrough } && !chrome.contains { $0.group == .paragraph }, "Chrome passes basic and paragraph keys")
check(chrome.contains { $0.id == "enter" }, "Chrome still gets the typing helpers")
check(!chrome.contains { $0.id == "killLine" } && chrome.contains { $0.id == "yank" }, "Browser ⌃K passes through; ⌃Y is retained")
for browser in CommandTable.browserBundleIDs {
    for passthrough: [KeyGroup: [String]] in [[:], CommandTable.initialPassthrough] {
        let commands = CommandTable.resolved(bundleID: browser.uppercased(), passthrough: passthrough, disabled: [])
        check(CommandTable.match(code: 34, mods: [], in: commands) == nil, "Browser ⌃I passes through: \(browser)")
        check(CommandTable.match(code: 40, mods: [], in: commands) == nil, "Browser ⌃K passes through: \(browser)")
        check(commands.contains { $0.id == "yank" }, "Browser ⌃Y retained: \(browser)")
    }
}
let editor = CommandTable.resolved(bundleID: "com.apple.TextEdit", passthrough: [:], disabled: [])
check(CommandTable.match(code: 34, mods: [], in: editor)?.id == "tab", "Non-browser ⌃I retained")
check(CommandTable.match(code: 40, mods: [], in: editor)?.id == "killLine", "Non-browser ⌃K retained")
check(CommandTable.match(code: 6, mods: [.option, .command], in: all)?.id == "copyToTextEnd", "⌃⌥⌘Z")
check(CommandTable.match(code: 7, mods: .option, in: all) == nil, "⌃⌥X is left alone")
let inDesign = CommandTable.resolved(bundleID: "com.adobe.InDesign", passthrough: CommandTable.initialPassthrough, disabled: [])
check(!inDesign.contains { $0.id == "pageUp" } && !inDesign.contains { $0.id == "enter" }, "InDesign: ⌃U and ⌃M stay with Keyboard Maestro")
check(inDesign.first { $0.id == "moveParagraphUp" }?.action == .unsupported, "InDesign: no paragraph swap")
if case .inDesignScript(let path, _)? = inDesign.first(where: { $0.id == "killLine" })?.action { check(path.hasSuffix("IdDeleteFromCursorToEnd.jsx"), "InDesign ⌃K script") } else { check(false, "InDesign ⌃K") }
check(inDesign.first { $0.id == "lineEnd" }?.action == .keys([CommandTable.paragraphDownSelect, CommandTable.right, CommandTable.left]), "InDesign ⌃E")
check(!CommandTable.initialExcluded.contains("com.adobe.InDesign"), "InDesign is not excluded at first")
let code = CommandTable.resolved(bundleID: "com.microsoft.vscode", passthrough: [:], disabled: ["tab"])
check(code.first { $0.id == "moveParagraphUp" }?.action == .keys([Stroke(code: 126, mods: .option, label: "⌥↑")]), "VS Code ⌥↑")
check(!code.contains { $0.id == "tab" }, "disabled command left out")
check(CommandTable.resolved(bundleID: nil, passthrough: CommandTable.initialPassthrough, disabled: []).count == all.count, "unknown app gets all")

// Triggers.
check(TriggerKey.capsLock.pressed(control: false, capsLock: true) && !TriggerKey.capsLock.pressed(control: true, capsLock: false), "Caps Lock trigger")
check(TriggerKey.both.pressed(control: true, capsLock: false) && TriggerKey.both.pressed(control: false, capsLock: true), "both")

// Paragraphs, as the JXA scripts split them.
let text = "one\ntwo\r\nthree\u{2029}" as NSString
let list = TextRanges.paragraphs(text)
check(list == [Paragraph(start: 0, contentEnd: 3, end: 4), Paragraph(start: 4, contentEnd: 7, end: 9),
               Paragraph(start: 9, contentEnd: 14, end: 15), Paragraph(start: 15, contentEnd: 15, end: 15)], "split \(list)")
check(TextRanges.index(at: 3, in: list) == 0 && TextRanges.index(at: 4, in: list) == 1 && TextRanges.index(at: 15, in: list) == 3, "index")
// ⌃K: to the end of the paragraph, then the break; a selection as it is.
check(TextRanges.killToLineEnd(text, selection: NSRange(location: 5, length: 0)) == NSRange(location: 5, length: 2), "⌃K mid")
check(TextRanges.killToLineEnd(text, selection: NSRange(location: 7, length: 0)) == NSRange(location: 7, length: 2), "⌃K at end takes \\r\\n")
check(TextRanges.killToLineEnd(text, selection: NSRange(location: 15, length: 0)).length == 0, "⌃K at the very end")
check(TextRanges.killToLineEnd(text, selection: NSRange(location: 1, length: 5)) == NSRange(location: 1, length: 5), "⌃K selection")
// ⌃X: from the paragraph start to the caret / selection end.
check(TextRanges.killToLineStart(text, selection: NSRange(location: 6, length: 0)) == NSRange(location: 4, length: 2), "⌃X")
check(TextRanges.killToLineStart(text, selection: NSRange(location: 4, length: 0)).length == 0, "⌃X at start")
// ⌃S: whole paragraphs with the break; a selection ending right after a break stays in its paragraph.
check(TextRanges.paragraphSelection(text, selection: NSRange(location: 5, length: 0)) == NSRange(location: 4, length: 5), "⌃S")
check(TextRanges.paragraphSelection(text, selection: NSRange(location: 0, length: 4)) == NSRange(location: 0, length: 4), "⌃S selected line")
check(TextRanges.paragraphSelection(text, selection: NSRange(location: 1, length: 5)) == NSRange(location: 0, length: 9), "⌃S two")
// Swap pairs.
check(TextRanges.swapPair(text, selection: NSRange(location: 0, length: 0), up: true) == nil, "top cannot go up")
if let pair = TextRanges.swapPair(text, selection: NSRange(location: 5, length: 0), up: true) {
    check(pair.upper.start == 0 && pair.lower.start == 4 && !pair.movingIsUpper, "up pair")
} else { check(false, "up pair missing") }
if let pair = TextRanges.swapPair(text, selection: NSRange(location: 5, length: 0), up: false) {
    check(pair.upper.start == 4 && pair.lower.start == 9 && pair.movingIsUpper, "down pair")
} else { check(false, "down pair missing") }

// The 「キー」 table: four categories, every command in exactly one row, ⌃Y and ⌃Z on one row.
var listed: [String] = []
for category in KeyCategory.allCases {
    for row in CommandTable.rows(in: category) {
        if let command = row.standard { check(command.standard, "standard column \(command.id)"); listed.append(command.id) }
        if let command = row.extended { check(!command.standard, "extended column \(command.id)"); listed.append(command.id) }
    }
}
check(listed.sorted() == all.map(\.id).sorted(), "every command once in the table")
check(CommandTable.rows(in: .killYank).map(\.id) == ["killLine", "killToLineStart", "yank"], "Kill/Yank rows: ⌃K, ⌃X, ⌃Y (no ⌃Z)")
check(CommandTable.match(code: 6, mods: [], in: all) == nil, "⌃Z is not used")
check(all.filter(\.standard).map(\.keyLabel).sorted() == ["A", "B", "D", "E", "F", "K", "N", "P", "Y"], "macOS's own Emacs keys")

// ⌃A / ⌃E: paragraph start / end; ⇧ keeps the other end.
check(TextRanges.paragraphEdge(text, selection: NSRange(location: 5, length: 0), end: true, extend: false) == NSRange(location: 7, length: 0), "⌃E")
check(TextRanges.paragraphEdge(text, selection: NSRange(location: 5, length: 0), end: false, extend: false) == NSRange(location: 4, length: 0), "⌃A")
check(TextRanges.paragraphEdge(text, selection: NSRange(location: 5, length: 0), end: true, extend: true) == NSRange(location: 5, length: 2), "⌃⇧E")
check(TextRanges.paragraphEdge(text, selection: NSRange(location: 6, length: 0), end: false, extend: true) == NSRange(location: 4, length: 2), "⌃⇧A")
check(TextRanges.paragraphEdge(text, selection: NSRange(location: 7, length: 0), end: true, extend: false) == NSRange(location: 7, length: 0), "⌃E at the end stays")

// Copy to paragraph end crosses visual wraps and excludes paragraph separators.
check(CommandTable.match(code: 6, mods: .command, in: all)?.action == .copyToParagraphEnd, "⌃⌘Z copies paragraph")
check(inDesign.first { $0.id == "copyToLineEnd" }?.action == .keys([CommandTable.paragraphDownSelect, Stroke(code: 123, mods: .shift, label: "⇧←"), CommandTable.copy]), "InDesign copies paragraph without break")
for separator in ["\n", "\r", "\r\n", "\u{2029}"] {
    let sample = ("あ😀 long wrapped paragraph" + separator + "next") as NSString
    let range = TextRanges.paragraphEdge(sample, selection: NSRange(location: 3, length: 0), end: true, extend: true)
    check(sample.substring(with: range) == " long wrapped paragraph", "copy excludes separator \(separator.debugDescription)")
    check(TextRanges.paragraphEdge(sample, selection: NSRange(location: NSMaxRange(range), length: 0), end: true, extend: true).length == 0, "copy at paragraph end is empty")
}
check(TextRanges.paragraphEdge("" as NSString, selection: NSRange(location: 0, length: 0), end: true, extend: true).length == 0, "empty copy")

// Copy to paragraph start must cross visual wraps and preserve UTF-16 boundaries.
check(CommandTable.match(code: 7, mods: .command, in: all)?.action == .copyToParagraphStart, "control command X copies to paragraph start")
check(inDesign.first { $0.id == "copyToLineStart" }?.action == .keys([CommandTable.paragraphUpSelect, CommandTable.copy]), "InDesign selects paragraph start rather than visual line")
for separator in ["\n", "\r", "\r\n", "\u{2029}"] {
    let prefix = "previous" + separator
    let sample = (prefix + "あ😀 long wrapped paragraph") as NSString
    let caret = (prefix + "あ😀 long wrapped") .utf16.count
    let range = TextRanges.paragraphEdge(sample, selection: NSRange(location: caret, length: 0), end: false, extend: true)
    check(sample.substring(with: range) == "あ😀 long wrapped", "paragraph start excludes previous paragraph and separator")
    check(TextRanges.paragraphEdge(sample, selection: NSRange(location: prefix.utf16.count, length: 0), end: false, extend: true).length == 0, "paragraph start leaves clipboard unchanged")
}
check(TextRanges.paragraphEdge("" as NSString, selection: NSRange(location: 0, length: 0), end: false, extend: true).length == 0, "empty paragraph start")

check(CommandTable.match(code: 123, mods: .shift, in: all)?.id == "copyToLineStart", "control shift left alias")
check(CommandTable.match(code: 124, mods: .shift, in: all)?.id == "copyToLineEnd", "control shift right alias")
check(CommandTable.match(code: 124, mods: [.shift, .command], in: all)?.id == "copyToTextEnd", "control shift command right alias")
for command in all {
    for shortcut in command.alternates {
        check(!all.contains { $0.key == shortcut.code && $0.mods == shortcut.mods }, "alias does not shadow another command")
    }
}
if failures > 0 { print("\(failures) failure(s)"); exit(1) }
print("PASS: command table, per-app resolution, triggers and paragraph ranges")
