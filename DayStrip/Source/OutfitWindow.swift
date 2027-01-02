import AppKit
import SwiftUI

/// 服装の記録。会った人の名前を含むので、この Mac の中だけに保存し、設定の書き出し・同期には入れない
@MainActor final class OutfitStore: ObservableObject {
    @Published private(set) var items: [Outfit] = []
    @Published var selection: String?
    @Published private(set) var saveFailed = false
    private let file: URL? = CalendarStore.demo ? nil
        : FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("DayStrip/outfits.json")

    init() {
        guard let file else { items = Self.samples; return }
        guard let data = try? Data(contentsOf: file) else { return }
        if let saved = try? JSONDecoder().decode([Outfit].self, from: data) { items = saved; return }
        // 読めないファイルを上書きして消さないよう、別の名前で残す
        try? FileManager.default.moveItem(at: file, to: file.deletingPathExtension().appendingPathExtension("broken-\(Int(Date().timeIntervalSince1970)).json"))
    }
    func add() {
        let item = Outfit(id: UUID().uuidString, day: Milestone.text(Date()))
        items.append(item); selection = item.id; save()
    }
    func remove(_ id: String) { items.removeAll { $0.id == id }; if selection == id { selection = nil }; save() }
    func update(_ id: String, _ change: (inout Outfit) -> Void) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        var item = items[index]
        change(&item)
        if item != items[index] { items[index] = item; save() }
    }
    private func save() {
        guard let file else { return }
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try encoder.encode(items).write(to: file, options: .atomic)
            try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
            saveFailed = false
        } catch { saveFailed = true }
    }
    private static var samples: [Outfit] {
        [(0, "紺のジャケット、白シャツ", "見本 太郎、見本 花子", "打ち合わせ"), (-6, "グレーのセーター", "見本 花子", "ランチ"), (-20, "黒のコート、タートルネック", "見本 太郎", "セミナー"), (-34, "ベージュのカーディガン", "", "買い物")].map { days, wear, people, place in
            var item = Outfit(id: "\(days)", day: Milestone.text(Calendar.current.date(byAdding: .day, value: days, to: Date())!))
            item.wear = wear; item.people = people; item.place = place
            return item
        }
    }
}

/// 左の表で選び、右の欄で編集する
struct OutfitView: View {
    @ObservedObject var store: OutfitStore
    @State private var byPerson = true
    @State private var query = ""
    @State private var order = OutfitRow.order(byPerson: true)
    @State private var row: String?
    @State private var confirmsDelete = false
    private var selected: Outfit? { store.items.first { $0.id == store.selection } }

