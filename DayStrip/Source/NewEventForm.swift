import SwiftUI

/// 週の表に重ねて出す、予定の追加欄。保存先はアカウントごとのタグから選ぶ
struct NewEventForm: View {
    @ObservedObject var store: CalendarStore
    @FocusState private var titleFocused: Bool
    @State private var accountsHeight: CGFloat = 0

    var body: some View {
        if let draft = store.draft {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Text(L("new.title")).font(.system(size: 13, weight: .semibold))
                    Spacer()
                    Text(draft.day, format: .dateTime.month().day().weekday(.abbreviated)).font(.system(size: 12)).foregroundStyle(.ink.opacity(0.8))
                }
                TextField(L("new.name"), text: bind(\.title)).textFieldStyle(.plain).font(.system(size: 14)).focused($titleFocused)
                    .padding(.horizontal, 9).padding(.vertical, 7).background(.ink.opacity(0.12), in: RoundedRectangle(cornerRadius: 7))
                    .accessibilityLabel(L("new.name"))
                HStack(spacing: 8) {
                    if !draft.isAllDay {
                        time(L("new.start"), \.startMinute)
                        Text("–").accessibilityHidden(true)
                        time(L("new.end"), \.endMinute)
                        if draft.endMinute < draft.startMinute { Text(L("new.nextDay")).font(.system(size: 11)).foregroundStyle(mustardText) }
                    }
                    Spacer(minLength: 0)
                    Button { store.draft?.isAllDay.toggle() } label: { pill(L("new.allDay"), nil, draft.isAllDay) }
                        .buttonStyle(.plain).accessibilityAddTraits(draft.isAllDay ? .isSelected : [])
                }.frame(height: 24)
                Text(L("new.calendar")).font(.system(size: 11)).foregroundStyle(.ink.opacity(0.7))
                // 中身の高さに合わせ、多いときだけスクロール
                ScrollView {
                    accounts.background(GeometryReader { proxy in Color.clear.onAppear { accountsHeight = proxy.size.height }.onChange(of: proxy.size.height) { _, height in accountsHeight = height } })
                }.frame(height: min(210, max(1, accountsHeight)))
                if let error = store.saveError {
                    Label(error, systemImage: "exclamationmark.triangle.fill").font(.system(size: 11)).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: 10) {
                    Spacer()
                    Button(L("new.cancel")) { store.cancelDraft() }
                    Button(L("new.add")) { store.saveDraft() }.keyboardShortcut(.defaultAction).disabled(!draft.canSubmit)
                }.controlSize(.regular).padding(.top, 2)
            }
            .padding(16).frame(width: 390)
            .background { RoundedRectangle(cornerRadius: 14, style: .continuous).fill(formFill).shadow(color: .black.opacity(0.4), radius: 14) }   // 影は地だけに付ける（中のボタンに付けない）
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.ink.opacity(0.25), lineWidth: 1))
            .contentShape(Rectangle())
            .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { titleFocused = true } }
            .accessibilityElement(children: .contain).accessibilityLabel(L("new.title"))
        }
    }

    private var accounts: some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(store.writableAccounts, id: \.name) { account in
                VStack(alignment: .leading, spacing: 5) {
                    Text(account.name).font(.system(size: 11, weight: .medium)).lineLimit(1)
                    TagFlow { ForEach(account.calendars) { tag($0, account.name) } }
                }
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
    private func tag(_ source: CalendarStore.Source, _ account: String) -> some View {
        let chosen = store.draft?.calendarID == source.id
        return Button { store.draft?.calendarID = source.id } label: {
            pill(source.title, Color(rgb: source.color), chosen)
        }.buttonStyle(.plain).accessibilityLabel("\(source.title), \(account)").accessibilityAddTraits(chosen ? .isSelected : [])
    }

    private func pill(_ title: String, _ color: Color?, _ chosen: Bool) -> some View {
        HStack(spacing: 5) {
            if let color { Circle().fill(color).frame(width: 8, height: 8) }
            Text(title).font(.system(size: 11.5, weight: chosen ? .semibold : .regular)).lineLimit(1)
            if chosen { Image(systemName: "checkmark").font(.system(size: 9, weight: .bold)) }
        }
        .padding(.horizontal, 9).padding(.vertical, 5)
        .background(chosen ? (color ?? mustard).opacity(0.4) : .ink.opacity(0.08), in: Capsule())
        .overlay(Capsule().strokeBorder(.ink.opacity(chosen ? 0.8 : 0.25), lineWidth: 1)).contentShape(Capsule())
    }

    private func bind<T>(_ path: WritableKeyPath<EventDraft, T>) -> Binding<T> {
        // 閉じる途中で読まれることがあるので、直前の値を返す
        let last = store.draft![keyPath: path]
        return Binding(get: { store.draft?[keyPath: path] ?? last }, set: { store.draft?[keyPath: path] = $0 })
    }
    private func time(_ label: String, _ path: WritableKeyPath<EventDraft, Int>) -> some View {
        let minutes = bind(path), calendar = store.calendar, base = calendar.startOfDay(for: store.draft?.day ?? Date())
        return DatePicker(label, selection: Binding(
            get: { calendar.date(bySettingHour: minutes.wrappedValue / 60 % 24, minute: minutes.wrappedValue % 60, second: 0, of: base) ?? base },
            set: { minutes.wrappedValue = calendar.component(.hour, from: $0) * 60 + calendar.component(.minute, from: $0) }
        ), displayedComponents: .hourAndMinute).labelsHidden().datePickerStyle(.field).fixedSize().accessibilityLabel(label)
    }
}

/// 幅に入るだけ横に並べ、入らなければ折り返す
private struct TagFlow: Layout {
    var gap: CGFloat = 6
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity, frames = place(width, subviews)
        return CGSize(width: width.isFinite ? width : frames.map(\.maxX).max() ?? 0, height: frames.map(\.maxY).max() ?? 0)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, frame) in zip(subviews, place(bounds.width, subviews)) { view.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: ProposedViewSize(frame.size)) }
    }
    private func place(_ width: CGFloat, _ subviews: Subviews) -> [CGRect] {
        var x: CGFloat = 0, y: CGFloat = 0, line: CGFloat = 0
        return subviews.map { view in
            let ideal = view.sizeThatFits(.unspecified), size = CGSize(width: min(ideal.width, width), height: ideal.height)
            if x > 0, x + size.width > width { x = 0; y += line + gap; line = 0 }
            defer { x += size.width + gap; line = max(line, size.height) }
            return CGRect(origin: CGPoint(x: x, y: y), size: size)
        }
    }
}
