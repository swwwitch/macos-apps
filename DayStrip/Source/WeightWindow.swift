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
    let cloud = EufyCloud()
    private var removed: [RemovedWeight] = UserDefaults.standard.data(forKey: "removedWeights").flatMap { try? JSONDecoder().decode([RemovedWeight].self, from: $0) } ?? []
    private var receiver: ScaleReceiver?
    private var session = WeighIn()
    private let file: URL? = CalendarStore.demo ? nil
        : FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("DayStrip/weights.json")

    init() {
        guard let file else {
            items = (0..<40).map { index -> WeightRecord in
                let day = Double(index), date = Date().addingTimeInterval((day - 39) * 2 * 86400)
                let kg: Double = 60 + sin(day / 5) + Double(index % 3) * 0.15, fat: Double = 20 + sin(day / 6)
                let body = BodyValues(fat: fat, muscle: 45.2, bmi: 22.1, water: 55.3, bone: 2.9, bmr: 1480, age: 40, visceral: 8)
                return WeightRecord(date: date, kg: kg, body: index % 7 == 0 ? nil : body)
            }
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
        guard !CalendarStore.demo else { return }
        cloud.onRecords = { [weak self] in self?.merge($0) }
        cloud.start()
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
    func discardPending() { if let record = pending { forget([record]) }; pending = nil }
    func remove(_ ids: Set<WeightRecord.ID>) { forget(items.filter { ids.contains($0.id) }); items.removeAll { ids.contains($0.id) }; save() }
    private func forget(_ records: [WeightRecord]) {
        removed += records.map { RemovedWeight(cloud: $0.cloud, date: $0.date, kg: $0.kg) }
        if !CalendarStore.demo { UserDefaults.standard.set(try? JSONEncoder().encode(removed), forKey: "removedWeights") }
    }
    private func merge(_ records: [CloudWeight]) {
        let next = WeightMerge.merged(items, records, removed: removed)
        // 確認待ちのものが自分の記録として届いたら、確かめる必要はない
        if let waiting = pending, records.contains(where: { WeightMerge.isSame(waiting.date, waiting.kg, $0) }) { pending = nil }
        if next != items { items = next; save() }
    }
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
    @ObservedObject var cloud: EufyCloud
    @State private var metric = Metric.weight
    @AppStorage("showsWeightTrend") private var showsTrend = true
    @State private var signsIn = false
    @State private var showsAll = false
    private static let limit = 10
    @State private var days = 90
    @State private var selection = Set<WeightRecord.ID>()
    @State private var confirmsDelete = false
    @State private var day = Date()
    @State private var text = ""
    private var typed: Double? { WeightRecord.parse(text) }
    enum Metric: CaseIterable {
        case weight, fat, muscle, bmi
        var name: String { switch self { case .weight: L("weight.kg"); case .fat: L("weight.fat"); case .muscle: L("weight.muscle"); case .bmi: "BMI" } }
        func value(_ item: WeightRecord) -> Double? { switch self { case .weight: item.kg; case .fat: item.body?.fat; case .muscle: item.body?.muscle; case .bmi: item.body?.bmi } }
    }
    private static func text(_ value: Double?, _ digits: Int = 1, _ unit: String = "") -> String { value.map { $0.formatted(.number.precision(.fractionLength(digits))) + unit } ?? "" }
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
                Divider().padding(.vertical, 8)
                cloudSection
            }.padding(16)
            Divider()
            HStack(spacing: 12) {
                Picker(L("seminar.period"), selection: $days) {
                    Text(L("weight.month")).tag(30); Text(L("weight.quarter")).tag(90); Text(L("weight.year")).tag(365); Text(L("seminar.all")).tag(0)
                }.pickerStyle(.segmented).labelsHidden().fixedSize()
                Picker(L("weight.metric"), selection: $metric) { ForEach(Metric.allCases, id: \.self) { Text($0.name).tag($0) } }.pickerStyle(.segmented).labelsHidden().fixedSize()
                Toggle(L("weight.trend"), isOn: $showsTrend).fixedSize()
                Spacer()
                if let last = store.items.last { Text(LF("weight.latest", Self.kg(last.kg), last.date.formatted(.dateTime.month(.defaultDigits).day().hour().minute()))).monospacedDigit() }
            }.padding(.horizontal, 16).padding(.top, 16)
            chart(shown).frame(minHeight: 280, maxHeight: .infinity).padding(16)
            Divider()
            Table(showsAll ? shown.reversed() : shown.suffix(Self.limit).reversed(), selection: $selection) {
                TableColumn(L("milestones.date")) { Text($0.date.formatted(.dateTime.year().month(.defaultDigits).day().weekday(.abbreviated).hour().minute())).monospacedDigit() }.width(min: 150, ideal: 200)
                TableColumn(L("weight.kg")) { Text(Self.kg($0.kg)).monospacedDigit() }.width(min: 70, ideal: 76)
                TableColumn(L("weight.fat")) { Text(Self.text($0.body?.fat, 1, "%")).monospacedDigit() }.width(min: 56, ideal: 66)
                TableColumn(L("weight.muscle")) { Text(Self.text($0.body?.muscle, 1, " kg")).monospacedDigit() }.width(min: 60, ideal: 66)
                TableColumn("BMI") { Text(Self.text($0.body?.bmi)).monospacedDigit() }.width(min: 40, ideal: 46)
                TableColumn(L("weight.water")) { Text(Self.text($0.body?.water, 1, "%")).monospacedDigit() }.width(min: 50, ideal: 56)
                TableColumn(L("weight.bone")) { Text(Self.text($0.body?.bone, 1, " kg")).monospacedDigit() }.width(min: 50, ideal: 56)
                TableColumn(L("weight.bmr")) { Text(Self.text($0.body?.bmr, 0, " kcal")).monospacedDigit() }.width(min: 70, ideal: 76)
                TableColumn(L("weight.visceral")) { Text(Self.text($0.body?.visceral, 0)).monospacedDigit() }.width(min: 56, ideal: 66)
                TableColumn(L("weight.age")) { Text(Self.text($0.body?.age, 0)).monospacedDigit() }.width(min: 56, ideal: 66)
            }.frame(height: 292).onDeleteCommand { if !selection.isEmpty { confirmsDelete = true } }
            Divider()
            HStack(spacing: 12) {
                DatePicker(L("milestones.date"), selection: $day, in: ...Date()).labelsHidden().fixedSize()
                TextField(L("weight.kg"), text: $text, prompt: Text(verbatim: "60.5")).textFieldStyle(.roundedBorder).frame(width: 70).onSubmit(addTyped).accessibilityLabel(L("weight.kg"))
                Text(verbatim: "kg")
                Button(L("milestones.add"), action: addTyped).disabled(typed == nil)
                Spacer()
                if store.saveFailed { Text(L("outfit.saveFailed")).foregroundStyle(.orange) }
                if shown.count > Self.limit { Toggle(LF("weight.showAll", shown.count), isOn: $showsAll).fixedSize() }
                Button(L("weight.delete"), role: .destructive) { confirmsDelete = true }.disabled(selection.isEmpty)
            }.padding(16)
        }
        .frame(minWidth: 900, minHeight: 860)
        // 見えなくなった記録を、選んだまま削除しない
        .onChange(of: showsAll) { _, _ in selection = [] }.onChange(of: days) { _, _ in selection = [] }
        .sheet(isPresented: $signsIn) { EufySignIn(cloud: cloud) }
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
    /// eufy Life からの取り込み
    @ViewBuilder private var cloudSection: some View {
        HStack(spacing: 12) {
            Text(L("eufy.title"))
            switch cloud.state {
            case .signedOut: Button(L("eufy.signIn")) { signsIn = true }
            case .working: ProgressView().controlSize(.small); Button(L("eufy.signOut")) { cloud.signOut() }
            case .failed(.rejected): Button(L("eufy.signIn")) { signsIn = true }; Button(L("eufy.signOut")) { cloud.signOut() }
            default: Button(L("eufy.sync")) { cloud.sync() }; Button(L("eufy.signOut")) { cloud.signOut() }
            }
        }
        Group {
            switch cloud.state {
            case .signedOut: EmptyView()
            case .working: Text(L("eufy.working")).foregroundStyle(.secondary)
            case .ready(let date): Label(LF("eufy.ready", date.formatted(.dateTime.month(.defaultDigits).day().hour().minute())), systemImage: "checkmark.circle.fill").foregroundStyle(.green)
            case .choosing(let people):
                Text(L("eufy.choose"))
                HStack(spacing: 8) { ForEach(people) { person in Button(LF("weight.latest", Self.text(person.kg, 1, " kg"), person.date.formatted(.dateTime.year().month(.defaultDigits).day()))) { cloud.choose(person.id) } } }
            case .failed(let reason): Text(Self.message(reason)).foregroundStyle(.orange)
            }
        }.font(.system(size: 12))
        Text(L("eufy.hint")).font(.system(size: 11)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
    private static func message(_ reason: EufyCloud.Failure) -> String {
        switch reason { case .rejected: L("eufy.rejected"); case .network: L("eufy.network"); case .server: L("eufy.server"); case .keychain: L("eufy.keychain") }
    }
    @ViewBuilder private func chart(_ all: [WeightRecord]) -> some View {
        let items = all.filter { metric.value($0) != nil }
        if items.isEmpty { Text(L("weight.none")).foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity) }
        else {
            let values = items.compactMap(metric.value)
            let trend = showsTrend ? TrendCurve.points(items.map { ($0.date, metric.value($0) ?? 0) }) : []
            Chart {
                ForEach(items) { item in
                    LineMark(x: .value(L("milestones.date"), item.date), y: .value(metric.name, metric.value(item) ?? 0), series: .value("", "records")).foregroundStyle(.blue.opacity(trend.isEmpty ? 1 : 0.3))
                    PointMark(x: .value(L("milestones.date"), item.date), y: .value(metric.name, metric.value(item) ?? 0)).symbolSize(18).foregroundStyle(.blue.opacity(trend.isEmpty ? 1 : 0.5))
                }
                ForEach(trend) { point in
                    LineMark(x: .value(L("milestones.date"), point.date), y: .value(metric.name, point.value), series: .value("", "trend")).foregroundStyle(.orange).lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round)).accessibilityHidden(true)
                }
            }.chartYScale(domain: (values.min()! - 1)...(values.max()! + 1))
        }
    }
}

private struct EufySignIn: View {
    let cloud: EufyCloud
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    private var isReady: Bool { email.contains("@") && !password.isEmpty }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L("eufy.signInTitle")).font(.headline)
            Text(L("eufy.signInNote")).font(.system(size: 12)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            TextField(L("eufy.email"), text: $email).textContentType(.username)
            SecureField(L("eufy.password"), text: $password).textContentType(.password).onSubmit(signIn)
            HStack(spacing: 12) {
                Spacer()
                Button(L("new.cancel"), role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button(L("eufy.signInButton"), action: signIn).keyboardShortcut(.defaultAction).disabled(!isReady)
            }.padding(.top, 8)
        }.textFieldStyle(.roundedBorder).padding(20).frame(width: 420).onAppear { email = cloud.email ?? "" }
    }
    private func signIn() { guard isReady else { return }; cloud.signIn(email: email, password: password); password = ""; dismiss() }
}
