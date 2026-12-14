import Foundation
func L(_ value: String) -> String { value }
@main struct CapsIndicatorStateTests {
    static func main() throws {
        // A root-only parent makes the app's read nil even after a verified write.
        precondition(CapsLockIndicator.displayedHidden(system: nil, canRestore: true, confirmed: true))
        precondition(!CapsLockIndicator.displayedHidden(system: nil, canRestore: false, confirmed: true))
        precondition(!CapsLockIndicator.displayedHidden(system: false, canRestore: true, confirmed: true))
        precondition(CapsLockIndicator.confirmedOutput("hidden\n", hide: true))
        precondition(!CapsLockIndicator.confirmedOutput(nil, hide: true))
        precondition(!CapsLockIndicator.confirmedOutput("restored", hide: true))
        precondition(CapsLockIndicator.confirmedOutput("restored", hide: false))
        let data = try PropertyListSerialization.data(fromPropertyList: ["redesigned_text_cursor": ["Enabled": false]], format: .xml, options: 0)
        precondition(CapsLockIndicator.systemState(data) == true)
        precondition(CapsLockIndicator.systemState(nil) == nil)
        print("CapsIndicatorStateTests PASS: protected-parent state, verified helper output, restore, cancellation")
    }
}