    var body: some View {
        let rows = OutfitRow.rows(store.items, byPerson: byPerson, query: query, order: order)
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Picker(L("outfit.view"), selection: $byPerson) { Text(L("outfit.byPerson")).tag(true); Text(L("outfit.byDay")).tag(false) }.pickerStyle(.segmented).labelsHidden().fixedSize()
                TextField(L("outfit.search"), text: $query).textFieldStyle(.roundedBorder).frame(maxWidth: 260).accessibilityLabel(L("outfit.search"))
                Spacer()
                // 名前を入れる前の記録も見えるように、日付順で追加する
                Button { query = ""; show(byPerson: false); store.add() } label: { Label(L("milestones.add"), systemImage: "plus") }.keyboardShortcut("n")
            }.padding(12)
            Divider()
            HStack(spacing: 0) {
                table(rows).overlay { if rows.isEmpty { Text(L(store.items.isEmpty ? "outfit.none" : "outfit.noMatch")).foregroundStyle(.secondary) } }
                Divider()
                Group {
                    if let item = selected { OutfitForm(store: store, item: item) { confirmsDelete = true }.id(item.id) }
                    else { Text(L("outfit.select")).foregroundStyle(.secondary).multilineTextAlignment(.center).padding().frame(maxWidth: .infinity, maxHeight: .infinity) }
                }.frame(width: 300)
            }
            Divider()
            Group {
                if store.saveFailed { Text(L("outfit.saveFailed")).foregroundStyle(.orange) }
                else { Text(LF("tasks.count", Set(rows.map(\.item.id)).count)).monospacedDigit().foregroundStyle(.secondary) }
            }.font(.system(size: 12)).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 12).padding(.vertical, 8)
        }
        .frame(minWidth: 900, minHeight: 420)
        .onChange(of: byPerson) { _, new in order = OutfitRow.order(byPerson: new) }
        .confirmationDialog(L("outfit.deleteAsk"), isPresented: $confirmsDelete) {
            Button(L("milestones.delete"), role: .destructive) { if let id = store.selection { store.remove(id) } }
            Button(L("new.cancel"), role: .cancel) {}
        } message: { Text(L("seminar.deleteNote")) }
    }
    private func show(byPerson value: Bool) { byPerson = value; order = OutfitRow.order(byPerson: value) }
    private func table(_ rows: [OutfitRow]) -> some View {
        // 名前を直すと行が入れ替わるので、選んでいる記録のほうを覚えておく
        let selection = Binding<String?>(
            get: { rows.contains { $0.id == row && $0.item.id == store.selection } ? row : rows.first { $0.item.id == store.selection }?.id },
            set: { id in if let found = rows.first(where: { $0.id == id }) { row = id; store.selection = found.item.id } })
        return Table(rows, selection: selection, sortOrder: $order) {
            TableColumn(L("outfit.people"), value: \.person) { Text($0.person.isEmpty ? L("outfit.noPeople") : $0.person).foregroundStyle($0.person.isEmpty ? .secondary : .primary).lineLimit(1).help($0.person) }.width(min: 100, ideal: 150)
            TableColumn(L("milestones.date"), value: \.item.day) { Text($0.item.date?.formatted(.dateTime.year().month(.defaultDigits).day().weekday(.abbreviated)) ?? "").monospacedDigit() }.width(min: 100, ideal: 112)
            TableColumn(L("outfit.wear"), value: \.item.wear) { Text($0.item.wear).lineLimit(1).help($0.item.wear) }.width(min: 140, ideal: 210)
            TableColumn(L("outfit.place"), value: \.item.place) { Text($0.item.place).lineLimit(1).help($0.item.place) }.width(min: 70, ideal: 100)
        }.background(TableHeaderTint())
    }
}

private struct OutfitForm: View {
    @ObservedObject var store: OutfitStore
    let item: Outfit
    let delete: () -> Void
    @FocusState private var wearFocused: Bool

    var body: some View {
        // よく会う人から順に、まだ入れていない人だけ
        let known = Outfit.known(store.items).filter { !item.names.contains($0) }.prefix(12)
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                labeled("milestones.date") {
                    DatePicker(L("milestones.date"), selection: Binding(get: { item.date ?? Date() }, set: { day in store.update(item.id) { $0.day = Milestone.text(day) } }), displayedComponents: .date).labelsHidden().fixedSize()
                }
                labeled("outfit.wear") { TextField(L("outfit.wear"), text: text(\.wear), axis: .vertical).lineLimit(2...5).focused($wearFocused) }
                labeled("outfit.people") {
                    TextField(L("outfit.people"), text: text(\.people), axis: .vertical).lineLimit(1...4)
                    Text(L("outfit.peopleHint")).font(.system(size: 11)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                if !known.isEmpty {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 8, alignment: .leading)], alignment: .leading, spacing: 8) {
                        ForEach(Array(known), id: \.self) { name in
                            Button { store.update(item.id) { $0.addPerson(name) } } label: { Text(name).lineLimit(1) }.controlSize(.small).help(name).accessibilityLabel(LF("outfit.addPerson", name))
                        }
                    }
                }
                labeled("outfit.place") { TextField(L("outfit.place"), text: text(\.place)) }
                Text(L("outfit.privacy")).font(.system(size: 11)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Button(role: .destructive, action: delete) { Label(L("outfit.delete"), systemImage: "trash") }.padding(.top, 8)
            }.textFieldStyle(.roundedBorder).padding(16).frame(maxWidth: .infinity, alignment: .leading)
        }
        .onAppear { if item.wear.isEmpty { DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { wearFocused = true } } }
    }
    private func text(_ path: WritableKeyPath<Outfit, String>) -> Binding<String> {
        Binding(get: { item[keyPath: path] }, set: { value in store.update(item.id) { $0[keyPath: path] = value } })
    }
    private func labeled(_ key: String, @ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 4) { Text(L(key)).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1); content() }.accessibilityElement(children: .contain)
    }
}
