import AppKit
import SwiftUI


/// 日曜・祝日は赤、土曜は青
func dayTint(_ weekday: Int, _ holiday: Bool) -> Color { holiday || weekday == 1 ? softRed : weekday == 7 ? softBlue : .ink }

struct Actions {
    let settings: () -> Void
    let milestones: (String?) -> Void
    let outfits: () -> Void
    let weights: () -> Void
    let help: () -> Void
    let quit: () -> Void
}

struct StripView: View {
    @ObservedObject var state: StripState
    @ObservedObject var weather: WeatherStore
    @ObservedObject var calendar: CalendarStore
    let tasks: TaskStore
    let inbox: TaskStore
    let milestones: MilestoneStore
    let actions: Actions
    let toggle: () -> Void
    /// 閉じているときの表示の幅と、そのうちノッチの左側の幅
    let measured: (_ width: CGFloat?, _ left: CGFloat?) -> Void
    let resize: ResizeActions
    let widths: WidthActions
    @Environment(\.colorScheme) private var scheme
    @StateObject private var look = SystemLook()
    @AppStorage(ClearStrip.lightKey) private var clearInLight = true
    @AppStorage(ClearStrip.darkKey) private var clearInDark = true
    private var isClear: Bool { look.isDark ? clearInDark : clearInLight }
    /// 閉じているときの文字の色。黒い地と、ダークのメニューバーでは白
    private var compactScheme: ColorScheme { isClear && !look.isDark ? .light : .dark }

    private var size: CGSize { state.isOpen ? state.openSize : CGSize(width: state.compactWidth, height: state.barHeight) }

    var body: some View {
        ZStack(alignment: .top) {
            UnevenRoundedRectangle(bottomLeadingRadius: state.isOpen ? 24 : 10, bottomTrailingRadius: state.isOpen ? 24 : 10, style: .continuous).fill(state.isOpen ? panelFill : isClear ? ClearStrip.fill : .black)
            open.frame(width: state.openSize.width, height: state.openSize.height).opacity(state.isOpen ? 1 : 0).allowsHitTesting(state.isOpen).accessibilityHidden(!state.isOpen)
            CompactView(state: state, weather: weather, calendar: calendar, open: toggle, left: { measured(nil, $0) })
                .foregroundStyle(compactScheme == .dark ? .white : .black).environment(\.colorScheme, compactScheme)
                .fixedSize()
                .background(GeometryReader { proxy in Color.clear.onAppear { measured(proxy.size.width, nil) }.onChange(of: proxy.size.width) { _, width in measured(width, nil) } })
                .opacity(state.isOpen ? 0 : 1).allowsHitTesting(!state.isOpen).accessibilityHidden(state.isOpen)
        }
        .frame(width: size.width, height: size.height, alignment: .top)
        .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: state.isOpen ? 24 : 10, bottomTrailingRadius: state.isOpen ? 24 : 10, style: .continuous))
        .overlay {
            // 上端は画面の端なので、線を画面の外に逃がす
            UnevenRoundedRectangle(bottomLeadingRadius: 24, bottomTrailingRadius: 24, style: .continuous).strokeBorder(panelEdge, lineWidth: 1).padding(.top, -2)
                .opacity(state.isOpen ? 1 : 0).allowsHitTesting(false).accessibilityHidden(true)
        }
        .offset(x: state.isOpen ? 0 : state.compactShift)   // 左右の幅が違っても、間をノッチに合わせる
        .contextMenu {
            Button(L("settings"), action: actions.settings)
            Button(L("help"), action: actions.help)
            Divider()
            Button(L("quit"), action: actions.quit)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .foregroundStyle(.ink)
    }

    /// 今日のタスク、インボックス、セミナー出演予定
    private var bottom: some View {
        let all = state.bottomWidths, inbox = state.showsTasks ? 1 : 0, last = all.count - 1
        return HStack(spacing: 0) {
            if state.showsTasks { TasksCard(store: tasks, columns: BottomLayout.columns(all[0])).frame(width: all[0]) }
            if state.showsInbox {
                if inbox > 0 { WidthHandle(edge: inbox - 1, actions: widths) }
                TasksCard(store: self.inbox, columns: BottomLayout.columns(all[inbox])).frame(width: all[inbox])
            }
            if state.showsMilestones {
                if last > 0 { WidthHandle(edge: last - 1, actions: widths) }
                MilestonesCard(store: milestones, calendar: calendar, edit: actions.milestones).frame(width: all[last])
            }
        }
    }

    /// 開いているとき、上の段の中央に出す、現在の日付・曜日・時刻。ノッチのある画面では、隠れないようノッチの左に寄せる
    private var clock: some View {
        TimelineView(.everyMinute) { context in
            Text(Self.clockText(context.date)).font(.system(size: 13, weight: .semibold)).monospacedDigit().fixedSize()
                .accessibilityLabel(L("strip.clock")).accessibilityValue(Self.clockText(context.date))
        }
        .frame(width: state.notchWidth > 0 ? 280 : nil, alignment: .trailing)
        .offset(x: state.notchWidth > 0 ? -(state.notchWidth / 2 + StripState.notchMargin * 2 + 140) : 0)
        .allowsHitTesting(false)
    }

    /// 「2026年12月30日（水）13:05」。macOS の暦が和暦でも西暦で出す
    static func clockText(_ date: Date) -> String {
        var style = Date.FormatStyle.dateTime
        style.calendar = Calendar(identifier: .gregorian)
        return LF("strip.dateTime", date.formatted(style.year().month(.wide).day()), date.formatted(style.weekday(.abbreviated)), date.formatted(style.hour().minute()))
    }

    private var open: some View {
        VStack(spacing: 0) {
            HStack(spacing: 4) {
                Spacer()
                BarButton(symbol: state.pinned ? "pin.fill" : "pin", label: L(state.pinned ? "strip.unpin" : "strip.pin"), active: state.pinned) { state.pinned.toggle() }
                BarButton(symbol: "tshirt", label: L("outfit.open"), action: actions.outfits)
                BarButton(symbol: "scalemass", label: L("weight.open"), action: actions.weights)
                BarButton(symbol: "gearshape", label: L("settings"), action: actions.settings)
            }
            .padding(.horizontal, 14).frame(height: state.barHeight)
            .overlay { clock }
            HStack(spacing: 8) {
                WeatherCard(store: weather, settings: actions.settings)
                    .foregroundStyle(.ink).environment(\.colorScheme, weather.weather == nil ? scheme : .dark)   // 天気の色の地は濃いので、ライトでも白い文字
                    .frame(width: 420)
                MonthCard(store: calendar).frame(width: 226)
                EventsCard(store: calendar, isOpen: state.isOpen)
            }
            .frame(width: StripState.cards.width, height: StripState.cards.height)
            if state.showsWeek { WeekCard(store: calendar, weather: weather).frame(width: StripState.cards.width, height: state.weekHeight)
                // 表の下の余白に置く。下の段がないときは、パネルの下端のものだけにする
                .overlay(alignment: .bottom) { if state.showsTasks || state.showsMilestones { ResizeHandle(actions: resize) } }.padding(.top, 8) }
            if state.showsTasks || state.showsMilestones {
                bottom.frame(width: StripState.cards.width, height: state.tasksHeight).padding(.top, 8)
            }
            Spacer(minLength: 0)
        }
        .overlay(alignment: .bottom) { if state.showsWeek { ResizeHandle(actions: resize) } }
        .overlay(alignment: .top) {
            Group {
                if calendar.jump != nil { GoToForm(store: calendar) } else if calendar.showsKeys { ShortcutList { calendar.showsKeys = false } }
            }.padding(.top, state.barHeight + 6)
        }
    }
}

