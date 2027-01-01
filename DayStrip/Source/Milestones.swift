import AppKit
import SwiftUI

@MainActor final class MilestoneStore: ObservableObject {
    static let key = "milestones"
    static let limit = 5
    @Published private(set) var items: [Milestone] = []
    @Published var enabled = UserDefaults.standard.object(forKey: "showsMilestones") as? Bool ?? true { didSet { UserDefaults.standard.set(enabled, forKey: "showsMilestones"); onLayout?() } }
    var onLayout: (() -> Void)?
    /// データベースのウインドウで選んでいるもの
    @Published var selection: String?
    /// パネルから開くたびに増える
    @Published private(set) var revealed = 0
    func reveal(_ id: String?) { if let id { selection = id }; revealed += 1 }
    private let demo = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)["demoEvents"] != nil

    init() { load() }
    func load() {
        if demo {
            items = [(0, "原稿の締め切り"), (6, "サロンイベントに出演"), (17, "新しい講座の告知を開始"), (45, "とても長い名前のセミナーが入ったときに末尾が省略されるかの確認用"), (100, "確定申告"), (120, "6件目"), (-3, "終わったもの")]
                .map { Milestone(id: "\($0.0)", day: Milestone.text(Calendar.current.date(byAdding: .day, value: $0.0, to: Date())!), title: $0.1) }
            for (index, region) in [(1, "大阪"), (3, "札幌")] { items[index].start = "13:00"; items[index].end = "17:00"; items[index].minutes = "90"; items[index].region = region; items[index].format = .real; items[index].link = "https://example.com/event"; items[index].archive = index == 1 ? "https://example.com/archive" : ""; items[index].followUp = "https://example.com/follow-up"; items[index].isTravel = true; items[index].travelCount = "\(index)" }
        } else { items = (UserDefaults.standard.array(forKey: Self.key) as? [[String: String]] ?? []).compactMap(Milestone.init) }
    }
    /// 設定の読み込み・同期のあと
    func reload() { load(); enabled = UserDefaults.standard.object(forKey: "showsMilestones") as? Bool ?? true }

    func upcoming(_ now: Date) -> [Milestone] { Milestone.upcoming(items, now) }
    @discardableResult func add() -> String {
        let item = Milestone(id: UUID().uuidString, day: Milestone.text(Date()), title: "")
        items.append(item); selection = item.id; save()
        return item.id
    }
    /// 自動で入れた欄。開いているあいだだけ覚える
    private var filled: [String: Milestone.Part] = [:]
    func complete(_ id: String, edited: Milestone.Part) { update(id) { filled[id] = $0.complete(edited: edited, filled: filled[id]) } }
    func remove(_ id: String) { items.removeAll { $0.id == id }; if selection == id { selection = nil }; save() }
    func update(_ id: String, _ change: (inout Milestone) -> Void) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        var item = items[index]
        change(&item)
        if item != items[index] { items[index] = item; save() }
    }
    private func save() {
        if !demo { UserDefaults.standard.set(items.map(\.dictionary), forKey: Self.key) }
        onLayout?()
    }
}

struct MilestonesCard: View {
    @ObservedObject var store: MilestoneStore
    @ObservedObject var calendar: CalendarStore     // 日付が変わったら数え直す
    /// データベースを開く。項目を渡すと、それを選んだ状態にする
    let edit: (String?) -> Void

    var body: some View {
        let all = store.upcoming(calendar.now), shown = all.prefix(MilestoneStore.limit)
        Card {
            HStack(spacing: 6) {
                Text(L("milestones.title"))
                if all.count > shown.count { Text("\(shown.count)/\(all.count)").foregroundStyle(.ink.opacity(0.6)).monospacedDigit() }
                Spacer()
                Button { edit(nil) } label: { Image(systemName: "tablecells").font(.system(size: 11)).frame(width: 20, height: 18).contentShape(Rectangle()) }
                    .buttonStyle(.plain).foregroundStyle(.ink.opacity(0.8)).help(L("milestones.edit")).accessibilityLabel(L("milestones.edit"))
            }.font(.system(size: 13, weight: .semibold)).frame(height: 18)
            if shown.isEmpty {
                HStack(spacing: 16) {
                    Text(L("milestones.none")).font(.system(size: 12)).foregroundStyle(.ink.opacity(0.8))
                    Button(L("seminar.openList")) { edit(nil) }.controlSize(.small)
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 2) { ForEach(shown) { row($0) } }.padding(.top, 6)
            }
        }
    }
    private func row(_ item: Milestone) -> some View {
        let days = item.days(from: calendar.now) ?? 0
        return Button { edit(item.id) } label: { HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(days == 0 ? L("calendar.today") : LF("milestones.days", days)).font(.system(size: 14, weight: .bold)).foregroundStyle(days <= 7 ? mustardText : .ink).frame(width: 58, alignment: .trailing)
            Text(item.date.map { $0.formatted(.dateTime.month(.defaultDigits).day().weekday(.abbreviated)) } ?? "").font(.system(size: 11)).foregroundStyle(.ink.opacity(0.7)).frame(width: 62, alignment: .leading)
            Text(item.shownTitle).font(.system(size: 12)).lineLimit(1)
            Spacer(minLength: 0)
            if !item.place.isEmpty { Text(item.place).font(.system(size: 11)).foregroundStyle(.ink.opacity(0.7)).frame(maxWidth: 70, alignment: .trailing).fixedSize(horizontal: true, vertical: false) }
            if !item.start.isEmpty { Text(item.start).font(.system(size: 11)).foregroundStyle(.ink.opacity(0.7)).fixedSize() }
        }.contentShape(Rectangle()) }.buttonStyle(.plain)
        .monospacedDigit().lineLimit(1).frame(height: 21).help(item.title)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton).accessibilityAction { edit(item.id) }
        .accessibilityLabel([item.title, item.place, item.start, days == 0 ? L("calendar.today") : LF("milestones.left", days), item.date?.formatted(.dateTime.month().day()) ?? ""].filter { !$0.isEmpty }.joined(separator: ", "))
    }
}

extension Milestone {
    var shownTitle: String { title.isEmpty ? L("event.untitled") : title }
    /// パネルに出す場所。地域がなければ「オンライン」
    var place: String { region.isEmpty && format == .online ? format.name : region }
}
extension Milestone.Format {
    var name: String { self == .online ? L("seminar.online") : self == .real ? L("seminar.real") : "" }
}

struct MilestoneSettings: View {
    @ObservedObject var store: MilestoneStore
    let open: () -> Void
    var body: some View {
        SettingsSection(L("milestones.title")) {
            Toggle(L("milestones.show"), isOn: $store.enabled)
            Explanation(L("milestones.hint"))
            HStack(spacing: 10) {
                Button(L("seminar.manage"), action: open)
                Text(LF("tasks.count", store.items.count)).foregroundStyle(.secondary).monospacedDigit()
            }.padding(.top, 4)
            Explanation(L("seminar.manageHint"))
        }
    }
}
