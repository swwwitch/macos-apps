import SwiftUI
import UIKit

@main struct DayStripMobile: App {
    @StateObject private var outfits: OutfitStore
    @StateObject private var weather: WeatherStore
    @StateObject private var calendar = PhoneCalendar()
    @StateObject private var cloud = CloudWatch()
    @Environment(\.scenePhase) private var phase

    init() {
        // 日付ごとの天気の記録は、Mac 版だけで行う
        UserDefaults.standard.register(defaults: ["recordsWeather": false])
        _outfits = StateObject(wrappedValue: OutfitStore()); _weather = StateObject(wrappedValue: WeatherStore())
    }
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(outfits).environmentObject(weather).environmentObject(calendar)
                .onAppear { weather.start(); cloud.start { Task { await outfits.syncNow() } } }
        }
        .onChange(of: phase, initial: true) { _, phase in
            if phase == .active { weather.refreshIfStale(); calendar.refresh(); Task { await outfits.syncNow() } }
            // 閉じる前に、残っている変更を iCloud のフォルダーへ書く
            if phase == .background {
                let task = BackgroundTime()
                Task { await outfits.syncNow(); task.end() }
            }
        }
    }
}

/// 裏に回ったあと、書き終えるまでの時間をもらう
@MainActor private final class BackgroundTime {
    private var id = UIBackgroundTaskIdentifier.invalid
    init() { id = UIApplication.shared.beginBackgroundTask { [weak self] in MainActor.assumeIsolated { self?.end() } } }
    func end() { if id != .invalid { UIApplication.shared.endBackgroundTask(id); id = .invalid } }
}

/// Mac からの変更が iCloud に届いたことを知る
@MainActor final class CloudWatch: ObservableObject {
    private var query: NSMetadataQuery?
    private var soon: Task<Void, Never>?
    func start(_ changed: @escaping @MainActor () -> Void) {
        guard query == nil, !OutfitStore.demo else { return }
        let query = NSMetadataQuery()
        query.searchScopes = [NSMetadataQueryUbiquitousDocumentsScope]
        query.predicate = NSPredicate(format: "%K LIKE '*'", NSMetadataItemFSNameKey)
        for name in [Notification.Name.NSMetadataQueryDidFinishGathering, .NSMetadataQueryDidUpdate] {
            NotificationCenter.default.addObserver(forName: name, object: query, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    // 写真が続けて届くときは、まとめて1回にする
                    self?.soon?.cancel()
                    self?.soon = Task { try? await Task.sleep(for: .seconds(1)); if !Task.isCancelled { changed() } }
                }
            }
        }
        query.start(); self.query = query
    }
}

struct RootView: View {
    @State private var tab = UserDefaults.standard.string(forKey: "demoTab") ?? "today"
    var body: some View {
        TabView(selection: $tab) {
            TodayView().tabItem { Label(L("phone.today"), systemImage: "sun.max") }.tag("today")
            OutfitListView().tabItem { Label(L("phone.outfits"), systemImage: "tshirt") }.tag("outfits")
        }
    }
}

extension Color {
    static let mustard = Color(.sRGB, red: 1, green: 0.79, blue: 0.2)
    init(rgb: UInt32) { self.init(.sRGB, red: Double(rgb >> 16 & 255) / 255, green: Double(rgb >> 8 & 255) / 255, blue: Double(rgb & 255) / 255) }
}
@MainActor func openAppSettings() { if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) } }
