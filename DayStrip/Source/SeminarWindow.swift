import SwiftUI

/// セミナー出演予定のデータベース。左の表で選び、右の欄で編集する
struct SeminarView: View {
    @ObservedObject var store: MilestoneStore
    enum Period: Hashable { case coming, past, all }
    @State private var period = Period.coming
    @State private var year: Int?
    @State private var order = [KeyPathComparator(\Milestone.day)]
    @State private var confirmsDelete = false
    /// 追加した直後に、日付を直しても見えなくならないように残しておくもの
    @State private var kept: String?

    private var years: [Int] { Set(store.items.compactMap(\.year)).sorted(by: >) }
    private var shown: [Milestone] {
        let now = Date()
        return store.items.filter { item in
            if item.id == kept { return true }
            if let year, item.year != year { return false }
            let isComing = (item.days(from: now) ?? -1) >= 0
            return period == .all || (period == .coming) == isComing
        }.sorted(using: order)
    }
    private var selected: Milestone? { store.items.first { $0.id == store.selection } }

    var body: some View {
        let items = shown
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Picker(L("seminar.period"), selection: $period) {
                    Text(L("seminar.coming")).tag(Period.coming); Text(L("seminar.past")).tag(Period.past); Text(L("seminar.all")).tag(Period.all)
                }.pickerStyle(.segmented).labelsHidden().fixedSize()
                Picker(L("seminar.year"), selection: $year) {
                    Text(L("seminar.allYears")).tag(Int?.none)
                    ForEach(years, id: \.self) { Text(verbatim: "\($0)").tag(Int?.some($0)) }
                }.labelsHidden().fixedSize()
                Spacer()
                Button { period = .all; year = nil; kept = store.add() } label: { Label(L("milestones.add"), systemImage: "plus") }.keyboardShortcut("n")
            }.padding(12)
            Divider()
            HStack(spacing: 0) {
                table(items).overlay { if items.isEmpty { Text(L("milestones.none")).foregroundStyle(.secondary) } }
                Divider()
                Group {
                    if let item = selected { SeminarForm(store: store, item: item) { confirmsDelete = true }.id(item.id) }
                    else { Text(L("seminar.select")).foregroundStyle(.secondary).multilineTextAlignment(.center).padding().frame(maxWidth: .infinity, maxHeight: .infinity) }
                }.frame(width: 300)
            }
            Divider()
            let targets = items.filter(\.isTravel)
            Text(LF("seminar.summary", items.count, targets.count, targets.reduce(0) { $0 + $1.travelTotal })).font(.system(size: 12)).monospacedDigit().foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 12).padding(.vertical, 8)
        }
        .frame(minWidth: 1228, minHeight: 440)
        .onChange(of: period) { _, _ in kept = nil }.onChange(of: year) { _, _ in kept = nil }
        // パネルから開いた項目が、絞り込みで隠れないようにする
        .onChange(of: store.revealed) { _, _ in reveal() }.onAppear(perform: reveal)
        .confirmationDialog(LF("seminar.deleteAsk", selected?.shownTitle ?? ""), isPresented: $confirmsDelete) {
            Button(L("milestones.delete"), role: .destructive) { if let id = store.selection { store.remove(id) } }
            Button(L("new.cancel"), role: .cancel) {}
        } message: { Text(L("seminar.deleteNote")) }
    }
    private func reveal() {
        guard let id = store.selection, !shown.contains(where: { $0.id == id }) else { return }
        period = .all; year = nil
    }
    private func table(_ items: [Milestone]) -> some View {
        Table(items, selection: $store.selection, sortOrder: $order) {
            TableColumn(L("milestones.date"), value: \.day) { item in Text(item.date?.formatted(.dateTime.year().month(.defaultDigits).day().weekday(.abbreviated)) ?? "").monospacedDigit() }.width(min: 100, ideal: 108)
            TableColumn(L("new.start"), value: \.start) { Text($0.start).monospacedDigit() }.width(44)
            TableColumn(L("new.end"), value: \.end) { Text($0.end).monospacedDigit() }.width(44)
            TableColumn(L("seminar.main"), value: \.mainMinutes) { Text($0.minutes.isEmpty ? "" : LF("compact.minutes", $0.mainMinutes)).monospacedDigit() }.width(56)
            TableColumn(L("milestones.name"), value: \.title) { Text($0.shownTitle).foregroundStyle($0.title.isEmpty ? .secondary : .primary).lineLimit(1).help($0.title) }.width(min: 130, ideal: 150)
            TableColumn(L("seminar.format"), value: \.format.rawValue) { Text($0.format.name).lineLimit(1) }.width(min: 56, ideal: 66)
            TableColumn(L("seminar.region"), value: \.region) { Text($0.region).lineLimit(1) }.width(min: 50, ideal: 76)
            TableColumn(L("seminar.links"), value: \.link) { item in
                // ないものの場所も空けて、行ごとに位置をそろえる
                HStack(spacing: 8) { ForEach(SeminarPage.allCases, id: \.self) { page in
                    ZStack {
                        Color.clear
                        if let url = Milestone.url(item[keyPath: page.path]) { Link(destination: url) { Image(systemName: page.symbol) }.help(page.name + "\n" + item[keyPath: page.path]).accessibilityLabel(page.openLabel + ", " + item.shownTitle) }
                    }.frame(width: 18)
                } }
            }.width(74)
            TableColumn(L("seminar.travel"), value: \.travelOrder) { item in
                if item.isTravel { Image(systemName: "checkmark").accessibilityLabel(L("seminar.travel")) }
            }.width(70)
            TableColumn(L("seminar.count"), value: \.travelTotal) { Text($0.isTravel ? "\($0.travelTotal)" : "").monospacedDigit() }.width(70)
        }.background(TableHeaderTint())
    }
}