struct WidthActions { let drag: (Int, CGFloat) -> Void, end: () -> Void, reset: () -> Void, step: (Int, CGFloat) -> Void }

/// 下の段の欄の間に置く。左右のドラッグで両側の幅を変え、ダブルクリックで元に戻す
private struct WidthHandle: View {
    let edge: Int
    let actions: WidthActions
    @State private var hovering = false
    @State private var dragging = false
    var body: some View {
        Capsule().fill(.ink.opacity(hovering || dragging ? 0.9 : 0.35)).frame(width: 4, height: 32)
            .frame(width: BottomLayout.gap).frame(maxHeight: .infinity).contentShape(Rectangle())
            .onContinuousHover { phase in
                if case .active = phase { hovering = true; NSCursor.resizeLeftRight.set() } else { hovering = false; if !dragging { NSCursor.arrow.set() } }
            }
            .gesture(TapGesture(count: 2).onEnded { actions.reset() })
            .simultaneousGesture(DragGesture(minimumDistance: 1, coordinateSpace: .global)   // 境目も一緒に動くので、画面の位置で測る
                .onChanged { dragging = true; NSCursor.resizeLeftRight.set(); actions.drag(edge, $0.translation.width) }
                .onEnded { _ in dragging = false; NSCursor.arrow.set(); actions.end() })
            .help(L("strip.widthHint")).accessibilityElement().accessibilityLabel(L("strip.width"))
            .accessibilityAdjustableAction { actions.step(edge, $0 == .increment ? 30 : -30) }
    }
}

struct ResizeActions { let drag: () -> Void, end: () -> Void, reset: () -> Void, step: (CGFloat) -> Void }

