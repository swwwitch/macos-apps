import AppKit
import SwiftUI

struct Explanation: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View { Text(text).font(.caption).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true) }
}

struct SettingsView: View {
    let weather: WeatherStore
    let calendar: CalendarStore
    let tasks: TaskStore
    let milestones: MilestoneStore
    let openMilestones: () -> Void
    let reminder: ReminderCenter
    @ObservedObject var launcher: AppLauncherHotkey
    @ObservedObject var doubleTap: ModifierTapMonitor

    var body: some View {
        SettingsTabs(sections: [
            (SettingsUI.launchTitle, AnyView(SettingsSection(SettingsUI.launchTitle) {
                LoginAtLaunchView().fixedSize(horizontal: false, vertical: true)
                MenuBarPresenceView()
                Text(SettingsUI.shortcutTitle).padding(.top, 4)
                Toggle(HotkeyText.enable, isOn: $launcher.enabled)
                HotkeyField(id: AppLauncherHotkey.fieldID, combo: $launcher.combo, allowsClear: true, registered: launcher.registered, isEnabled: launcher.enabled)
                Explanation(L("appHotkeyHint"))
                Toggle(L("doubleTap.title"), isOn: $doubleTap.enabled).padding(.top, 4)
                Picker(L("doubleTap.key"), selection: $doubleTap.tapKey) {
                    ForEach(TapKey.allCases) { Text($0.label).tag($0) }
                }.pickerStyle(.segmented).labelsHidden().fixedSize().padding(.leading, 20).disabled(!doubleTap.enabled)
                Explanation(L("doubleTap.hint"))
            })),
            (SettingsUI.displayTitle, AnyView(DisplaySettings(calendar: calendar, tasks: tasks))),
            (L("tab.weather"), AnyView(WeatherSettings(store: weather))),
            (L("tab.calendar"), AnyView(CalendarSettings(store: calendar, reminder: reminder))),
            (L("milestones.tab"), AnyView(MilestoneSettings(store: milestones, open: openMilestones))),
            (SettingsSync.shared.tabTitle, AnyView(SettingsSharingView())),
            (AboutSection.title, AnyView(AboutView())),
        ])
        .padding(.top, 12)   // タブをタイトルバーの線に付けない
        .frame(minWidth: 700, maxWidth: .infinity, minHeight: 460, maxHeight: .infinity)
    }
}

private struct DisplaySettings: View {
    @ObservedObject var calendar: CalendarStore
    @ObservedObject var tasks: TaskStore
    @AppStorage("hoverOpens") private var hoverOpens = true
    @AppStorage(CompactMode.key) private var compact = CompactMode.range
    @AppStorage(MenuBarClock.key) private var hidesClockDate = true
    @AppStorage("opensFullHeight") private var opensFullHeight = false
    @AppStorage(PanelTheme.key) private var theme = PanelTheme.dark
    @AppStorage(ClearStrip.lightKey) private var clearInLight = true
    @AppStorage(ClearStrip.darkKey) private var clearInDark = true
    @AppStorage(BackdropStyle.key) private var backdrop = BackdropStyle.blur
    @AppStorage(BackdropStyle.opacityKey) private var opacity = BackdropStyle.defaultOpacity
    @AppStorage("hidesFromCapture") private var hidesFromCapture = true
    var body: some View {
        SettingsSection(SettingsUI.displayTitle) {
            Toggle(L("display.hover"), isOn: $hoverOpens)
            Explanation(L("display.hoverHint"))
            Picker(L("display.compact"), selection: $compact) {
                Text(L("compact.modeDate")).tag(CompactMode.date)
                Text(L("compact.modeRange")).tag(CompactMode.range)
                Text(L("compact.modeUntil")).tag(CompactMode.until)
                Text(L("compact.modeTitle")).tag(CompactMode.title)
            }.fixedSize().padding(.top, 4)
            Explanation(L("display.titleHint"))
            Text(L("clear.title")).padding(.top, 4)
            Toggle(L("clear.light"), isOn: $clearInLight).padding(.leading, 20)
            Toggle(L("clear.dark"), isOn: $clearInDark).padding(.leading, 20)
            Explanation(L("clear.hint"))
            Toggle(L("display.clock"), isOn: $hidesClockDate).padding(.top, 4)
            Explanation(L("display.clockHint"))
            Text(L("theme.title")).padding(.top, 4)
            Picker(L("theme.title"), selection: $theme) {
                Text(L("theme.dark")).tag(PanelTheme.dark)
                Text(L("theme.light")).tag(PanelTheme.light)
                Text(L("theme.system")).tag(PanelTheme.system)
            }.pickerStyle(.segmented).labelsHidden().fixedSize()
            Text(L("backdrop.title")).padding(.top, 4)
            Picker(L("backdrop.title"), selection: $backdrop) {
                Text(L("backdrop.blur")).tag(BackdropStyle.blur)
                Text(L("backdrop.black")).tag(BackdropStyle.black)
                Text(L("backdrop.none")).tag(BackdropStyle.none)
            }.pickerStyle(.segmented).labelsHidden().fixedSize()
            if backdrop == .black {
                HStack(spacing: 8) {
                    Text(L("backdrop.opacity"))
                    Slider(value: $opacity, in: 0...100) { isDragging in
                        isDragging ? Backdrop.preview.startPreview(above: NSApp.windows.first { $0.isVisible && $0.title == L("settingsWindow") }) : Backdrop.preview.endPreview()
                    }.frame(width: 200).accessibilityLabel(L("backdrop.opacity"))
                    Stepper(value: $opacity, in: 0...100, step: 1) { Text("\(Int(opacity.rounded()))%").monospacedDigit().frame(width: 40, alignment: .trailing) }
                }
                .onChange(of: opacity) { _, value in Backdrop.preview.updatePreview(value.rounded()); if value != value.rounded() { opacity = value.rounded() } }
                .onDisappear { Backdrop.preview.endPreview() }
            }
            Explanation(L("backdrop.hint"))
            Toggle(L("display.capture"), isOn: $hidesFromCapture).padding(.top, 4)
            Explanation(L("display.captureHint"))
            Toggle(L("display.week"), isOn: $calendar.showsWeek).padding(.top, 4)
            Toggle(L("display.fullHeight"), isOn: $opensFullHeight).disabled(!calendar.showsWeek).padding(.leading, 20)
            Explanation(L("display.fullHeightHint")).padding(.leading, 20)
            Text(L("tasks.title")).padding(.top, 4)
            Picker(L("tasks.title"), selection: $tasks.source) {
                Text("Things").tag(TaskSource.things)
                Text(L("source.reminders")).tag(TaskSource.reminders)
                Text(L("source.none")).tag(TaskSource.none)
            }.pickerStyle(.segmented).labelsHidden().fixedSize()
            if tasks.source == .reminders, !tasks.lists.isEmpty {
                Picker(L("reminders.list"), selection: Binding(get: { tasks.targetList }, set: { tasks.listID = $0 })) {
                    ForEach(tasks.lists) { list in Text("\(list.title)（\(list.account)）").tag(list.id) }
                }.fixedSize()
            }
            if tasks.source == .things { Toggle(L("inbox.setting"), isOn: $tasks.wantsInbox) }
            if tasks.source == .things {
                Toggle(L("things.autoLaunch"), isOn: $tasks.launchesThings).disabled(!tasks.isInstalled)
                Explanation(L("things.autoLaunchHint")).padding(.leading, 20)
            }
            if tasks.source == .things, !tasks.isInstalled { warning(L("display.thingsMissing")) }
            if tasks.source != .none { Explanation(L(tasks.source == .reminders ? "display.remindersHint" : "display.thingsHint")) }
        }
    }
}