/// 予定ごとに記録できるページ
private enum SeminarPage: CaseIterable {
    case event, archive, followUp
    var path: WritableKeyPath<Milestone, String> { switch self { case .event: \.link; case .archive: \.archive; case .followUp: \.followUp } }
    var key: String { switch self { case .event: "seminar.link"; case .archive: "seminar.archive"; case .followUp: "seminar.followUp" } }
    var name: String { switch self { case .event: L("seminar.link"); case .archive: L("seminar.archive"); case .followUp: L("seminar.followUp") } }
    var openLabel: String { switch self { case .event: L("seminar.open"); case .archive: L("seminar.openArchive"); case .followUp: L("seminar.openFollowUp") } }
    var symbol: String { switch self { case .event: "megaphone"; case .archive: "play.rectangle"; case .followUp: "doc.text" } }
}

private struct SeminarForm: View {
    @ObservedObject var store: MilestoneStore
    let item: Milestone
    let delete: () -> Void
    @FocusState private var titleFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                labeled("milestones.name") { TextField(L("milestones.name"), text: text(\.title), axis: .vertical).lineLimit(1...3).focused($titleFocused) }
                labeled("milestones.date") {
                    DatePicker(L("milestones.date"), selection: Binding(get: { item.date ?? Date() }, set: { day in store.update(item.id) { $0.day = Milestone.text(day) } }), displayedComponents: .date).labelsHidden().fixedSize()
                }
                HStack(alignment: .top, spacing: 12) {
                    labeled("new.start") { ParsedField(label: L("new.start"), prompt: "13:00", value: text(\.start), parse: Milestone.time) { store.complete(item.id, edited: .start) } }
                    labeled("new.end") { ParsedField(label: L("new.end"), prompt: "17:00", value: text(\.end), parse: Milestone.time) { store.complete(item.id, edited: .end) } }
                    labeled("seminar.mainMinutes") { ParsedField(label: L("seminar.mainMinutes"), prompt: "90", value: text(\.minutes), parse: Milestone.number) { store.complete(item.id, edited: .minutes) } }
                }
                labeled("seminar.format") {
                    Picker(L("seminar.format"), selection: Binding(get: { item.format }, set: { format in store.update(item.id) { $0.format = format } })) {
                        ForEach([Milestone.Format.online, .real], id: \.self) { Text($0.name).tag($0) }
                    }.pickerStyle(.radioGroup).horizontalRadioGroupLayout().labelsHidden()
                }
                labeled("seminar.region") { TextField(L("seminar.region"), text: text(\.region)) }
                ForEach(SeminarPage.allCases, id: \.self) { page in
                    let value = item[keyPath: page.path]
                    labeled(page.key) {
                        TextField(page.name, text: text(page.path), prompt: Text(verbatim: "https://"))
                        if let url = Milestone.url(value) { Link(destination: url) { Label(page.openLabel, systemImage: page.symbol) }.font(.system(size: 12)) }
                        else if !value.isEmpty { Text(L("seminar.badLink")).font(.system(size: 11)).foregroundStyle(.orange) }
                    }
                }
                Toggle(L("seminar.travel"), isOn: Binding(get: { item.isTravel }, set: { on in store.update(item.id) { $0.isTravel = on; if on, $0.travelCount.isEmpty { $0.travelCount = "1" } } })).padding(.top, 4)
                if item.isTravel { labeled("seminar.count") { ParsedField(label: L("seminar.count"), prompt: "1", value: text(\.travelCount), parse: Milestone.number).frame(width: 70) } }
                Text(L("seminar.blank")).font(.system(size: 11)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Button(role: .destructive, action: delete) { Label(L("seminar.delete"), systemImage: "trash") }.padding(.top, 8)
            }.textFieldStyle(.roundedBorder).padding(16).frame(maxWidth: .infinity, alignment: .leading)
        }
        .onAppear { if item.title.isEmpty { DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { titleFocused = true } } }
    }
    private func text(_ path: WritableKeyPath<Milestone, String>) -> Binding<String> {
        Binding(get: { item[keyPath: path] }, set: { value in store.update(item.id) { $0[keyPath: path] = value } })
    }
    private func labeled(_ key: String, @ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 4) { Text(L(key)).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1); content() }.accessibilityElement(children: .contain)
    }
}