/// 週の表の下とパネルの下端に置く。ドラッグで週の表の高さを変え、ダブルクリックで元に戻す
private struct ResizeHandle: View {
    let actions: ResizeActions
    @State private var hovering = false
    @State private var dragging = false
    var body: some View {
        Capsule().fill(.ink.opacity(hovering || dragging ? 0.9 : 0.35)).frame(width: 44, height: 4)
            .frame(maxWidth: .infinity).frame(height: 12).contentShape(Rectangle())
            .onContinuousHover { phase in
                if case .active = phase { hovering = true; NSCursor.resizeUpDown.set() } else { hovering = false; if !dragging { NSCursor.arrow.set() } }
            }
            .gesture(TapGesture(count: 2).onEnded { actions.reset() })
            .simultaneousGesture(DragGesture(minimumDistance: 0)   // 押した位置を起点にする
                .onChanged { _ in dragging = true; NSCursor.resizeUpDown.set(); actions.drag() }
                .onEnded { _ in dragging = false; NSCursor.arrow.set(); actions.end() })
            .help(L("strip.resizeHint")).accessibilityElement().accessibilityLabel(L("strip.resize"))
            .accessibilityAdjustableAction { actions.step($0 == .increment ? 30 : -30) }
    }
}

private struct BarButton: View {
    let symbol: String, label: String
    var active = false
    let action: () -> Void
    @State private var hovering = false
    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 11, weight: .medium)).foregroundStyle(active ? mustardText : .ink.opacity(hovering ? 1 : 0.7))
                .frame(width: 24, height: 20).background(.ink.opacity(hovering ? 0.16 : 0), in: RoundedRectangle(cornerRadius: 6)).contentShape(Rectangle())
        }
        .buttonStyle(.plain).onHover { hovering = $0 }.help(label).accessibilityLabel(label)
    }
}

/// 閉じているときの表示：天気と気温、日付など（CompactMode）
private struct CompactView: View {
    @ObservedObject var state: StripState
    @ObservedObject var weather: WeatherStore
    @ObservedObject var calendar: CalendarStore
    let open: () -> Void
    let left: (CGFloat) -> Void
    @Environment(\.colorScheme) private var scheme
    @AppStorage(CompactMode.key) private var mode = CompactMode.range
    private var date: String { LF("compact.date", "\(calendar.calendar.component(.day, from: calendar.now))", calendar.now.formatted(.dateTime.weekday(.abbreviated))) }
    /// 「次の予定まで〓分」。今日の残りの予定がなければ nil
    private var until: String? {
        guard let next = calendar.next else { return nil }
        let left = Reminder.minutesLeft(until: next.start, at: calendar.now), hours = left / 60, minutes = left % 60
        return LF("compact.until", hours == 0 ? LF("compact.minutes", minutes) : minutes == 0 ? LF("compact.hours", hours) : LF("compact.hoursMinutes", hours, minutes))
    }
    private var spoken: String? {
        switch mode {
        case .title: return calendar.next.map { $0.start.formatted(date: .omitted, time: .shortened) + " " + $0.title }
        case .until: return until
        default: return nil
        }
    }

    var body: some View {
        Button(action: open) {
            HStack(spacing: 0) {
                HStack(spacing: 5) {
                    if let now = weather.weather {
                        Image(systemName: now.sky.symbol(day: now.isDay)).symbolRenderingMode(scheme == .dark ? .multicolor : .monochrome)   // カラーの雲は白く、明るい地では見えない
                        Text(mode == .range || mode == .title ? LF("weather.compact", Weather.degrees(now.temperature), now.compactRange) : Weather.degrees(now.temperature)).monospacedDigit().fixedSize()
                    } else { Image(systemName: "cloud").opacity(0.6) }
                }
                .background(GeometryReader { proxy in Color.clear.onAppear { left(proxy.size.width) }.onChange(of: proxy.size.width) { _, width in left(width) } })
                // ノッチのある画面では、ノッチの左右に分ける
                if state.notchWidth > 0 { Color.clear.frame(width: state.notchWidth + StripState.notchMargin * 2, height: 1) }
                else { Rectangle().fill(.ink.opacity(0.25)).frame(width: 1, height: 11).padding(.horizontal, 9) }
                HStack(spacing: 5) {
                    if mode == .title, let next = calendar.next {
                        Circle().fill(Color(rgb: next.color)).frame(width: 7, height: 7)
                        Text(next.start, format: .dateTime.hour().minute()).monospacedDigit()
                        Text(next.title).lineLimit(1).truncationMode(.tail).frame(maxWidth: 140).fixedSize(horizontal: true, vertical: false)
                    } else { Text(mode == .until ? until ?? date : date).monospacedDigit().fixedSize() }
                }
            }
            .font(.system(size: 12, weight: .medium)).padding(.horizontal, StripState.compactPadding).frame(height: state.barHeight).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L("strip.open"))
        .accessibilityValue([weather.weather.map { "\($0.sky.name) \(Weather.degrees($0.temperature)) " + LF("weather.range", Weather.degrees($0.high), Weather.degrees($0.low)) }, spoken].compactMap { $0 }.joined(separator: ", "))
    }
}

