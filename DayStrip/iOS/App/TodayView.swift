import SwiftUI

/// 天気・今日の服装・今日の予定を1画面で
struct TodayView: View {
    @EnvironmentObject private var outfits: OutfitStore
    @EnvironmentObject private var weather: WeatherStore
    @EnvironmentObject private var calendar: PhoneCalendar
    @State private var showsSettings = false
    @State private var capture: CaptureStart?
    @State private var editing: EditingOutfit?

    var body: some View {
        // 分が変わると、終わった予定と日付を更新する
        TimelineView(.everyMinute) { context in
            NavigationStack {
                List {
                    // 白い雲や月の印が見えるように、ライトでも濃い背景にする
                    Section { WeatherCard().environment(\.colorScheme, .dark).listRowBackground(LinearGradient(colors: [Color(rgb: 0x1F4E79), Color(rgb: 0x33699C)], startPoint: .top, endPoint: .bottom)) }
                    Section(L("phone.todayOutfit")) { outfitRows(context.date) }
                    Section(L("phone.todayEvents")) { eventRows(context.date) }
                }
                .navigationTitle(context.date.formatted(.dateTime.month(.defaultDigits).day().weekday(.abbreviated)))
                .toolbar { Button { showsSettings = true } label: { Label(L("phone.settings"), systemImage: "gearshape") } }
                .refreshable { weather.refresh(); calendar.refresh(); await outfits.syncNow() }
            }
        }
        .sheet(isPresented: $showsSettings) { PhoneSettings() }
        .captureOutfit($capture, editing: $editing)
        .editOutfit($editing)
    }

    @ViewBuilder private func outfitRows(_ now: Date) -> some View {
        ForEach(outfits.items.filter { $0.day == Milestone.text(now) }) { item in
            Button { editing = EditingOutfit(id: item.id) } label: { OutfitLine(item: item, showsDay: false) }.foregroundStyle(.primary)
        }
        CaptureButton { capture = CaptureStart() }
    }
    @ViewBuilder private func eventRows(_ now: Date) -> some View {
        switch calendar.access {
        case .granted:
            if calendar.events.isEmpty { Text(L("phone.noEvents")).foregroundStyle(.secondary) }
            ForEach(calendar.events) { event in
                HStack(alignment: .top, spacing: 12) {
                    RoundedRectangle(cornerRadius: 2).fill(Color(rgb: event.color)).frame(width: 4)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(event.title)
                        HStack(spacing: 8) {
                            Text(event.isAllDay ? L("phone.allDay") : "\(event.start.formatted(date: .omitted, time: .shortened)) – \(event.end.formatted(date: .omitted, time: .shortened))").monospacedDigit()
                            if let place = event.location, !place.isEmpty { Text(place).lineLimit(1) }
                        }.font(.subheadline).foregroundStyle(.secondary)
                    }
                    if let link = event.meeting { Spacer(); Link(destination: link) { Image(systemName: "video") }.accessibilityLabel(L("phone.join")) }
                }.opacity(!event.isAllDay && event.end <= now ? 0.45 : 1).accessibilityElement(children: .combine)
            }
        case .unknown: Text(L("phone.calendarAsk")).foregroundStyle(.secondary); Button(L("phone.allow")) { calendar.requestAccess() }
        case .denied: Text(L("phone.calendarDenied")).foregroundStyle(.secondary); Button(L("phone.openSettings")) { openAppSettings() }
        }
    }
}

struct CaptureButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) { Label(L("phone.capture"), systemImage: "camera.fill").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6) }
            .buttonStyle(.borderedProminent).tint(.mustard).foregroundStyle(.black).listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
    }
}

private struct WeatherCard: View {
    @EnvironmentObject private var store: WeatherStore
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let weather = store.weather {
                HStack(spacing: 16) {
                    Image(systemName: weather.sky.symbol(day: weather.isDay)).symbolRenderingMode(.multicolor).font(.system(size: 44)).accessibilityLabel(weather.sky.name)
                    Text(Weather.degrees(weather.temperature)).font(.system(size: 48, weight: .semibold, design: .rounded)).monospacedDigit()
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(store.placeName).font(.subheadline.bold()).lineLimit(1)
                        Text("\(Weather.degrees(weather.high)) / \(Weather.degrees(weather.low))").monospacedDigit().accessibilityLabel(LF("weather.range", Weather.degrees(weather.high), Weather.degrees(weather.low)))
                        if let rain = weather.rainChance { HStack(spacing: 4) { Image(systemName: "umbrella"); Text("\(rain)%").monospacedDigit() }.accessibilityElement(children: .ignore).accessibilityLabel(LF("weather.rain", "\(rain)%")) }
                    }.font(.subheadline)
                }
                HStack {
                    ForEach(weather.hours) { hour in
                        cell(LF("weather.hour", hour.label), hour.sky, hour.isDay) { Text(Weather.degrees(hour.temperature)) }
                    }
                }
                Divider()
                HStack {
                    ForEach(weather.days) { day in
                        cell(day.date.formatted(Date.FormatStyle(timeZone: TimeZone(identifier: "UTC")!).weekday(.abbreviated)), day.sky, true) { Text(Weather.degrees(day.high)); Text(Weather.degrees(day.low)).foregroundStyle(.secondary) }
                    }
                }
            } else if store.failed {
                Text(L("weather.failed")).foregroundStyle(.secondary)
                Button(L("weather.retry")) { store.refresh() }
            } else { ProgressView().frame(maxWidth: .infinity, minHeight: 120) }
        }.padding(.vertical, 8)
    }
    private func cell(_ title: String, _ sky: Sky, _ isDay: Bool, @ViewBuilder _ values: () -> some View) -> some View {
        VStack(spacing: 4) {
            Text(title).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.7)
            Image(systemName: sky.symbol(day: isDay)).symbolRenderingMode(.multicolor).frame(height: 22).accessibilityLabel(sky.name)
            values()
        }.font(.footnote).monospacedDigit().frame(maxWidth: .infinity).accessibilityElement(children: .combine)
    }
}