/// 読み取れた値だけを保存する入力欄。入力の途中では書き直さず、欄を離れたときに整える
private struct ParsedField: View {
    let label: String, prompt: String
    @Binding var value: String
    let parse: (String) -> String?
    /// 値を変えて、欄を離れたか Return を押したとき。入力の途中では呼ばない
    var onCommit: () -> Void = {}
    @State private var text = ""
    @State private var committed = ""
    @FocusState private var focused: Bool
    var body: some View {
        TextField(label, text: Binding(get: { text }, set: { text = $0; if let found = parse($0), found != value { value = found } }), prompt: Text(verbatim: prompt))
            .monospacedDigit().focused($focused).foregroundStyle(parse(text) == nil ? .orange : .primary).accessibilityLabel(label)
            .onAppear { text = value; committed = value }
            // 欄にいるあいだに、ほかの欄から計算した値が入ったときも表示する。自分で入力した値なら書き直さない
            .onChange(of: value) { _, new in
                guard !focused || parse(text) != new else { return }
                text = new; committed = new
                // 続けて打てば置き換わるように、全体を選んでおく
                if focused { DispatchQueue.main.async { (NSApp.keyWindow?.firstResponder as? NSText)?.selectAll(nil) } }
            }
            .onChange(of: focused) { _, isFocused in if !isFocused { commit(); text = value } }
            .onSubmit { commit(); text = value }
            // 欄を離れずに、ほかの予定を選ぶか、ウインドウを閉じたとき
            .onDisappear(perform: commit)
            .onReceive(NotificationCenter.default.publisher(for: NSWindow.willCloseNotification)) { _ in commit() }
    }
    private func commit() {
        guard value != committed else { return }
        committed = value; onCommit()
    }
}

/// 表の見出し行の地を少し濃くする。SwiftUI の Table には見出しの色の指定がないので、AppKit の見出しに薄い色を重ねる
struct TableHeaderTint: NSViewRepresentable {
    func makeNSView(context: Context) -> Finder { Finder() }
    func updateNSView(_ view: Finder, context: Context) { view.schedule() }

    final class Finder: NSView {
        override func viewDidMoveToWindow() { super.viewDidMoveToWindow(); schedule() }
        func schedule() { DispatchQueue.main.async { [weak self] in self?.apply() } }
        private func apply() {
            guard let root = window?.contentView, let header = Self.table(in: root)?.headerView,
                  !header.subviews.contains(where: { $0 is Tint }) else { return }
            let tint = Tint(frame: header.bounds); tint.autoresizingMask = [.width, .height]
            header.addSubview(tint)
        }
        private static func table(in view: NSView) -> NSTableView? {
            if let table = view as? NSTableView, table.headerView != nil { return table }
            for child in view.subviews { if let found = table(in: child) { return found } }
            return nil
        }
    }
    final class Tint: NSView {
        override func draw(_ dirtyRect: NSRect) { NSColor.labelColor.withAlphaComponent(0.09).setFill(); dirtyRect.fill() }
        /// 並べ替えのクリックと列幅のドラッグは、下の見出しにそのまま渡す
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
}