struct Card<Content: View>: View {
    var fill = AnyShapeStyle(cardFill)
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 0, content: content)
            .padding(12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(fill, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(cardEdge, lineWidth: 1).allowsHitTesting(false))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - 天気

private struct WeatherCard: View {
    @ObservedObject var store: WeatherStore
    let settings: () -> Void

    var body: some View {
        Card(fill: AnyShapeStyle(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))) {
            Button(action: settings) {
                HStack(spacing: 3) {
                    Text(store.placeName).font(.system(size: 13, weight: .semibold)).lineLimit(1)
                    if store.usesCurrentLocation { Image(systemName: "location.fill").font(.system(size: 9)) }
                }.contentShape(Rectangle())
            }.buttonStyle(.plain).help(L("weather.change"))
            if let now = store.weather {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .center) {
                            Text(Weather.degrees(now.temperature)).font(.system(size: 42, weight: .light)).monospacedDigit()
                            Spacer()
                            Image(systemName: now.sky.symbol(day: now.isDay)).symbolRenderingMode(.multicolor).font(.system(size: 30)).accessibilityHidden(true)
                        }
                        HStack(spacing: 6) {
                            Text(now.sky.name).fontWeight(.medium)
                            Spacer(minLength: 0)
                            Text("↑\(Weather.degrees(now.high)) ↓\(Weather.degrees(now.low))").accessibilityLabel(LF("weather.range", Weather.degrees(now.high), Weather.degrees(now.low)))
                            if let rain = now.rainChance { HStack(spacing: 1) { Image(systemName: "drop.fill").font(.system(size: 8)); Text("\(rain)%") }.accessibilityElement(children: .ignore).accessibilityLabel(LF("weather.rain", "\(rain)%")).help(LF("weather.rain", "\(rain)%")) }
                        }.font(.system(size: 11)).monospacedDigit().lineLimit(1)
                        Spacer(minLength: 0)
                        HStack(spacing: 0) {
                            ForEach(now.hours) { hour in
                                VStack(spacing: 4) {
                                    Text(LF("weather.hour", hour.label)).foregroundStyle(.ink.opacity(0.75))
                                    Image(systemName: hour.sky.symbol(day: hour.isDay)).symbolRenderingMode(.multicolor).font(.system(size: 13)).frame(height: 15).accessibilityLabel(hour.sky.name)
                                    Text(Weather.degrees(hour.temperature)).fontWeight(.medium)
                                }.frame(maxWidth: .infinity).accessibilityElement(children: .combine)
                            }
                        }.font(.system(size: 10.5)).monospacedDigit()
                    }.frame(width: 188)
                    Rectangle().fill(.ink.opacity(0.2)).frame(width: 1)
                    week(now.days)
                }
            } else {
                Spacer()
                VStack(spacing: 8) {
                    if store.failed {
                        Text(L("weather.failed")).font(.system(size: 12)).multilineTextAlignment(.center)
                        Button(L("weather.retry")) { store.refresh() }.controlSize(.small)
                    } else { ProgressView().controlSize(.small) }
                }.frame(maxWidth: .infinity)
                Spacer()
            }
        }
    }
    /// 今日から7日間。曜日・天気・降水確率・最高・最低
    private func week(_ days: [Weather.Day]) -> some View {
        VStack(spacing: 0) {
            ForEach(days) { day in
                let weekday = Weather.dayCalendar.component(.weekday, from: day.date)
                HStack(spacing: 0) {
                    Text(day.id == 0 ? L("calendar.today") : Self.label.string(from: day.date)).fontWeight(day.id == 0 ? .bold : .medium)
                        .foregroundStyle(weekday == 1 ? softRed : weekday == 7 ? softBlue : .ink).frame(width: 50, alignment: .leading)
                    Image(systemName: day.sky.symbol(day: true)).symbolRenderingMode(.multicolor).font(.system(size: 12)).frame(width: 24).help(day.sky.name).accessibilityLabel(day.sky.name)
                    Text(day.rainChance.map { "\($0)%" } ?? "–").foregroundStyle(.ink.opacity(0.75)).frame(maxWidth: .infinity, alignment: .trailing)
                        .accessibilityLabel(day.rainChance.map { LF("weather.chance", "\($0)%") } ?? "")
                    Text(Weather.degrees(day.high)).fontWeight(.medium).frame(width: 32, alignment: .trailing)
                    Text(Weather.degrees(day.low)).foregroundStyle(.ink.opacity(0.7)).frame(width: 30, alignment: .trailing)
                }.lineLimit(1).frame(maxHeight: .infinity).accessibilityElement(children: .combine)
            }
        }.font(.system(size: 11)).monospacedDigit().accessibilityElement(children: .contain).accessibilityLabel(L("weather.week"))
    }
    private static let label: DateFormatter = {
        let f = DateFormatter(); f.timeZone = TimeZone(identifier: "UTC"); f.setLocalizedDateFormatFromTemplate("dEEE"); return f
    }()
    private var colors: [Color] {
        guard let now = store.weather else { return [cardFill, cardFill] }
        func pair(_ a: UInt32, _ b: UInt32) -> [Color] { [Color(rgb: a), Color(rgb: b)] }
        switch now.sky {
        case .clear, .partly: return now.isDay ? pair(0x1F63A8, 0x2F7DB8) : pair(0x141B3C, 0x2B3566)
        case .snow, .sleet: return pair(0x3C5068, 0x566E86)
        case .thunder: return pair(0x2A2540, 0x40395C)
        case .drizzle, .rain, .heavyRain: return pair(0x243447, 0x3A5068)
        default: return now.isDay ? pair(0x445465, 0x5B6B7B) : pair(0x252D3A, 0x3A4452)
        }
    }
}