private struct WeatherSettings: View {
    @ObservedObject var store: WeatherStore
    @State private var query = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SettingsSection(L("place.title")) {
                Text(LF("place.current", store.placeName))
                HStack {
                    TextField(L("place.prompt"), text: $query).textFieldStyle(.roundedBorder).frame(maxWidth: 260).onSubmit { store.search(query) }.accessibilityLabel(L("place.prompt"))
                    Button(L("place.set")) { store.search(query) }.disabled(query.trimmingCharacters(in: .whitespaces).isEmpty || store.placeState == .searching)
                }
                Toggle(L("place.useCurrent"), isOn: Binding(get: { store.usesCurrentLocation }, set: { store.setUsesCurrentLocation($0) }))
                switch store.placeState {
                case .idle: EmptyView()
                case .searching, .locating: HStack(spacing: 6) { ProgressView().controlSize(.small); Text(L("place.searching")) }
                case .notFound: warning(L("place.notFound"))
                case .failed: warning(L("place.failed"))
                case .denied:
                    warning(L("place.denied"))
                    Button(L("place.openSettings")) { NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices")!) }
                }
            }
            SettingsSection(L("record.title")) {
                Toggle(L("record.enable"), isOn: $store.recordsWeather)
                Explanation(L("record.hint"))
            }
            SettingsSection(L("source.title")) {
                Link("Weather data by Open-Meteo.com (CC BY 4.0)", destination: URL(string: "https://open-meteo.com/")!)
                Explanation(L("source.detail"))
            }
        }
    }
}

