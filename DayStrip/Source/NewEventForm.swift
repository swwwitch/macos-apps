import SwiftUI

/// 週の表に重ねて出す、予定の追加・編集の欄。保存先はアカウントごとのタグから選ぶ
struct NewEventForm: View {
    @ObservedObject var store: CalendarStore
    @FocusState private var titleFocused: Bool
    @State private var accountsHeight: CGFloat = 0
    @AppStorage("reminderEnabled") private var reminds = false
    @AppStorage("reminderMinutes") private var standardMinutes = Reminder.defaultMinutes

    var body: some View {
        if let draft = store.draft {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Text(isLocked ? L("edit.view") : L(draft.edit == nil ? "new.title" : "edit.title")).font(.system(size: 13, weight: .semibold))
                    Spacer()
                    Text(draft.day, format: .dateTime.weekday(.abbreviated)).font(.system(size: 12)).foregroundStyle(.ink.opacity(0.8))
                    DatePicker(L("new.date"), selection: bind(\.day), displayedComponents: .date).labelsHidden().datePickerStyle(.field).fixedSize().accessibilityLabel(L("new.date")).disabled(isLocked)
                }
                TextField(L("new.name"), text: bind(\.title)).textFieldStyle(.plain).font(.system(size: 14)).focused($titleFocused)
                    .padding(.horizontal, 9).padding(.vertical, 7).background(.ink.opacity(0.12), in: RoundedRectangle(cornerRadius: 7))
                    .accessibilityLabel(L("new.name")).disabled(isLocked)
                HStack(spacing: 8) {
                    if !draft.isAllDay {
                        time(L("new.start"), \.startMinute)
                        Text("–").accessibilityHidden(true)
                        time(L("new.end"), \.endMinute)
                        if draft.endMinute < draft.startMinute { Text(L("new.nextDay")).font(.system(size: 11)).foregroundStyle(mustardText) }
                    }
                    if draft.extraDays > 0, let last = store.calendar.date(byAdding: .day, value: draft.extraDays, to: draft.day) {
                        Text(LF("edit.until", last.formatted(.dateTime.month().day()))).font(.system(size: 11)).foregroundStyle(mustardText)
                    }
                    Spacer(minLength: 0)
                    Button { store.draft?.isAllDay.toggle(); store.draft?.extraDays = 0 } label: { pill(L("new.allDay"), nil, draft.isAllDay) }
                        .buttonStyle(.plain).accessibilityAddTraits(draft.isAllDay ? .isSelected : [])
                }.frame(height: 24).disabled(isLocked)
                if let edit = draft.edit {
                    if !edit.canMove { Text(LF("edit.calendar", edit.calendarName)).font(.system(size: 11)).foregroundStyle(.ink.opacity(0.7)).lineLimit(1) }
                    if let place = store.editing?.location, !place.isEmpty { Text(LF("edit.place", place)).font(.system(size: 11)).foregroundStyle(.ink.opacity(0.7)).lineLimit(2) }
                    if let event = store.editing, event.meeting != nil {
                        Button { store.join(event) } label: { Label(L("join.meeting"), systemImage: "video.fill") }.help(event.meeting?.host ?? "")
                    }
                    if edit.lock == .readOnly { note(L("edit.readOnly")) } else if edit.lock == .invited { note(L("edit.invited")) }
                    else {
                        if edit.isRecurring { note(L("edit.recurring")) }
                        if edit.hasGuests { note(L("edit.guests")) }
                    }
                }
                if !draft.isAllDay { reminder(draft) }
                if draft.edit != nil, !draft.isAllDay, !store.plansTravel, !store.confirmsDelete, store.travelCalendar != nil {
                    Button { store.plansTravel = true } label: { Label(L("travel.open"), systemImage: "tram.fill") }.controlSize(.small)
                }
                if draft.edit?.canMove != false, !store.plansTravel {
                Text(L("new.calendar")).font(.system(size: 11)).foregroundStyle(.ink.opacity(0.7))
                // 中身の高さに合わせ、多いときだけスクロール
                ScrollView {
                    accounts.background(GeometryReader { proxy in Color.clear.onAppear { accountsHeight = proxy.size.height }.onChange(of: proxy.size.height) { _, height in accountsHeight = height } })
                }.frame(height: min(210, max(1, accountsHeight)))
                }
                if let error = store.saveError {
                    Label(error, systemImage: "exclamationmark.triangle.fill").font(.system(size: 11)).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true)
                }
                if store.confirmsDelete {
                    VStack(alignment: .leading, spacing: 9) {
                        Text(L(draft.edit?.isRecurring == true ? "delete.askOnce" : "delete.ask")).font(.system(size: 12, weight: .semibold))
                        Text(L(draft.edit?.hasGuests == true ? "delete.guests" : "delete.note")).font(.system(size: 11)).foregroundStyle(.ink.opacity(0.8)).fixedSize(horizontal: false, vertical: true)
                        HStack(spacing: 10) {
                            Spacer()
                            Button(L("delete.back")) { store.confirmsDelete = false }
                            Button(role: .destructive) { store.deleteEditing() } label: { Text(L("delete.confirm")).foregroundStyle(softRed) }
                        }
                    }.padding(12).background(softRed.opacity(0.14), in: RoundedRectangle(cornerRadius: 9)).overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(softRed.opacity(0.6), lineWidth: 1))
                } else if store.plansTravel, let time = draft.interval(store.calendar) {
                    let location = store.editing?.location, isOnline = store.editing?.meeting != nil
                    TravelSection(store: store, start: time.start, end: time.end, guess: Travel.destination(title: draft.title, location: location, isOnline: isOnline),
                                  guessAfter: Travel.departurePlace(title: draft.title, location: location, isOnline: isOnline))
                } else {
                HStack(spacing: 10) {
                    if draft.edit != nil { Button(L("edit.openApp")) { store.openEditing() } }
                    if draft.edit != nil, !isLocked { Button { store.confirmsDelete = true } label: { Text(L("delete.button")).foregroundStyle(softRed) } }
                    Spacer()
                    let onlyReminder = store.changesOnlyReminder
                    Button(L(isLocked && !onlyReminder ? "edit.close" : "new.cancel")) { store.cancelDraft() }
                    if !isLocked || onlyReminder { Button(L(draft.edit == nil ? "new.add" : "edit.save")) { store.saveDraft() }.keyboardShortcut(.defaultAction).disabled(!draft.canSubmit && !onlyReminder) }
                }.controlSize(.regular).padding(.top, 2)
                }
            }
            .padding(16).frame(width: 420)
            .background { RoundedRectangle(cornerRadius: 14, style: .continuous).fill(formFill).shadow(color: .black.opacity(0.4), radius: 14) }   // 影は地だけに付ける（中のボタンに付けない）
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.ink.opacity(0.25), lineWidth: 1))
            .contentShape(Rectangle())
            .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { if !store.confirmsDelete { titleFocused = true } } }   // Delete で開いたときは、件名を書き換えない
            .accessibilityElement(children: .contain).accessibilityLabel(L(draft.edit == nil ? "new.title" : "edit.title"))
            .id(draft.edit)   // 別の予定に移ったら、入力欄を作り直す
        }
    }
    /// リマインドの分。編集できない予定でも選べる
    @ViewBuilder private func reminder(_ draft: EventDraft) -> some View {
        let standard = Reminder.minutes(standardMinutes)
        TagFlow {
            Text(L("reminder.label")).font(.system(size: 11)).foregroundStyle(.ink.opacity(0.7)).frame(height: 24)
            ReminderField(minutes: bind(\.reminder), standard: standard).disabled(!reminds)
            Text(L("reminder.before")).font(.system(size: 12)).frame(height: 24).padding(.trailing, 6).accessibilityHidden(true)
            if !reminds { Text(L("reminder.off")).font(.system(size: 11)).foregroundStyle(.ink.opacity(0.7)).frame(height: 24) }
            else {
                if let start = draft.interval(store.calendar)?.start, let time = Reminder.time(start: start, own: draft.reminder, standard: standard) {
                    // 前の日になるときだけ、日付も付ける
                    let sameDay = store.calendar.isDate(time, inSameDayAs: start)
                    let text = (sameDay ? "" : time.formatted(.dateTime.month(.defaultDigits).day()) + " ") + time.formatted(date: .omitted, time: .shortened)
                    HStack(spacing: 4) { Image(systemName: "bell").font(.system(size: 10)); Text(text).font(.system(size: 12)).monospacedDigit() }
                        .foregroundStyle(.ink.opacity(0.8)).fixedSize().frame(height: 24).padding(.trailing, 6).help(L("reminder.time"))
                        .accessibilityElement(children: .ignore).accessibilityLabel(L("reminder.time")).accessibilityValue(text)
                }
                HStack(spacing: 6) {
                    if standard > 0 { reminderTag(L("reminder.usual"), nil, draft).help(LF("reminder.standard", standard)) }
                    reminderTag(L("reminder.none"), standard > 0 ? 0 : nil, draft)
                }.fixedSize().frame(height: 24)
            }
        }
        if reminds, draft.edit?.isRecurring == true { note(L("reminder.series")) }
    }
    private func reminderTag(_ title: String, _ value: Int?, _ draft: EventDraft) -> some View {
        Button { store.draft?.reminder = value } label: { pill(title, nil, isChosen(value, draft)) }
            .buttonStyle(.plain).accessibilityLabel(L("reminder.label") + ", " + title).accessibilityAddTraits(isChosen(value, draft) ? .isSelected : [])
    }
    /// 設定が「なし」のときは、決めていない予定も 0 の予定も「なし」
    private func isChosen(_ value: Int?, _ draft: EventDraft) -> Bool { draft.reminder == value || (Reminder.minutes(standardMinutes) == 0 && draft.reminder == 0) }
    private var isLocked: Bool { store.draft?.edit?.lock != nil }
    private func note(_ text: String) -> some View {
        Label(text, systemImage: "info.circle").font(.system(size: 11)).foregroundStyle(.ink.opacity(0.8)).fixedSize(horizontal: false, vertical: true)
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

/// リマインドの分を数字で入力する欄。空欄は設定どおりで、その分を薄く出す
private struct ReminderField: View {
    @Binding var minutes: Int?
    let standard: Int
    @State private var text = ""
    @FocusState private var focused: Bool
    private static func shown(_ minutes: Int?) -> String { minutes.flatMap { $0 > 0 ? "\($0)" : nil } ?? "" }

    var body: some View {
        // 入力の途中では書き直さない（日本語入力の変換を壊さない）。保存の直前の確定にも間に合うよう、onChange でなくここで反映する
        TextField(L("reminder.label"), text: Binding(get: { text }, set: { if $0 != text { text = $0; minutes = Reminder.typed($0) } }),
                  prompt: Text(minutes == 0 || standard == 0 ? "–" : "\(standard)").foregroundStyle(.ink.opacity(0.45)))
            .textFieldStyle(.plain).font(.system(size: 13)).monospacedDigit().multilineTextAlignment(.trailing).focused($focused)
            .padding(.horizontal, 7).frame(width: 46, height: 24).background(.ink.opacity(0.12), in: RoundedRectangle(cornerRadius: 6))
            .accessibilityLabel(L("reminder.label")).accessibilityHint(L("reminder.before")).help(L("reminder.fieldHint"))
            .onAppear { text = Self.shown(minutes) }
            .onChange(of: minutes) { _, new in if !focused || Reminder.typed(text) != new { text = Self.shown(new) } }   // ［設定どおり］［なし］を押したとき
            .onChange(of: focused) { _, isFocused in if !isFocused { text = Self.shown(minutes) } }
    }
}

/// 幅に入るだけ横に並べ、入らなければ折り返す
struct TagFlow: Layout {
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