// MARK: - カレンダー

private struct MonthCard: View {
    @ObservedObject var store: CalendarStore
    var body: some View {
        let calendar = store.calendar
        Card {
            HStack(spacing: 2) {
                Text(store.month, format: .dateTime.year().month(.wide)).font(.system(size: 13, weight: .semibold))
                Spacer()
                if !store.isTodaySelected || !calendar.isDate(store.month, equalTo: store.now, toGranularity: .month) {
                    Button(L("calendar.today")) { store.showToday() }.buttonStyle(.plain).font(.system(size: 11, weight: .medium)).foregroundStyle(mustardText).padding(.trailing, 4)
                }
                arrow("chevron.left", L("calendar.previous"), -1)
                arrow("chevron.right", L("calendar.next"), 1)
            }.frame(height: 18)
            Spacer(minLength: 4)
            HStack(spacing: 0) {
                ForEach(MonthGrid.weekdaySymbols(calendar), id: \.weekday) { day in
                    Text(day.symbol).font(.system(size: 9.5, weight: .medium)).foregroundStyle(tint(day.weekday, false).opacity(0.75)).frame(maxWidth: .infinity)
                }
            }.accessibilityHidden(true)
            let days = store.days
            VStack(spacing: 0) {
                ForEach(0..<6, id: \.self) { week in
                    HStack(spacing: 0) { ForEach(days.dropFirst(week * 7).prefix(7), id: \.self) { cell($0, calendar) } }
                }
            }.padding(.top, 2)
        }
    }
    private func arrow(_ symbol: String, _ label: String, _ delta: Int) -> some View {
        Button { store.moveMonth(delta) } label: { Image(systemName: symbol).font(.system(size: 10, weight: .bold)).frame(width: 20, height: 18).contentShape(Rectangle()) }
            .buttonStyle(.plain).foregroundStyle(.ink.opacity(0.8)).help(label).accessibilityLabel(label)
    }
    private func tint(_ weekday: Int, _ holiday: Bool) -> Color { dayTint(weekday, holiday) }