private struct CalendarSettings: View {
    @ObservedObject var store: CalendarStore
    let reminder: ReminderCenter
    @AppStorage(Travel.homeKey) private var home = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SettingsSection(L("access.title")) {
                switch store.access {
                case .granted: Label(L("access.granted"), systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                case .unknown:
                    Label(L("access.unknown"), systemImage: "questionmark.circle")
                    Button(L("events.allow")) { store.requestAccess() }
                case .denied: warning(L("events.denied"))
                }
                if store.access != .unknown { Button(L("access.open")) { store.openPrivacySettings() } }
                Explanation(L("access.detail"))
            }
            ReminderSettings(center: reminder)
            SettingsSection(L("travel.section")) {
                HStack(spacing: 8) {
                    Text(L("travel.home"))
                    TextField(L("travel.home"), text: $home, prompt: Text(L("travel.homePrompt"))).textFieldStyle(.roundedBorder).labelsHidden().frame(width: 220).accessibilityLabel(L("travel.home"))
                }
                Explanation(L("travel.homeDetail"))
                HStack(spacing: 8) {
                    Text(L("travel.color"))
                    ColorPicker(L("travel.color"), selection: Binding(get: { Color(rgb: store.travelColor) }, set: { if let color = $0.rgb { store.setColor(Travel.colorKey, color) } }), supportsOpacity: false).labelsHidden()
                    if store.colors[Travel.colorKey] != nil { Button(L("calendars.resetColor")) { store.setColor(Travel.colorKey, nil) }.controlSize(.small).accessibilityLabel(LF("calendars.resetColorOf", L("travel.section"))) }
                }.padding(.top, 4)
                Explanation(L("travel.colorDetail"))
            }
            if store.access == .granted, !store.writableAccounts.isEmpty {
                SettingsSection(L("target.section")) {
                    target("target.travel", $store.travelCalendarID, auto: store.autoCalendar(CalendarNames.travel)?.title ?? L("target.sameEvent"))
                    Explanation(L("target.travelHint"))
                    target("things.calendar", $store.linkCalendarID, auto: store.autoCalendar(CalendarNames.tasks)?.title ?? L("target.last")).padding(.top, 4)
                    Explanation(L("things.calendarHint"))
                }
            }
            SettingsSection(L("week.settings")) {
                Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 10, verticalSpacing: 8) {
                    row("week.startDay", selection: Binding(get: { store.weekStart }, set: { store.setWeekStart($0) })) {
                        Text(LF("week.startSystem", weekday(Calendar.autoupdatingCurrent.firstWeekday))).tag(0)
                        Divider()
                        ForEach(1...7, id: \.self) { Text(weekday($0)).tag($0) }
                    }
                    row("week.startHour", selection: Binding(get: { store.weekHours.lowerBound }, set: { store.setWeekHours($0..<store.weekHours.upperBound) })) {
                        ForEach(0..<store.weekHours.upperBound, id: \.self) { Text(verbatim: "\($0):00").tag($0) }
                    }
                    row("week.endHour", selection: Binding(get: { store.weekHours.upperBound }, set: { store.setWeekHours(store.weekHours.lowerBound..<$0) })) {
                        ForEach((store.weekHours.lowerBound + 1)...24, id: \.self) { Text(verbatim: "\($0):00").tag($0) }
                    }
                }
                Explanation(L("week.settingsHint"))
            }
            if store.access == .granted {
                SettingsSection(L("calendars.title")) {
                    if store.sources.isEmpty { Text(L("calendars.none")).foregroundStyle(.secondary) }
                    ForEach(store.sources) { source in
                        HStack(spacing: 8) {
                            Toggle(isOn: Binding(get: { !store.hidden.contains(source.id) }, set: { store.setShown(source.id, $0) })) {
                                HStack(spacing: 6) {
                                    Text(source.title)
                                    Text(source.account).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer(minLength: 8)
                            if store.colors[source.id] != nil {
                                Button(L("calendars.resetColor")) { store.setColor(source.id, nil) }.controlSize(.small).accessibilityLabel(LF("calendars.resetColorOf", source.title))
                            }
                            ColorPicker(LF("calendars.colorOf", source.title), selection: Binding(get: { Color(rgb: source.color) }, set: { if let color = $0.rgb { store.setColor(source.id, color) } }), supportsOpacity: false)
                                .labelsHidden().help(LF("calendars.colorOf", source.title))
                        }
                    }
                    if !store.sources.isEmpty { Explanation(L("calendars.colorDetail")) }
                }
            }
        }
    }
}

private extension CalendarSettings {
    /// 保存先の選択。「自動」には、いま選ばれるものを添える。選んだカレンダーがなくなったら、自動に戻る
    func target(_ key: String, _ choice: Binding<String?>, auto: String) -> some View {
        let all = store.writableAccounts.flatMap(\.calendars)
        return HStack(spacing: 8) {
            Text(L(key))
            Picker(L(key), selection: Binding(get: { all.contains { $0.id == choice.wrappedValue } ? choice.wrappedValue : nil }, set: { choice.wrappedValue = $0 })) {
                Text(LF("target.auto", auto)).tag(String?.none)
                Divider()
                ForEach(all) { source in Text("\(source.title)（\(source.account)）").tag(String?.some(source.id)) }
            }.labelsHidden().frame(maxWidth: 280, alignment: .leading)   // 長い名前のカレンダーで、設定の幅を広げない
        }
    }
    func weekday(_ number: Int) -> String { Calendar.autoupdatingCurrent.standaloneWeekdaySymbols[number - 1] }
    func row(_ key: String, selection: Binding<Int>, @ViewBuilder options: () -> some View) -> some View {
        GridRow {
            Text(L(key))
            Picker(L(key), selection: selection, content: options).labelsHidden().fixedSize()
        }
    }
}

private func warning(_ text: String) -> some View {
    Label { Text(text) } icon: { Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange) }.fixedSize(horizontal: false, vertical: true)
}
