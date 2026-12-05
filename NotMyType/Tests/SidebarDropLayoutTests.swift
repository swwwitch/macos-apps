import AppKit
import SwiftUI

@main struct SidebarDropLayoutTests {
    @MainActor static func main() {
        let row = HStack {
            Image(systemName: "minus.square.fill")
            Label("AXIS", systemImage: "folder")
            Spacer()
            Text("14").font(.caption)
        }
        let plain = NSHostingView(rootView: row.frame(width: 220))
        let target = NSHostingView(rootView: row.modifier(FontMembershipDrop { _ in }).frame(width: 220))
        let plainSize = plain.fittingSize, targetSize = target.fittingSize
        precondition(abs(plainSize.height - targetSize.height) < 0.5, "row height changed: \(plainSize) vs \(targetSize)")
        let ids = [UUID(), UUID()]
        precondition(FontMembershipDrag.decode(FontMembershipDrag.encode(ids)!) == ids)
        precondition(FontMembershipDrag.decode(Data("bad payload".utf8)) == nil)
        print("PASS native hosting layout: normal=\(plainSize.height), drop row=\(targetSize.height); drag ID round-trip")
    }
}
