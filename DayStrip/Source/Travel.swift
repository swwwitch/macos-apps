import SwiftUI
import MapKit

/// 予定に間に合う出発時刻（予定のあとなら、着く時刻）を、Apple の「マップ」の交通機関の計算で求める。［計算］を押したときだけ通信する
@MainActor final class TravelPlanner: ObservableObject {
    struct Trip: Equatable {
        let from: String, to: String
        /// 同じ名前の駅と取り違えていないか、目で確かめるための市区町村
        let fromArea: String, toArea: String
        let departure: Date, arrival: Date
        let link: URL?
    }
    enum State: Equatable { case idle, busy, failed(String), ready(Trip), added(Trip) }
    @Published var origin = Travel.firstOrigin() { didSet { reset(origin != oldValue) } }
    @Published var destination = "" { didSet { reset(destination != oldValue) } }
    /// 予定のあとの移動か。予定の前は「〓分前に到着」、あとは「〓分後に出発」
    @Published private(set) var isAfter = false
    private static func savedLead(_ isAfter: Bool) -> String { "\(UserDefaults.standard.object(forKey: isAfter ? "travelDelay" : "travelLead") as? Int ?? Travel.defaultLead)" }
    @Published var lead = TravelPlanner.savedLead(false) { didSet { reset(lead != oldValue) } }
    @Published private(set) var state = State.idle
    private var task: Task<Void, Never>?
    var canPlan: Bool { ![origin, destination].contains { $0.trimmingCharacters(in: .whitespaces).isEmpty } && state != .busy }

    /// 入力を変えたら、前の結果は使わない
    func reset(_ changed: Bool = true) { guard changed else { return }; task?.cancel(); task = nil; state = .idle }
    func added(_ trip: Trip) { state = .added(trip) }

    /// 予定の前とあとを切り替える。before・after は、それぞれの向きでの予定の場所
    func setAfter(_ value: Bool, before: String, after: String) {
        guard value != isAfter else { return }
        let places = Travel.swapped(from: origin, to: destination, afterEvent: value, before: before, after: after)
        isAfter = value; origin = places.from; destination = places.to; lead = Self.savedLead(value)
        reset()
    }

    func plan(eventStart: Date, eventEnd: Date) {
        task?.cancel()
        let from = origin.trimmingCharacters(in: .whitespaces), to = destination.trimmingCharacters(in: .whitespaces)
        let minutes = Reminder.typed(lead) ?? Travel.defaultLead, isAfter = isAfter
        let time = isAfter ? eventEnd.addingTimeInterval(Double(minutes) * 60) : eventStart.addingTimeInterval(-Double(minutes) * 60)
        guard time > Date() else { state = .failed(L("travel.past")); return }
        state = .busy
        task = Task { [weak self] in
            let result = await Self.search(from, to, time, isAfter)
            guard !Task.isCancelled, let self else { return }
            state = result
            if case .ready = result { UserDefaults.standard.set(isAfter ? to : from, forKey: "travelOrigin"); UserDefaults.standard.set(minutes, forKey: isAfter ? "travelDelay" : "travelLead") }
        }
    }