    private func cell(_ day: Date, _ calendar: Calendar) -> some View {
        let events = Agenda.events(on: day, from: store.events, calendar)
        let isToday = calendar.isDate(day, inSameDayAs: store.now), isSelected = calendar.isDate(day, inSameDayAs: store.selected)
        let inMonth = calendar.isDate(day, equalTo: store.month, toGranularity: .month)
        return Button { store.select(day) } label: {
            Text("\(calendar.component(.day, from: day))").font(.system(size: 11, weight: isToday ? .bold : .regular)).monospacedDigit()
                .foregroundStyle(isToday ? .black : tint(calendar.component(.weekday, from: day), events.contains(where: \.isHoliday)))
                .frame(width: 24, height: 17)
                .background { if isToday { Capsule().fill(mustard) } else if isSelected { Capsule().strokeBorder(.ink.opacity(0.7), lineWidth: 1) } }
                .padding(.bottom, 5).frame(maxWidth: .infinity).contentShape(Rectangle())
        }
        .buttonStyle(.plain).opacity(inMonth ? 1 : 0.35)
        .accessibilityLabel(day.formatted(.dateTime.month(.wide).day().weekday(.wide)))
        .accessibilityValue(events.isEmpty ? "" : LF("calendar.count", events.count))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - 予定

private struct EventsCard: View {
    @ObservedObject var store: CalendarStore
    let isOpen: Bool
    var body: some View {
        Card {
            HStack {
                if store.isTodaySelected { Text(L("events.today")) }
                else { Text(LF("events.day", store.selected.formatted(.dateTime.month().day().weekday(.abbreviated)))) }
                Spacer()
                Button { store.openCalendarApp() } label: { Image(systemName: "calendar").font(.system(size: 11)).frame(width: 20, height: 18).contentShape(Rectangle()) }
                    .buttonStyle(.plain).foregroundStyle(.ink.opacity(0.8)).help(L("events.openApp")).accessibilityLabel(L("events.openApp"))
            }.font(.system(size: 13, weight: .semibold)).frame(height: 18)
            switch store.access {
            case .granted:
                let events = store.selectedEvents
                if events.isEmpty { message(L("events.none")) }
                else {
                    // 終わった予定が多い日も、進行中か次の予定から見えるようにする
                    let current = store.isTodaySelected ? events.first { !$0.isAllDay && $0.end > store.now }?.id : nil
                    ScrollViewReader { proxy in
                        ScrollView {
                            VStack(alignment: .leading, spacing: 3) { ForEach(events) { event in EventRow(event: event, now: store.now, join: { store.join(event) }) { store.open(event) }.onHover { store.hover(event, $0) }.id(event.id) } }
                        }
                        .onAppear { if let current { proxy.scrollTo(current, anchor: .top) } }
                        .onChange(of: current) { _, id in if let id { proxy.scrollTo(id, anchor: .top) } }
                        .onChange(of: isOpen) { _, open in if open, let current { proxy.scrollTo(current, anchor: .top) } }
                    }.padding(.top, 8)
                }
            case .unknown: message(L("events.ask"), button: L("events.allow"))
            case .denied: message(L("events.denied"), button: L("events.openSettings"))
            }
        }
    }
    private func message(_ text: String, button: String? = nil) -> some View {
        VStack(spacing: 10) {
            Text(text).font(.system(size: 12)).foregroundStyle(.ink.opacity(0.8)).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            if let button { Button(button) { store.requestAccess() }.controlSize(.small) }
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct EventRow: View {
    let event: DayEvent
    let now: Date
    let join: () -> Void
    let open: () -> Void
    @State private var hovering = false
    var body: some View {
        let running = !event.isAllDay && event.start <= now && event.end > now
        HStack(spacing: 6) {
        Button(action: open) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5).fill(Color(rgb: event.color)).frame(width: 3)
                VStack(alignment: .leading, spacing: 1) {
                    Text(event.title).font(.system(size: 12, weight: .medium)).lineLimit(1)
                    HStack(spacing: 6) {
                        if event.isAllDay { Text(L("events.allDay")) }
                        else { Text(event.start.formatted(date: .omitted, time: .shortened) + "–" + event.end.formatted(date: .omitted, time: .shortened)).monospacedDigit() }
                        if running { Text(L("events.now")).fontWeight(.semibold).foregroundStyle(mustardText) }
                        if let location = event.location, !location.isEmpty { Text(location).lineLimit(1) }
                    }.font(.system(size: 10.5)).foregroundStyle(.ink.opacity(0.7))
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 3).padding(.horizontal, 4).background(.ink.opacity(hovering ? 0.12 : 0), in: RoundedRectangle(cornerRadius: 6)).contentShape(Rectangle())
        }
        .buttonStyle(.plain).onHover { hovering = $0 }.opacity(event.end <= now ? 0.5 : 1).help(event.title).accessibilityElement(children: .combine)
        // 終わった予定には出さない
        if event.meeting != nil, event.end > now { JoinButton(title: event.title, action: join) }
        }
    }
}

private struct JoinButton: View {
    let title: String, action: () -> Void
    @State private var hovering = false
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) { Image(systemName: "video.fill").font(.system(size: 9)); Text(L("join.button")) }.font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.black).padding(.horizontal, 9).padding(.vertical, 4).background(mustard.opacity(hovering ? 1 : 0.85), in: Capsule()).contentShape(Capsule())
        }.buttonStyle(.plain).onHover { hovering = $0 }.fixedSize().help(L("join.meeting")).accessibilityLabel(L("join.meeting") + ", " + title)
    }
}

// MARK: - 今日のタスク（Things・リマインダー）

