#if os(macOS)
import AppKit
#endif
import CoreLocation

/// 天気の取得（Open-Meteo）と、場所の指定
@MainActor final class WeatherStore: NSObject, ObservableObject, CLLocationManagerDelegate {
    enum PlaceState: Equatable { case idle, searching, notFound, failed, denied, locating }
    @Published private(set) var weather: Weather?
    @Published private(set) var failed = false
    /// 過ぎた日の天気。日付ごと
    @Published private(set) var log: [String: WeatherRecord] = [:]
    @Published private(set) var placeName: String
    @Published private(set) var usesCurrentLocation: Bool
    @Published private(set) var placeState = PlaceState.idle

    private let defaults = UserDefaults.standard
    private let geocoder = CLGeocoder()
    private lazy var manager: CLLocationManager = { let m = CLLocationManager(); m.delegate = self; m.desiredAccuracy = kCLLocationAccuracyKilometer; return m }()
    private var timer: Timer?
    private var fetching: Task<Void, Never>?
    private var latitude: Double { defaults.double(forKey: "placeLatitude") }
    private var longitude: Double { defaults.double(forKey: "placeLongitude") }

    static let interval: TimeInterval = 30 * 60, retry: TimeInterval = 5 * 60, expiry: TimeInterval = 3 * 3600

    override init() {
        // 初期値は東京。現在地は、設定で選んだときだけ使う
        defaults.register(defaults: ["placeLatitude": 35.69, "placeLongitude": 139.69])
        placeName = defaults.string(forKey: "placeName") ?? L("weather.tokyo")
        usesCurrentLocation = defaults.bool(forKey: "usesCurrentLocation")
        super.init()
        loadLog()
    }