    /// time は、着く時刻。leaving なら出る時刻
    private static func search(_ from: String, _ to: String, _ time: Date, _ leaving: Bool) async -> State {
        if CalendarStore.demo { return .ready(Trip(from: from, to: to, fromArea: "見本", toArea: "見本", departure: leaving ? time : time.addingTimeInterval(-32 * 60), arrival: leaving ? time.addingTimeInterval(32 * 60) : time, link: Travel.transitLink(from: from, to: to, arrive: time, isDeparture: leaving))) }
        do {
            // 最寄駅の側を先に決め、予定の場所はその近くを優先して探す
            let (home, venue) = leaving ? (to, from) : (from, to)
            guard let homeItem = try await place(home, near: nil) else { return .failed(LF("travel.notFound", home)) }
            guard let venueItem = try await place(venue, near: homeItem.placemark.coordinate) else { return .failed(LF("travel.notFound", venue)) }
            let (start, goal) = leaving ? (venueItem, homeItem) : (homeItem, venueItem)
            let calendar = Calendar.current, weeks = Travel.weeksBack(time, now: Date())
            func shift(_ date: Date, _ weeks: Int) -> Date { calendar.date(byAdding: .day, value: weeks * 7, to: date) ?? date }
            let target = shift(time, -weeks)
            let request = MKDirections.Request()
            request.source = start; request.destination = goal; request.transportType = .transit
            if leaving { request.departureDate = target } else { request.arrivalDate = target }
            guard let eta = try? await MKDirections(request: request).calculateETA(), leaving ? Travel.isPlausible(departure: eta.expectedDepartureDate, arrival: eta.expectedArrivalDate, leaving: target)
                  : Travel.isPlausible(departure: eta.expectedDepartureDate, arrival: eta.expectedArrivalDate, target: target) else { return .failed(L("travel.noRoute")) }
            // 英語名で返ったときは、入力した名前を使う（乗換案内は日本語の駅名で開く）
            func shown(_ item: MKMapItem, _ typed: String) -> String { item.name.map { Travel.isSameReading($0, typed) ? typed : $0 } ?? typed }
            let names = (shown(start, from), shown(goal, to)), isJapan = start.placemark.isoCountryCode == "JP" && goal.placemark.isoCountryCode == "JP"
            return .ready(Trip(from: names.0, to: names.1, fromArea: start.placemark.locality ?? "", toArea: goal.placemark.locality ?? "",
                               departure: shift(eta.expectedDepartureDate, weeks), arrival: shift(eta.expectedArrivalDate, weeks), link: isJapan ? Travel.transitLink(from: names.0, to: names.1, arrive: time, isDeparture: leaving) : nil))
        } catch { return .failed(L("travel.offline")) }
    }
    /// 駅を先に探し、なければ場所や住所。名前が合わないものは使わない（地図の検索は、関係のない場所も返す）
    private static func place(_ name: String, near: CLLocationCoordinate2D?) async throws -> MKMapItem? {
        for (text, filters, stations) in Travel.searches(for: name) {
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = text
            if filters { request.resultTypes = .pointOfInterest; request.pointOfInterestFilter = MKPointOfInterestFilter(including: [.publicTransport]) }
            if let near { request.region = MKCoordinateRegion(center: near, latitudinalMeters: 100_000, longitudinalMeters: 100_000) }
            do {
                let items = try await MKLocalSearch(request: request).start().mapItems
                if let index = Travel.best(items.map { $0.name ?? "" }, for: name, stations: stations) { return items[index] }
            } catch let error as MKError where error.code == .placemarkNotFound { continue }
        }
        return nil
    }
}

