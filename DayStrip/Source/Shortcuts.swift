import SwiftUI

/// G：日付を入力して移動する欄
struct GoToForm: View {
    @ObservedObject var store: CalendarStore
    @FocusState private var focused: Bool
    var body: some View {
        let text = store.jump ?? "", day = DateEntry.parse(text, near: store.now, month: store.month, store.calendar)
        VStack(alignment: .leading, spacing: 10) {
            Text(L("goto.title")).font(.system(size: 13, weight: .semibold))
            TextField(L("goto.hint"), text: Binding(get: { store.jump ?? "" }, set: { if store.jump != nil { store.jump = $0 } })).textFieldStyle(.plain).font(.system(size: 14)).focused($focused)
                .onSubmit { store.goToEntry() }.accessibilityLabel(L("goto.title")).accessibilityHint(L("goto.hint"))
                .padding(.horizontal, 9).padding(.vertical, 7).background(.ink.opacity(0.12), in: RoundedRectangle(cornerRadius: 7))
            HStack(spacing: 10) {
                // 年を省いたときに、どの年になるかを先に見せる
                Text(day?.formatted(.dateTime.year().month().day().weekday(.abbreviated)) ?? (text.isEmpty ? "" : L("goto.invalid"))).font(.system(size: 11))
                    .foregroundStyle(day == nil && !text.isEmpty ? AnyShapeStyle(.orange) : AnyShapeStyle(.ink.opacity(0.8))).lineLimit(1)
                Spacer(minLength: 0)
                Button(L("new.cancel")) { store.cancelJump() }
                Button(L("goto.go")) { store.goToEntry() }.disabled(day == nil)
            }
        }
        .padding(16).frame(width: 360).modifier(Floating())
        .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { focused = true } }
        .accessibilityElement(children: .contain).accessibilityLabel(L("goto.title"))
    }
}

/// ?：ショートカットの一覧。どのキーか、クリックで閉じる
struct ShortcutList: View {
    let close: () -> Void
    private var items: [(keys: String, text: String)] { [
        ("N　J", L("keys.next")), ("P　K", L("keys.previous")), ("T", L("keys.today")), ("G", L("goto.title")), ("C", L("new.title")), ("E", L("keys.edit")), ("Delete", L("keys.delete")),
        ("⌘S", L("keys.save")), ("Z　⌘Z", L("keys.undo")), ("R", L("keys.reload")), ("S　⌘,", L("keys.settings")), ("⌘B ⌘D ⌘T", L("keys.backdrop")), ("?", L("keys.title")), ("Esc", L("keys.close")),
    ] }
    var body: some View {
        let half = (items.count + 1) / 2
        VStack(alignment: .leading, spacing: 8) {
            Text(L("keys.title")).font(.system(size: 13, weight: .semibold))
            HStack(alignment: .top, spacing: 24) { column(items.prefix(half)); column(items.dropFirst(half)) }
        }
        .padding(.horizontal, 16).padding(.vertical, 12).modifier(Floating()).onTapGesture(perform: close)
        .accessibilityElement(children: .contain).accessibilityLabel(L("keys.title")).accessibilityAction(.escape, close)
    }
    private func column(_ items: ArraySlice<(keys: String, text: String)>) -> some View {
        Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 4) {
            ForEach(Array(items), id: \.keys) { item in
                GridRow {
                    Text(item.keys).font(.system(size: 11, weight: .semibold)).foregroundStyle(mustardText)
                    Text(item.text).font(.system(size: 11.5))
                }.accessibilityElement(children: .combine)
            }
        }.fixedSize()
    }
}

private struct Floating: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background { RoundedRectangle(cornerRadius: 14, style: .continuous).fill(formFill).shadow(color: .black.opacity(0.4), radius: 14) }
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.ink.opacity(0.25), lineWidth: 1))
            .contentShape(Rectangle())
    }
}