    func start() {
        #if os(macOS)
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            // 復帰の直後はネットワークがまだつながっていないことがある
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) { MainActor.assumeIsolated { self?.refresh() } }
        }
        #endif
        // 日付が変わったら「今日」からの7日間に取り直す
        NotificationCenter.default.addObserver(forName: .NSCalendarDayChanged, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.refresh() } }
        refresh()
    }

    func refresh() {
        if usesCurrentLocation { locate() }
        fetch()
    }
    func refreshIfStale() {
        if Date().timeIntervalSince(weather?.fetched ?? .distantPast) > Self.interval { fetch() }
    }

    private func fetch() {
        fetching?.cancel()
        let url = Weather.url(latitude: latitude, longitude: longitude)
        fetching = Task {
            do {
                let (data, response) = try await URLSession.shared.data(for: URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20))
                guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
                let result = try Weather.parse(data)
                guard !Task.isCancelled else { return }
                weather = result; failed = false
                record(result)
                schedule(Self.interval)
            } catch {
                guard !Task.isCancelled else { return }
                failed = true
                // 古い天気を、いまの天気のように見せ続けない
                if let old = weather, Date().timeIntervalSince(old.fetched) > Self.expiry { weather = nil }
                schedule(Self.retry)
            }
        }
    }
    private func schedule(_ delay: TimeInterval) {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in MainActor.assumeIsolated { self?.refresh() } }
        timer?.tolerance = delay / 10
    }

    // MARK: 記録

    /// 天気を日付ごとに記録するか（設定、既定はオン、Macごと）。オフにしても、それまでの記録は残して表示する
    @Published var recordsWeather = UserDefaults.standard.object(forKey: "recordsWeather") as? Bool ?? true {
        didSet { defaults.set(recordsWeather, forKey: "recordsWeather"); if recordsWeather, let weather { record(weather) } }
    }
    /// 見本モードでは、読み書きしない
    var logFile: URL? = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)["demoEvents"] != nil ? nil
        : FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("DayStrip/weather-log.json")
    func loadLog() {
        guard let logFile, let data = try? Data(contentsOf: logFile) else { return }
        if let saved = try? JSONDecoder().decode([String: WeatherRecord].self, from: data) { log = saved; return }
        // 読めないファイルを上書きして消さないよう、別の名前で残す
        try? FileManager.default.moveItem(at: logFile, to: logFile.deletingPathExtension().appendingPathExtension("broken-\(Int(Date().timeIntervalSince1970)).json"))
    }
    func record(_ weather: Weather) {
        guard recordsWeather else { return }
        let next = WeatherLog.merged(log, weather, place: placeName, latitude: latitude, longitude: longitude)
        guard next != log else { return }
        log = next
        guard let logFile else { return }
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try? FileManager.default.createDirectory(at: logFile.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? encoder.encode(next).write(to: logFile, options: .atomic)
    }
    /// 週の見出しに出す天気。過ぎた日は記録、今日から先は予報（今日を含む週だけ）
    func sky(on day: Date, now: Date, isThisWeek: Bool, _ calendar: Calendar) -> (sky: Sky, high: Double, low: Double)? {
        if calendar.startOfDay(for: day) < calendar.startOfDay(for: now) {
            return log[Milestone.text(day, calendar.timeZone)].flatMap { record in Sky(rawValue: record.sky).map { ($0, record.high, record.low) } }
        }
        return isThisWeek ? weather?.day(day, calendar).map { ($0.sky, $0.high, $0.low) } : nil
    }

    // MARK: 場所

    private func setPlace(_ name: String, _ coordinate: CLLocationCoordinate2D) {
        let moved = abs(latitude - coordinate.latitude) > 0.01 || abs(longitude - coordinate.longitude) > 0.01
        defaults.set(coordinate.latitude, forKey: "placeLatitude"); defaults.set(coordinate.longitude, forKey: "placeLongitude"); defaults.set(name, forKey: "placeName")
        placeName = name; placeState = .idle
        if moved { weather = nil; fetch() }
    }

    func search(_ text: String) {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        placeState = .searching
        geocoder.cancelGeocode()
        geocoder.geocodeAddressString(query) { [weak self] marks, error in
            MainActor.assumeIsolated {
                guard let self else { return }
                if let mark = marks?.first, let location = mark.location {
                    self.usesCurrentLocation = false; self.defaults.set(false, forKey: "usesCurrentLocation")
                    self.setPlace(Self.name(mark) ?? query, location.coordinate)
                } else if (error as? CLError)?.code == .geocodeCanceled { return }
                else { self.placeState = (error as? CLError)?.code == .network ? .failed : .notFound }
            }
        }
    }
    private static func name(_ mark: CLPlacemark) -> String? { mark.locality ?? mark.administrativeArea ?? mark.name }

    func setUsesCurrentLocation(_ on: Bool) {
        usesCurrentLocation = on; defaults.set(on, forKey: "usesCurrentLocation")
        placeState = .idle
        if on { locate(asking: true) }
    }
    private func locate(asking: Bool = false) {
        switch manager.authorizationStatus {
        case .notDetermined: if asking { placeState = .locating; manager.requestWhenInUseAuthorization() }
        case .denied, .restricted: placeState = .denied
        default: if asking { placeState = .locating }; manager.requestLocation()
        }
    }
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        MainActor.assumeIsolated { if usesCurrentLocation, manager.authorizationStatus != .notDetermined { locate(asking: true) } }
    }
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        MainActor.assumeIsolated {
            guard usesCurrentLocation, let location = locations.last else { return }
            geocoder.cancelGeocode()
            geocoder.reverseGeocodeLocation(location) { [weak self] marks, _ in
                MainActor.assumeIsolated {
                    guard let self, self.usesCurrentLocation else { return }
                    self.setPlace(marks?.first.flatMap(Self.name) ?? L("weather.here"), location.coordinate)
                }
            }
        }
    }
    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        MainActor.assumeIsolated { if usesCurrentLocation { placeState = (error as? CLError)?.code == .denied ? .denied : .failed } }
    }
}