/// 編集欄の中に出す、移動の予定の計算と追加
struct TravelSection: View {
    @ObservedObject var store: CalendarStore
    let start: Date, end: Date
    /// 予定の場所。前の移動の行き先と、あとの移動の出発地（列車の予約では、乗る駅と着く駅で異なる）
    let guess: String, guessAfter: String
    @StateObject private var planner = TravelPlanner()
    @AppStorage(Travel.homeKey) private var savedHome = ""
    private var home: String { savedHome.trimmingCharacters(in: .whitespaces) }
    @FocusState private var focus: Field?
    private enum Field { case origin, destination }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(L("travel.title")).font(.system(size: 12, weight: .semibold))
            Picker(L("travel.title"), selection: Binding(get: { planner.isAfter }, set: { store.commitText?(); planner.setAfter($0, before: guess, after: guessAfter) })) {
                Text(L("travel.before")).tag(false)
                Text(L("travel.after")).tag(true)
            }.pickerStyle(.segmented).labelsHidden().fixedSize()
            HStack(spacing: 6) {
                field(L("travel.from"), $planner.origin).focused($focus, equals: .origin)
                Image(systemName: "arrow.right").font(.system(size: 10)).accessibilityHidden(true)
                field(L("travel.to"), $planner.destination).focused($focus, equals: .destination)
            }
            if home.isEmpty {
                if planner.state == .idle { small(L("travel.homeHint")) }
            } else if !isAdded, (planner.isAfter ? planner.destination : planner.origin).trimmingCharacters(in: .whitespaces) != home {
                Button { if planner.isAfter { planner.destination = home } else { planner.origin = home } } label: { Label(LF(planner.isAfter ? "travel.toHome" : "travel.useHome", home), systemImage: "house.fill") }.controlSize(.small)
            }
            HStack(spacing: 6) {
                TextField(leadLabel, text: $planner.lead, prompt: Text("\(Travel.defaultLead)")).textFieldStyle(.plain).font(.system(size: 13)).monospacedDigit().multilineTextAlignment(.trailing)
                    .padding(.horizontal, 7).frame(width: 46, height: 24).background(.ink.opacity(0.12), in: RoundedRectangle(cornerRadius: 6)).accessibilityLabel(leadLabel)
                Text(leadLabel).font(.system(size: 12)).accessibilityHidden(true)
            }
            switch planner.state {
            case .idle: small(L("travel.privacy"))
            case .busy: HStack(spacing: 6) { ProgressView().controlSize(.small); small(L("travel.busy")) }
            case .failed(let text): Label(text, systemImage: "exclamationmark.triangle.fill").font(.system(size: 11)).foregroundStyle(.orange).fixedSize(horizontal: false, vertical: true)
            case .ready(let trip), .added(let trip): result(trip)
            }
            HStack(spacing: 10) {
                if isAdded { Label(L("travel.added"), systemImage: "checkmark").font(.system(size: 12, weight: .semibold)) }
                Spacer()
                // 追加したあとは、編集欄ごと閉じる。［閉じる］は、元の予定の変更を保存しない
                Button(L(isAdded ? "edit.close" : "new.cancel")) { if isAdded { store.cancelDraft() } else { store.plansTravel = false } }
                switch planner.state {
                case .ready(let trip): Button(L("travel.add")) { if store.addTravel(trip, eventStart: start) { planner.added(trip) } }.keyboardShortcut(.defaultAction)
                case .added:
                    if store.draft?.edit?.lock == nil || store.changesOnlyReminder {
                        Button(L("travel.saveClose")) { store.saveDraft() }.keyboardShortcut(.defaultAction).disabled(store.draft?.canSubmit != true && !store.changesOnlyReminder)
                    }
                default: Button(L("travel.plan")) { store.commitText?(); planner.plan(eventStart: start, eventEnd: end) }.keyboardShortcut(.defaultAction).disabled(!planner.canPlan)
                }
            }
        }
        .padding(12).background(.ink.opacity(0.07), in: RoundedRectangle(cornerRadius: 9)).overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(.ink.opacity(0.25), lineWidth: 1))
        .onAppear {
            planner.destination = guess
            DispatchQueue.main.async { focus = planner.origin.isEmpty ? .origin : .destination }
        }
        .onChange(of: start) { _, _ in planner.reset() }   // 開始の時刻を変えたら、計算し直す
        .onChange(of: end) { _, _ in if planner.isAfter { planner.reset() } }
        .onDisappear { planner.reset() }
    }
    private var leadLabel: String { L(planner.isAfter ? "travel.delay" : "travel.lead") }
    private var isAdded: Bool { if case .added = planner.state { return true }; return false }
    @ViewBuilder private func result(_ trip: TravelPlanner.Trip) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(LF("travel.times", time(trip.departure), time(trip.arrival), Travel.minutes(from: trip.departure, to: trip.arrival))).font(.system(size: 14, weight: .semibold)).monospacedDigit()
            small(name(trip.from, trip.fromArea) + " → " + name(trip.to, trip.toArea))
            if let title = store.travelCalendar?.title { small(LF("travel.calendar", title)) }
            small(L("travel.estimate"))
            if let link = trip.link { Button { NSWorkspace.shared.open(link) } label: { Label(L("travel.route"), systemImage: "tram.fill") }.controlSize(.small).padding(.top, 2) }
        }
    }
    private func name(_ place: String, _ area: String) -> String { area.isEmpty ? place : LF("travel.area", place, area) }
    private func time(_ date: Date) -> String {
        (store.calendar.isDate(date, inSameDayAs: start) ? "" : date.formatted(.dateTime.month(.defaultDigits).day()) + " ") + date.formatted(date: .omitted, time: .shortened)
    }
    private func small(_ text: String) -> some View { Text(text).font(.system(size: 11)).foregroundStyle(.ink.opacity(0.8)).fixedSize(horizontal: false, vertical: true) }
    private func field(_ label: String, _ text: Binding<String>) -> some View {
        TextField(label, text: text).textFieldStyle(.plain).font(.system(size: 13)).padding(.horizontal, 8).frame(height: 26)
            .background(.ink.opacity(0.12), in: RoundedRectangle(cornerRadius: 6)).accessibilityLabel(label)
    }
}
