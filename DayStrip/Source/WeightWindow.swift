import AppKit
import Charts
import SwiftUI

/// 体重の記録。この Mac の中だけに保存し、設定の書き出し・同期には入れない
@MainActor final class WeightStore: ObservableObject {
    static let key = "receivesScale"
    @Published private(set) var items: [WeightRecord] = []      // 古い順
    /// ふだんと大きく異なる体重。自分のものか確かめてから記録する
    @Published private(set) var pending: WeightRecord?
    @Published private(set) var state = ScaleReceiver.State.starting
    @Published private(set) var heard: Date?
    @Published private(set) var saveFailed = false
    /// 体重計から自動で記録するか（既定はオフ、Macごと）。オンにすると Bluetooth の許可を求める
    @Published var receives = UserDefaults.standard.bool(forKey: WeightStore.key) { didSet { UserDefaults.standard.set(receives, forKey: Self.key); update() } }
    private var receiver: ScaleReceiver?
    private var session = WeighIn()
    private let file: URL? = CalendarStore.demo ? nil
        : FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("DayStrip/weights.json")

    init() {
        guard let file else {
            items = (0..<40).map { WeightRecord(date: Date().addingTimeInterval(Double($0 - 39) * 2 * 86400), kg: 60 + sin(Double($0) / 5) + Double($0 % 3) * 0.15) }
            return
        }
        guard let data = try? Data(contentsOf: file) else { return }
        if let saved = try? Self.decoder.decode([WeightRecord].self, from: data) { items = saved.sorted { $0.date < $1.date }; return }
        // 読めないファイルを上書きして消さないよう、別の名前で残す
        try? FileManager.default.moveItem(at: file, to: file.deletingPathExtension().appendingPathExtension("broken-\(Int(Date().timeIntervalSince1970)).json"))
    }
    func start() {
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.receiver?.restart() } }
        update()
    }
    private func update() {
        guard !CalendarStore.demo else { return }
        if receives, receiver == nil {
            state = .starting; session = WeighIn()
            receiver = ScaleReceiver(onState: { [weak self] in self?.state = $0 }, onPacket: { [weak self] in self?.receive($0) })
        } else if !receives { receiver?.stop(); receiver = nil }
    }
    private func receive(_ packet: ScalePacket) {
        guard receives else { return }
        let now = Date()
        if now.timeIntervalSince(heard ?? .distantPast) > 1 { heard = now }
        guard let kg = session.handle(packet, at: now, last: pending?.kg ?? items.last?.kg) else { return }
        let record = WeightRecord(date: now, kg: kg)
        if WeighIn.isUsual(kg, last: items.last) { add(record) } else { pending = record }
    }
    func add(_ record: WeightRecord) { items.append(record); items.sort { $0.date < $1.date }; save() }
    func acceptPending() { if let record = pending { pending = nil; add(record) } }
    func discardPending() { pending = nil }
    func remove(_ ids: Set<WeightRecord.ID>) { items.removeAll { ids.contains($0.id) }; save() }
    private static let encoder: JSONEncoder = { let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601; e.outputFormatting = [.prettyPrinted, .sortedKeys]; return e }()
    private static let decoder: JSONDecoder = { let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601; return d }()
    private func save() {
        guard let file else { return }
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Self.encoder.encode(items).write(to: file, options: .atomic)
            try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
            saveFailed = false
        } catch { saveFailed = true }
    }
}