private struct TasksCard: View {
    @ObservedObject var store: TaskStore
    let columns: Int
    @FocusState private var focused: Bool
    @AppStorage(TaskStore.alsoCalendarKey) private var alsoCalendar = false
    private var isReminders: Bool { store.source == .reminders }
    private var addTitle: String { L(store.isInbox ? "inbox.add" : "tasks.add") }
    private var showTitle: String { store.isInbox ? L("inbox.show") : L(isReminders ? "reminders.show" : "tasks.show") }
    var body: some View {
        Card {
            if store.draft != nil { input; if store.canSchedule, store.schedule != nil { schedule } } else { header }
            content
        }
    }
    /// 見出しの場所に出す入力欄。Return で追加して、続けて入力できる
    private var input: some View {
        HStack(spacing: 8) {
            TextField(addTitle, text: Binding(get: { store.draft ?? "" }, set: { if store.draft != nil { store.draft = $0 } })).textFieldStyle(.plain).font(.system(size: 12.5)).focused($focused)
                .onSubmit { store.add(); focused = true }.accessibilityLabel(addTitle)
                .padding(.horizontal, 7).frame(height: 22).background(.ink.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
            if store.addFailed, store.addProblem == nil { Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange).help(L(isReminders ? "reminders.addFailed" : "tasks.addFailed")).accessibilityLabel(L(isReminders ? "reminders.addFailed" : "tasks.addFailed")) }
            if store.isAdding { ProgressView().controlSize(.small) }
            if store.canSchedule {
                Button { store.toggleSchedule() } label: { Image(systemName: store.schedule == nil ? "clock" : "clock.fill").font(.system(size: 12, weight: .medium)).frame(width: 20, height: 18).contentShape(Rectangle()) }
                    .buttonStyle(.plain).foregroundStyle(store.schedule == nil ? .ink.opacity(0.8) : mustardText).disabled(store.isAdding)
                    .help(L(store.schedule == nil ? "tasks.schedule" : "tasks.unschedule")).accessibilityLabel(L("tasks.schedule")).accessibilityAddTraits(store.schedule == nil ? [] : .isSelected)
            }
            Button(L("new.add")) { store.add() }.controlSize(.small).disabled(store.isAdding)
            Button { store.cancelAdd() } label: { Image(systemName: "xmark").font(.system(size: 10, weight: .semibold)).frame(width: 20, height: 18).contentShape(Rectangle()) }
                .buttonStyle(.plain).foregroundStyle(.ink.opacity(0.8)).help(L("tasks.close")).accessibilityLabel(L("tasks.close"))
        }.frame(height: 18).onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { focused = true } }   // もう一方の入力欄が消えてから
    }
    /// 日時（リマインダー）。幅が狭いときは折り返す
    private var schedule: some View {
        let time = Binding(get: { store.schedule ?? Date() }, set: { if store.schedule != nil { store.schedule = $0 } }), calendar = Calendar.autoupdatingCurrent
        return TagFlow {
            DatePicker(L("new.date"), selection: time, displayedComponents: .date).labelsHidden().datePickerStyle(.field).fixedSize().accessibilityLabel(L("new.date"))
            DatePicker(L("tasks.time"), selection: time, displayedComponents: .hourAndMinute).labelsHidden().datePickerStyle(.field).fixedSize().accessibilityLabel(L("tasks.time"))
            ForEach([0, 1], id: \.self) { offset in
                let day = calendar.date(byAdding: .day, value: offset, to: Date()) ?? Date(), chosen = calendar.isDate(time.wrappedValue, inSameDayAs: day)
                pill(L(offset == 0 ? "tasks.today" : "tasks.tomorrow"), chosen) { store.schedule = ThingsLink.moved(time.wrappedValue, to: day, calendar) }
            }
            if let name = store.calendarName?() { pill(L("tasks.alsoCalendar"), alsoCalendar, icon: alsoCalendar ? "checkmark" : "calendar") { alsoCalendar.toggle() }.help(LF("tasks.alsoCalendarHelp", name)) }
        }.disabled(store.isAdding).padding(.top, 8)
    }
    private func pill(_ title: String, _ chosen: Bool, icon: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon { Image(systemName: icon).font(.system(size: 9, weight: .semibold)) }
                Text(title).font(.system(size: 11, weight: chosen ? .semibold : .regular)).lineLimit(1)
            }.padding(.horizontal, 8).frame(height: 22)
                .background(chosen ? mustard.opacity(0.4) : .ink.opacity(0.08), in: Capsule()).overlay(Capsule().strokeBorder(.ink.opacity(chosen ? 0.8 : 0.25), lineWidth: 1)).contentShape(Capsule())
        }.buttonStyle(.plain).accessibilityAddTraits(chosen ? .isSelected : [])
    }
    private var header: some View {
            HStack(spacing: 6) {
                Text(L(store.isInbox ? "inbox.title" : "tasks.title"))
                if store.state == .ready, !store.tasks.isEmpty { Text("\(store.openCount)").foregroundStyle(.ink.opacity(0.6)).monospacedDigit().accessibilityLabel(LF("tasks.count", store.tasks.count)) }
                Spacer()
                if store.state == .ready {
                    Button { store.beginAdd() } label: { Image(systemName: "plus").font(.system(size: 12, weight: .medium)).frame(width: 24, height: 18).contentShape(Rectangle()) }
                        .buttonStyle(.plain).foregroundStyle(.ink.opacity(0.8)).help(addTitle).accessibilityLabel(addTitle)
                }
                Button { store.open() } label: { Image(systemName: "arrow.up.forward.app").font(.system(size: 11)).frame(width: 20, height: 18).contentShape(Rectangle()) }
                    .buttonStyle(.plain).foregroundStyle(.ink.opacity(0.8)).help(showTitle).accessibilityLabel(showTitle)
            }.font(.system(size: 13, weight: .semibold)).frame(height: 18)
    }
    @ViewBuilder private var content: some View {
            if store.addFailed, store.draft != nil { Text(store.addProblem ?? L(isReminders ? "reminders.addFailed" : "tasks.addFailed")).font(.system(size: 11)).foregroundStyle(.orange).lineLimit(store.addProblem == nil ? 1 : 3).fixedSize(horizontal: false, vertical: true).padding(.top, 6) }
            if let notice = store.notice { Text(notice).font(.system(size: 11)).foregroundStyle(mustardText).lineLimit(2).fixedSize(horizontal: false, vertical: true).padding(.top, 6) }
            if store.calendarFailed { Text(L("tasks.calendarFailed")).font(.system(size: 11)).foregroundStyle(.orange).lineLimit(3).fixedSize(horizontal: false, vertical: true).padding(.top, 6) }
            if store.completeFailed, store.draft == nil { Text(L(isReminders ? "reminders.completeFailed" : "tasks.completeFailed")).font(.system(size: 11)).foregroundStyle(.orange).lineLimit(1).padding(.top, 6) }
            switch store.state {
            case .ready:
                if store.tasks.isEmpty { message(L(store.isInbox ? "inbox.none" : "tasks.none")) }
                else {
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: columns), alignment: .leading, spacing: 2) {
                            ForEach(store.tasks) { task in TaskRow(task: task, toggle: { store.toggle(task) }) { store.open(task) } }
                        }
                    }.scrollBounceBehavior(.basedOnSize).padding(.top, 6)
                }
            case .loading: ProgressView().controlSize(.small).frame(maxWidth: .infinity, maxHeight: .infinity)
            case .notRunning: message(L("tasks.notRunning"), L("tasks.launch")) { store.launch() }
            case .unlinked: message(L(isReminders ? "reminders.ask" : "tasks.ask"), L(isReminders ? "reminders.link" : "tasks.link")) { store.link() }
            case .denied: message(L(isReminders ? "reminders.denied" : "tasks.denied"), L("events.openSettings")) { store.openPrivacySettings() }
            case .failed: message(L(isReminders ? "reminders.failed" : "tasks.failed"), L("weather.retry")) { store.refresh() }
            }
    }
    private func message(_ text: String, _ button: String? = nil, action: @escaping () -> Void = {}) -> some View {
        HStack(spacing: 16) {
            Text(text).font(.system(size: 12)).foregroundStyle(.ink.opacity(0.8)).fixedSize(horizontal: false, vertical: true)
            if let button { Button(button, action: action).controlSize(.small) }
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct TaskRow: View {
    let task: TodayTask
    let toggle: () -> Void
    let open: () -> Void
    @State private var hovering = false
    @State private var overCheck = false
    var body: some View {
        HStack(spacing: 0) {
        Button(action: toggle) {
            Image(systemName: task.isDone ? "checkmark.circle.fill" : overCheck ? "checkmark.circle" : "circle").font(.system(size: 12, weight: .medium)).foregroundStyle(mustardMark)
                .frame(width: 22, height: 21).contentShape(Rectangle())
        }.buttonStyle(.plain).onHover { overCheck = $0 }.disabled(task.isDone && task.isRepeating)
            .help(L(task.isDone ? "tasks.reopen" : "tasks.complete")).accessibilityLabel(L(task.isDone ? "tasks.reopen" : "tasks.complete") + ", " + task.name)
        Button(action: open) {
            HStack(spacing: 7) {
                Text(task.name.isEmpty ? L("event.untitled") : task.name).lineLimit(1).strikethrough(task.isDone).opacity(task.isDone ? 0.5 : 1)
                Spacer(minLength: 0)
                if let time = task.time { Text(time, style: .time).font(.system(size: 10.5)).monospacedDigit().foregroundStyle(time <= Date() ? softRed : .ink.opacity(0.7)).fixedSize() }
                if let due = task.due {
                    HStack(spacing: 3) { Image(systemName: "flag.fill").font(.system(size: 8)); Text(due, format: .dateTime.month(.defaultDigits).day()) }
                        .font(.system(size: 10.5)).monospacedDigit().foregroundStyle(due <= Date() ? softRed : .ink.opacity(0.7)).fixedSize()
                        .accessibilityElement(children: .ignore).accessibilityLabel(LF("tasks.due", due.formatted(.dateTime.month().day())))
                }
            }
            .font(.system(size: 12)).padding(.vertical, 3).padding(.horizontal, 4)
            .background(.ink.opacity(hovering ? 0.12 : 0), in: RoundedRectangle(cornerRadius: 6)).contentShape(Rectangle())
        }
        .buttonStyle(.plain).onHover { hovering = $0 }.help(task.name).accessibilityElement(children: .combine)
        }
    }
}

extension Color {
    init(rgb: UInt32) { self.init(.sRGB, red: Double(rgb >> 16 & 255) / 255, green: Double(rgb >> 8 & 255) / 255, blue: Double(rgb & 255) / 255) }
    var rgb: UInt32? {
        guard let color = NSColor(self).usingColorSpace(.sRGB) else { return nil }
        func byte(_ value: CGFloat) -> UInt32 { UInt32((min(1, max(0, value)) * 255).rounded()) }
        return byte(color.redComponent) << 16 | byte(color.greenComponent) << 8 | byte(color.blueComponent)
    }
}
