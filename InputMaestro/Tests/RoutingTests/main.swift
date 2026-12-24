import AppKit
import Carbon

// No event is posted. All tested mappings produce exactly one returned event.
let tap = KeyTap()
tap.update(TapState(active: true, commands: CommandTable.all, ansiTrigger: .control, jisTrigger: .control))
tap.numpad.update(NumpadState(active: true, ansiTrigger: .fn, jisTrigger: .fn))
let proxy = OpaquePointer(bitPattern: 1)!
func event(_ code: CGKeyCode, _ down: Bool, _ flags: CGEventFlags, marker: Int64 = 0) -> CGEvent {
    let e = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: down)!
    e.flags = flags; e.setIntegerValueField(.eventSourceUserData, value: marker)
    return e
}
func route(_ e: CGEvent) -> CGEvent? {
    guard let output = tap.handle(proxy: proxy, type: e.type, event: e) else { return nil }
    if output.takeUnretainedValue() === e { return e }
    return output.takeRetainedValue()
}
let j = route(event(0x26, true, [.maskSecondaryFn]))!
precondition(j.getIntegerValueField(.keyboardEventKeycode) == 0x53)
let up = route(event(0x26, false, []))!
precondition(up.getIntegerValueField(.keyboardEventKeycode) == 0x53 && up.type == .keyUp, "release after fn released")
let f = route(event(3, true, [.maskControl]))!
precondition(f.getIntegerValueField(.keyboardEventKeycode) == 124, "control F still moves right")
_ = route(event(3, false, []))
let up1 = route(event(35, true, [.maskControl, .maskShift]))!
precondition(up1.getIntegerValueField(.keyboardEventKeycode) == 126 && up1.flags.contains(.maskShift), "control shift P selects upward by default")
_ = route(event(35, false, []))
tap.update(TapState(active: true, commands: CommandTable.resolved(bundleID: nil, passthrough: [:], disabled: ["previous.shift"]), ansiTrigger: .control, jisTrigger: .control))
let shiftP = event(35, true, [.maskControl, .maskShift])
precondition(route(shiftP) === shiftP && shiftP.getIntegerValueField(.keyboardEventKeycode) == 35 && shiftP.flags.contains([.maskControl, .maskShift]), "control shift P passes unchanged when its switch is off")
let shiftPUp = event(35, false, [.maskControl, .maskShift])
precondition(route(shiftPUp) === shiftPUp, "its release passes too")
let plainP = route(event(35, true, [.maskControl]))!
precondition(plainP.getIntegerValueField(.keyboardEventKeycode) == 126 && !plainP.flags.contains(.maskShift), "control P still moves up")
_ = route(event(35, false, []))
tap.update(TapState(active: true, commands: CommandTable.all, ansiTrigger: .control, jisTrigger: .control))
let synthetic = event(0x26, true, [.maskSecondaryFn], marker: KeyTap.marker)
precondition(route(synthetic) === synthetic, "synthetic output not converted twice")
tap.numpad.update(NumpadState(active: false))
let plain = event(0x26, true, [.maskSecondaryFn])
precondition(route(plain) === plain, "disabled keypad passes through")
tap.update(TapState(active: false))
let blocked = event(3, true, [.maskControl])
precondition(route(blocked) === blocked, "excluded / disabled editing passes through")
precondition(OCRText.clean("日 本 (test)", join: true, parens: true) == "日本 （test）")
precondition(OCRText.clean("日 本 (test)", join: false, parens: false) == "日 本 (test)")
print("PASS: combined routing, modifier release, synthetic events, disabled features, OCR formatting")

final class ActionCapture: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: Action?
    func record(_ action: Action) { lock.withLock { stored = action } }
    var value: Action? { lock.withLock { stored } }
}
let capture = ActionCapture()
tap.onAction = { action, _, _ in capture.record(action) }
tap.update(TapState(active: true, commands: CommandTable.all, ansiTrigger: .capsLock, jisTrigger: .capsLock))
precondition(route(event(123, true, [.maskControl, .maskShift])) == nil)
precondition(capture.value == .copyToParagraphStart, "physical control arrow alias works with Caps Lock trigger preference")
precondition(route(event(123, false, [])) == nil)
let withoutControl = event(124, true, [.maskShift])
precondition(route(withoutControl) === withoutControl, "alias does not consume shift arrow without control")
print("PASS: added Control-arrow shortcut routing with Caps Lock trigger setting")

tap.update(TapState(active: false, commands: [], ansiTrigger: .control, jisTrigger: .control))
tap.numpad.update(NumpadState(active: true, ansiTrigger: .fn, jisTrigger: .fn))
for code: CGKeyCode in [40, 16, 3] {
    for down in [true, false] {
        let original = event(code, down, [.maskControl])
        precondition(route(original) === original && original.flags.contains(.maskControl))
    }
}
precondition(route(event(0x26, true, [.maskSecondaryFn]))?.getIntegerValueField(.keyboardEventKeycode) == 0x53)
_ = route(event(0x26, false, []))
print("PASS: editing disabled, control K/Y/F unchanged and keypad enabled")