struct WeightView: View {
    @ObservedObject var store: WeightStore
    @State private var days = 90
    @State private var selection = Set<WeightRecord.ID>()
    @State private var confirmsDelete = false
    @State private var day = Date()
    @State private var text = ""
    private var typed: Double? { WeightRecord.parse(text) }
    private static func kg(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(2))) + " kg" }

    var body: some View {
        let shown = days == 0 ? store.items : store.items.filter { $0.date > Date().addingTimeInterval(-Double(days) * 86400) }
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Toggle(L("weight.receive"), isOn: $store.receives)
                status.font(.system(size: 12))
                Text(L("weight.receiveHint")).font(.system(size: 11)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                if let record = store.pending {
                    HStack(spacing: 12) {
                        Text(LF("weight.pending", Self.kg(record.kg)))
                        Button(L("weight.accept")) { store.acceptPending() }
                        Button(L("weight.discard")) { store.discardPending() }
                    }.padding(.top, 8)
                }
            }.padding(16)
            Divider()
            HStack(spacing: 12) {
                Picker(L("seminar.period"), selection: $days) {
                    Text(L("weight.month")).tag(30); Text(L("weight.quarter")).tag(90); Text(L("weight.year")).tag(365); Text(L("seminar.all")).tag(0)
                }.pickerStyle(.segmented).labelsHidden().fixedSize()
                Spacer()
                if let last = store.items.last { Text(LF("weight.latest", Self.kg(last.kg), last.date.formatted(.dateTime.month(.defaultDigits).day().hour().minute()))).monospacedDigit() }
            }.padding(.horizontal, 16).padding(.top, 16)
            chart(shown).frame(height: 200).padding(16)
            Divider()
            Table(shown.reversed(), selection: $selection) {
                TableColumn(L("milestones.date")) { Text($0.date.formatted(.dateTime.year().month(.defaultDigits).day().weekday(.abbreviated).hour().minute())).monospacedDigit() }.width(min: 150, ideal: 200)
                TableColumn(L("weight.kg")) { Text(Self.kg($0.kg)).monospacedDigit() }
            }.frame(minHeight: 140).onDeleteCommand { if !selection.isEmpty { confirmsDelete = true } }
            Divider()
            HStack(spacing: 12) {
                DatePicker(L("milestones.date"), selection: $day, in: ...Date()).labelsHidden().fixedSize()
                TextField(L("weight.kg"), text: $text, prompt: Text(verbatim: "60.5")).textFieldStyle(.roundedBorder).frame(width: 70).onSubmit(addTyped).accessibilityLabel(L("weight.kg"))
                Text(verbatim: "kg")
                Button(L("milestones.add"), action: addTyped).disabled(typed == nil)
                Spacer()
                if store.saveFailed { Text(L("outfit.saveFailed")).foregroundStyle(.orange) }
                Button(L("weight.delete"), role: .destructive) { confirmsDelete = true }.disabled(selection.isEmpty)
            }.padding(16)
        }
        .frame(minWidth: 620, minHeight: 640)
        .confirmationDialog(LF("weight.deleteAsk", selection.count), isPresented: $confirmsDelete) {
            Button(L("milestones.delete"), role: .destructive) { store.remove(selection); selection = [] }
            Button(L("new.cancel"), role: .cancel) {}
        } message: { Text(L("seminar.deleteNote")) }
    }
    private func addTyped() { if let kg = typed { store.add(WeightRecord(date: day, kg: kg)); text = ""; day = Date() } }
    @ViewBuilder private var status: some View {
        if store.receives {
            switch store.state {
            case .starting: Text(L("weight.starting")).foregroundStyle(.secondary)
            case .listening:
                if let heard = store.heard { Label(LF("weight.heard", heard.formatted(.dateTime.month(.defaultDigits).day().hour().minute())), systemImage: "checkmark.circle.fill").foregroundStyle(.green) }
                else { Text(L("weight.listening")) }
            case .off: Text(L("weight.off")).foregroundStyle(.orange)
            case .unsupported: Text(L("weight.unsupported")).foregroundStyle(.orange)
            case .denied:
                HStack(spacing: 12) {
                    Text(L("weight.denied")).foregroundStyle(.orange)
                    Button(L("place.openSettings")) { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Bluetooth")!) }
                }
            }
        }
    }
    @ViewBuilder private func chart(_ items: [WeightRecord]) -> some View {
        if items.isEmpty { Text(L("weight.none")).foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity) }
        else {
            let values = items.map(\.kg)
            Chart(items) { item in
                LineMark(x: .value(L("milestones.date"), item.date), y: .value(L("weight.kg"), item.kg))
                PointMark(x: .value(L("milestones.date"), item.date), y: .value(L("weight.kg"), item.kg)).symbolSize(18)
            }.chartYScale(domain: (values.min()! - 1)...(values.max()! + 1))
        }
    }
}
