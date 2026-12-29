import AppKit
import SwiftUI

@MainActor final class MilestoneStore: ObservableObject {
    static let key = "milestones"
    static let limit = 5
    @Published private(set) var items: [Milestone] = []
    @Published var enabled = UserDefaults.standard.object(forKey: "showsMilestones") as? Bool ?? true { didSet { UserDefaults.standard.set(enabled, forKey: "showsMilestones"); onLayout?() } }
    var onLayout: (() -> Void)?
    private let demo = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)["demoEvents"] != nil

    init() { load() }
    func load() {
        if demo {
            items = [(0, "原稿の締め切り"), (6, "サロンイベントに出演"), (17, "新しい講座の告知を開始"), (45, "とても長い名前のマイルストーンが入ったときに末尾が省略されるかの確認用"), (100, "確定申告"), (120, "6件目"), (-3, "終わったもの")]
                .map { Milestone(id: "\($0.0)", day: Milestone.text(Calendar.current.date(byAdding: .day, value: $0.0, to: Date())!), title: $0.1) }
        } else { items = (UserDefaults.standard.array(forKey: Self.key) as? [[String: String]] ?? []).compactMap(Milestone.init) }
    }
    /// 設定の読み込み・同期のあと
    func reload() { load(); enabled = UserDefaults.standard.object(forKey: "showsMilestones") as? Bool ?? true }

    func upcoming(_ now: Date) -> [Milestone] { Milestone.upcoming(items, now) }
    func add() { items.append(Milestone(id: UUID().uuidString, day: Milestone.text(Date()), title: "")); save() }
    func remove(_ id: String) { items.removeAll { $0.id == id }; save() }
    func update(_ id: String, day: Date? = nil, title: String? = nil) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        if let day { items[index].day = Milestone.text(day) }
        if let title { items[index].title = title }
        save()
    }
    private func save() {
        if !demo { UserDefaults.standard.set(items.map(\.dictionary), forKey: Self.key) }
        onLayout?()
    }
}

struct MilestonesCard: View {
    @ObservedObject var store: MilestoneStore
    @ObservedObject var calendar: CalendarStore     // 日付が変わったら数え直す
    let edit: () -> Void

    var body: some View {
        let all = store.upcoming(calendar.now), shown = all.prefix(MilestoneStore.limit)
        Card {
            HStack(spacing: 6) {
                Text(L("milestones.title"))
                if all.count > shown.count { Text("\(shown.count)/\(all.count)").foregroundStyle(.white.opacity(0.6)).monospacedDigit() }
                Spacer()
                Button(action: edit) { Image(systemName: "plus").font(.system(size: 12)).frame(width: 20, height: 18).contentShape(Rectangle()) }
                    .buttonStyle(.plain).foregroundStyle(.white.opacity(0.8)).help(L("milestones.edit")).accessibilityLabel(L("milestones.edit"))
            }.font(.system(size: 13, weight: .semibold)).frame(height: 18)
            if shown.isEmpty {
                HStack(spacing: 16) {
                    Text(L("milestones.none")).font(.system(size: 12)).foregroundStyle(.white.opacity(0.8))
                    Button(L("milestones.add"), action: edit).controlSize(.small)
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 2) { ForEach(shown) { row($0) } }.padding(.top, 6)
            }
        }
    }
    private func row(_ item: Milestone) -> some View {
        let days = item.days(from: calendar.now) ?? 0
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(days == 0 ? L("calendar.today") : LF("milestones.days", days)).font(.system(size: 14, weight: .bold)).foregroundStyle(days <= 7 ? mustard : .white).frame(width: 58, alignment: .trailing)
            Text(item.date.map { $0.formatted(.dateTime.month(.defaultDigits).day().weekday(.abbreviated)) } ?? "").font(.system(size: 11)).foregroundStyle(.white.opacity(0.7)).frame(width: 62, alignment: .leading)
            Text(item.title.isEmpty ? L("event.untitled") : item.title).font(.system(size: 12)).lineLimit(1)
            Spacer(minLength: 0)
        }
        .monospacedDigit().lineLimit(1).frame(height: 21).help(item.title)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([item.title, days == 0 ? L("calendar.today") : LF("milestones.left", days), item.date?.formatted(.dateTime.month().day()) ?? ""].joined(separator: ", "))
    }
}

struct MilestoneSettings: View {
    @ObservedObject var store: MilestoneStore
    var body: some View {
        SettingsSection(L("milestones.title")) {
            Toggle(L("milestones.show"), isOn: $store.enabled)
            ForEach(store.items) { item in
                HStack(spacing: 10) {
                    DatePicker(L("milestones.date"), selection: Binding(get: { item.date ?? Date() }, set: { store.update(item.id, day: $0) }), displayedComponents: .date).labelsHidden().accessibilityLabel(L("milestones.date"))
                    TextField(L("milestones.name"), text: Binding(get: { item.title }, set: { store.update(item.id, title: $0) })).textFieldStyle(.roundedBorder).accessibilityLabel(L("milestones.name"))
                    Button { store.remove(item.id) } label: { Image(systemName: "trash") }.help(L("milestones.delete")).accessibilityLabel(L("milestones.delete"))
                }
            }
            Button(L("milestones.add")) { store.add() }
            Explanation(L("milestones.hint"))
        }
    }
}
