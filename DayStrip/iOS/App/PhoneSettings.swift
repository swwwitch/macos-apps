import SwiftUI

struct PhoneSettings: View {
    @EnvironmentObject private var weather: WeatherStore
    @EnvironmentObject private var calendar: PhoneCalendar
    @EnvironmentObject private var outfits: OutfitStore
    @Environment(\.dismiss) private var dismiss
    @State private var place = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(L("place.useCurrent"), isOn: Binding(get: { weather.usesCurrentLocation }, set: weather.setUsesCurrentLocation))
                    LabeledContent(L("phone.place"), value: weather.placeName)
                    HStack {
                        TextField(L("place.prompt"), text: $place).onSubmit(search).submitLabel(.search)
                        Button(L("place.set"), action: search).disabled(place.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    switch weather.placeState {
                    case .idle: EmptyView()
                    case .searching, .locating: Text(L("place.searching")).foregroundStyle(.secondary)
                    case .notFound: Text(L("place.notFound")).foregroundStyle(.orange)
                    case .failed: Text(L("place.failed")).foregroundStyle(.orange)
                    case .denied: Text(L("place.denied")).foregroundStyle(.orange); Button(L("phone.openSettings")) { openAppSettings() }
                    }
                } header: { Text(L("tab.weather")) } footer: { Text(L("source.detail") + "\nWeather data by Open-Meteo.com (CC BY 4.0)") }
                Section(L("tab.calendar")) {
                    switch calendar.access {
                    case .granted:
                        ForEach(calendar.sources) { source in
                            Toggle(isOn: Binding(get: { !calendar.hidden.contains(source.id) }, set: { calendar.setHidden(source.id, !$0) })) {
                                HStack(spacing: 12) { Circle().fill(Color(rgb: source.color)).frame(width: 12, height: 12); VStack(alignment: .leading) { Text(source.title); Text(source.account).font(.caption).foregroundStyle(.secondary) } }
                            }
                        }
                    case .unknown: Button(L("phone.allow")) { calendar.requestAccess() }
                    case .denied: Text(L("phone.calendarDenied")).foregroundStyle(.secondary); Button(L("phone.openSettings")) { openAppSettings() }
                    }
                }
                Section {
                    if outfits.sync == .unavailable { Text(L("phone.cloudOff")) } else { OutfitSyncLabel(store: outfits) }
                } header: { Text(L("phone.cloud")) } footer: { Text(L("phone.cloudHint")) }
                Section { LabeledContent(L("phone.version"), value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "") }
            }
            .navigationTitle(L("phone.settings")).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(L("phone.done")) { dismiss() } } }
        }
    }
    private func search() { weather.search(place); place = "" }
}
