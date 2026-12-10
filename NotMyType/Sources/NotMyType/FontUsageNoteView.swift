import SwiftUI

struct FontUsageNoteView: View {
    let file: FontFile
    @State private var note: FontUsageNote
    @Environment(\.dismiss) private var dismiss
    init(file: FontFile) {
        self.file = file
        _note = State(initialValue: LibraryStore.shared.data.usageNotes[file.id.uuidString] ?? FontUsageNote())
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L("入手元・ライセンスメモ")).font(.headline)
            Text(file.family).font(.headline)
            Text(file.path).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
            Form {
                TextField(L("入手元"), text: $note.source)
                TextField(L("購入先"), text: $note.purchase)
                TextField(L("入手元URL"), text: $note.sourceURL)
                TextField(L("利用条件URL"), text: $note.licenseURL)
                TextField(L("契約・規約の版"), text: $note.termsVersion)
                Toggle(L("利用条件を確認した日を記録"), isOn: Binding(get: { note.checkedAt != nil }, set: { note.checkedAt = $0 ? Date() : nil }))
                if note.checkedAt != nil {
                    DatePicker(L("確認日"), selection: Binding(get: { note.checkedAt ?? Date() }, set: { note.checkedAt = $0 }), displayedComponents: .date)
                } else { Text(L("未確認")).foregroundStyle(.secondary) }
            }
            Text(L("用途別の条件・メモ"))
            TextEditor(text: $note.usage).frame(minHeight: 100, maxHeight: 200).border(Color.secondary.opacity(0.3))
                .accessibilityLabel(L("用途別の条件・メモ"))
            Text(L("記録は利用許諾を保証しません。未確認の条件は配布元で確認してください。"))
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button(L("キャンセル")) { dismiss() }.keyboardShortcut(.cancelAction)
                Button(L("保存")) {
                    LibraryStore.shared.saveUsageNote(note, for: file.id)
                    dismiss()
                }.keyboardShortcut(.defaultAction)
            }
        }.padding(20).frame(width: 520)
    }
}
