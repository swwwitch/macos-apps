import AppKit
import SwiftUI

/// 週の予定。横に7日、縦に時刻
struct WeekCard: View {
    @ObservedObject var store: CalendarStore
    @ObservedObject var weather: WeatherStore
    @State private var drag: (day: Date, from: CGFloat, to: CGFloat)?
    private let gutter: CGFloat = 38
    private var hours: Range<Int> { store.weekHours }

    var body: some View {
        let calendar = store.calendar, days = store.week
        let chips = days.map { WeekLayout.chips(on: $0, from: store.weekEvents, hours: hours, calendar) }
        let columns = days.map { WeekLayout.blocks(on: $0, from: store.weekEvents, hours: hours, calendar) }
        VStack(spacing: 0) {
            HStack {
                Text(title(days, calendar)).font(.system(size: 13, weight: .semibold))
                Spacer()
                if let notice = store.notice {
                    HStack(spacing: 8) {
                        Text(notice.text).lineLimit(1).truncationMode(.middle).foregroundStyle(.ink.opacity(0.85))
                        if notice.canUndo, store.draft == nil { Button(L("move.undo")) { _ = store.undoMove() }.buttonStyle(.plain).fontWeight(.semibold).foregroundStyle(mustardText).fixedSize() }
                    }.font(.system(size: 11)).padding(.trailing, 6)
                }
                if !store.writableAccounts.isEmpty {
                    Button { store.beginDraft() } label: { Image(systemName: "plus").font(.system(size: 12, weight: .medium)).frame(width: 24, height: 18).contentShape(Rectangle()) }
                        .buttonStyle(.plain).foregroundStyle(.ink.opacity(0.8)).help(L("new.title")).accessibilityLabel(L("new.title"))
                }
            }.frame(height: 18)
            HStack(spacing: 0) {
                Color.clear.frame(width: gutter, height: 1)
                ForEach(days, id: \.self) { header($0, calendar) }
            }.padding(.top, 2)
            if chips.contains(where: { !$0.isEmpty }) {
                HStack(alignment: .top, spacing: 0) {
                    Text(L("week.other.hours")).font(.system(size: 9)).foregroundStyle(.ink.opacity(0.6)).lineLimit(1).minimumScaleFactor(0.7).padding(.trailing, 4).frame(width: gutter, alignment: .trailing)
                    ForEach(days.indices, id: \.self) { index in chipCell(chips[index]) }
                }.padding(.top, 3)
            }
            // 残りの高さに、設定した時間帯をちょうど収める
            GeometryReader { proxy in
                let hourHeight = proxy.size.height / CGFloat(hours.count)
                HStack(alignment: .top, spacing: 0) {
                    ZStack(alignment: .topTrailing) {
                        ForEach(hours.lowerBound...hours.upperBound, id: \.self) { hour in
                            Text("\(hour):00").font(.system(size: 9.5)).monospacedDigit().foregroundStyle(.ink.opacity(0.6))
                                .frame(height: 12).offset(y: CGFloat(hour - hours.lowerBound) * hourHeight - 6)
                        }
                    }.padding(.trailing, 6).frame(width: gutter, alignment: .topTrailing).accessibilityHidden(true)
                    ForEach(days.indices, id: \.self) { index in column(days[index], columns[index], hourHeight, calendar) }
                }
            }.padding(.top, 10).padding(.bottom, 4)
        }
        .padding(12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(cardFill, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(cardEdge, lineWidth: 1).allowsHitTesting(false))
        // 選んだ日の列を隠さない側に出す
        .overlay(alignment: (days.firstIndex { calendar.isDate($0, inSameDayAs: store.draft?.day ?? $0) } ?? 0) < 4 ? .trailing : .leading) { NewEventForm(store: store).padding(.horizontal, 16) }
    }

    private func title(_ days: [Date], _ calendar: Calendar) -> String {
        guard let first = days.first, let last = days.last else { return "" }
        if days.contains(where: { calendar.isDate($0, inSameDayAs: store.now) }) { return L("week.this") }
        return LF("week.other", first.formatted(.dateTime.month().day()), last.formatted(.dateTime.month().day()))
    }
    private func header(_ day: Date, _ calendar: Calendar) -> some View {
        let forecast = weather.sky(on: day, now: store.now, isThisWeek: store.week.contains { calendar.isDate($0, inSameDayAs: store.now) }, calendar)
        let isToday = calendar.isDate(day, inSameDayAs: store.now), isSelected = calendar.isDate(day, inSameDayAs: store.selected)
        let holiday = store.weekEvents.contains { $0.isHoliday && $0.covers(day, calendar) }
        return Button { store.select(day) } label: {
            HStack(spacing: 5) {
                Text("\(calendar.component(.day, from: day))").font(.system(size: 15, weight: isToday ? .bold : .regular)).monospacedDigit()
                    .foregroundStyle(isToday ? .black : dayTint(calendar.component(.weekday, from: day), holiday))
                    .frame(width: 28, height: 21)
                    .background { if isToday { Capsule().fill(mustard) } else if isSelected { Capsule().strokeBorder(.ink.opacity(0.7), lineWidth: 1) } }
                Text(day, format: .dateTime.weekday(.abbreviated)).font(.system(size: 10.5)).foregroundStyle(dayTint(calendar.component(.weekday, from: day), holiday).opacity(0.85))
                if let forecast { SkyIcon(sky: forecast.sky).font(.system(size: 12)).help(forecast.sky.name + " " + Weather.degrees(forecast.high) + " / " + Weather.degrees(forecast.low)) }
            }.frame(maxWidth: .infinity).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(day.formatted(.dateTime.month(.wide).day().weekday(.wide)) + (forecast.map { ", " + $0.sky.name } ?? ""))
    }

    private func chipCell(_ events: [DayEvent]) -> some View {
        VStack(spacing: 2) {
            // 2件までは件名、それより多いときは残りの数
            ForEach(events.prefix(events.count > 2 ? 1 : 2)) { event in
                Group {
                    HStack(spacing: 4) {
                        if !event.isAllDay { Text(event.start.formatted(date: .omitted, time: .shortened)).monospacedDigit().opacity(0.85).fixedSize() }
                        Text(event.title)
                    }.font(.system(size: 10)).lineLimit(1).padding(.horizontal, 5).frame(maxWidth: .infinity, minHeight: 15, alignment: .leading)
                        .background(Color(rgb: event.color).opacity(0.5), in: RoundedRectangle(cornerRadius: 4)).contentShape(Rectangle())
                }.onTapGesture(count: 2) { store.beginEdit(event) }.onHover { store.hover(event, $0) }.help(event.title)
                    .accessibilityElement(children: .combine).accessibilityAddTraits(.isButton).accessibilityAction { store.beginEdit(event) }
            }
            if events.count > 2 { Text(LF("week.more", events.count - 1)).font(.system(size: 9.5)).foregroundStyle(.ink.opacity(0.7)).help(events.dropFirst().map(\.title).joined(separator: "\n")) }
        }.padding(.horizontal, 2).frame(maxWidth: .infinity)
    }

    /// ドラッグ中・入力中の時間帯（時）。表の範囲に収める
    private func pending(_ day: Date, _ hourHeight: CGFloat, _ calendar: Calendar) -> (start: CGFloat, end: CGFloat)? {
        let time: (start: Int, end: Int)
        if let drag { guard drag.day == day else { return nil }; time = EventDraft.minutes(from: drag.from, to: drag.to, hourHeight: hourHeight, hours: hours) }
        else if let draft = store.draft, !draft.isAllDay, calendar.isDate(draft.day, inSameDayAs: day) { time = (draft.startMinute, draft.endMinute) }
        else { return nil }
        let start = max(CGFloat(time.start) / 60, CGFloat(hours.lowerBound)), end = time.end < time.start || (drag == nil && (store.draft?.extraDays ?? 0) > 0) ? CGFloat(hours.upperBound) : min(CGFloat(time.end) / 60, CGFloat(hours.upperBound))
        return end > start ? (start, end) : nil
    }

    private func column(_ day: Date, _ blocks: [WeekLayout.Block], _ hourHeight: CGFloat, _ calendar: Calendar) -> some View {
        GeometryReader { proxy in
            let width = proxy.size.width - 5
            ZStack(alignment: .topLeading) {
                ForEach(hours.lowerBound...hours.upperBound, id: \.self) { hour in Rectangle().fill(.ink.opacity(0.13)).frame(height: 1).offset(y: CGFloat(hour - hours.lowerBound) * hourHeight) }
                Rectangle().fill(.ink.opacity(0.13)).frame(width: 1)
                // 空いている所のクリック・ドラッグで、予定を追加
                Color.clear.contentShape(Rectangle()).gesture(DragGesture(minimumDistance: 0)
                    .onChanged { drag = (day, $0.startLocation.y, $0.location.y) }
                    .onEnded { value in
                        drag = nil
                        guard !store.writableAccounts.isEmpty else { return }
                        let time = EventDraft.minutes(from: value.startLocation.y, to: value.location.y, hourHeight: hourHeight, hours: hours)
                        store.beginDraft(day: day, start: time.start, end: time.end)
                    }).accessibilityHidden(true)
                // 件名を読めるよう、現在時刻の線は予定の下に敷く
                if calendar.isDate(day, inSameDayAs: store.now) {
                    let hour = store.now.timeIntervalSince(calendar.startOfDay(for: store.now)) / 3600
                    if hour >= Double(hours.lowerBound), hour <= Double(hours.upperBound) {
                        HStack(spacing: 0) { Circle().frame(width: 6, height: 6); Rectangle().frame(height: 1.5) }.foregroundStyle(mustardMark)
                            .offset(x: -2, y: (hour - Double(hours.lowerBound)) * hourHeight - 3).allowsHitTesting(false).accessibilityHidden(true)
                    }
                }
                ForEach(blocks) { block in
                    let slot = width / CGFloat(block.columns)
                    let height = max(13, CGFloat(block.end - block.start) * hourHeight - 1.5)
                    WeekBlock(block: block, height: height, isPast: block.event.end <= store.now, isMoving: store.moving?.id == block.event.id, canResize: EventMove.canResize(block.event, hours: hours, calendar),
                              begin: { store.beginMove(block.event) },
                              drag: { offset, resizing in
                                  let minutes = Double(offset.height / hourHeight * 60), days = store.week, index = days.firstIndex(of: day) ?? 0
                                  let shift = min(days.count - 1, max(0, index + Int((offset.width / proxy.size.width).rounded()))) - index
                                  if let time = resizing ? EventMove.resized(block.event, minutes: minutes, hours: hours, calendar) : EventMove.moved(block.event, minutes: minutes, days: shift, hours: hours, calendar) { store.updateMove(time) }
                              },
                              end: { store.endMove() }, hover: { store.hover(block.event, $0) }) { store.beginEdit(block.event) }
                        .frame(width: slot - 1, height: height)
                        .offset(x: 2 + slot * CGFloat(block.column), y: (CGFloat(block.start) - CGFloat(hours.lowerBound)) * hourHeight + 1)
                }
                if let moving = store.moving {
                    ForEach(WeekLayout.blocks(on: day, from: [moving], hours: hours, calendar)) { block in
                        let height = max(15, CGFloat(block.end - block.start) * hourHeight - 1.5)
                        Text(moving.start.formatted(date: .omitted, time: .shortened) + "–" + moving.end.formatted(date: .omitted, time: .shortened)).font(.system(size: 10, weight: .semibold)).monospacedDigit().lineLimit(1).padding(.horizontal, 5).padding(.top, 1)
                            .frame(width: width - 1, height: height, alignment: .topLeading)
                            .background { RoundedRectangle(cornerRadius: 5).fill(blockBase).overlay(RoundedRectangle(cornerRadius: 5).fill(Color(rgb: moving.color).opacity(0.6))) }
                            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(mustardMark, lineWidth: 1.5))
                            .offset(x: 2, y: (CGFloat(block.start) - CGFloat(hours.lowerBound)) * hourHeight + 1).allowsHitTesting(false).accessibilityHidden(true)
                    }
                }
                if let range = pending(day, hourHeight, calendar) {
                    RoundedRectangle(cornerRadius: 5).fill(mustard.opacity(0.35)).overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(mustardMark, lineWidth: 1.5))
                        .frame(width: width - 1, height: max(8, (range.end - range.start) * hourHeight - 1.5)).offset(x: 2, y: (range.start - CGFloat(hours.lowerBound)) * hourHeight + 1)
                        .allowsHitTesting(false).accessibilityHidden(true)
                }
            }
        }.frame(height: CGFloat(hours.count) * hourHeight).frame(maxWidth: .infinity)
    }
}

/// 日ごとの天気の印。ライトの明るい地では、白い雲が見えないので色を付ける
private struct SkyIcon: View {
    let sky: Sky
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        let image = Image(systemName: sky.symbol(day: true))
        if sky == .clear { image.symbolRenderingMode(.monochrome).foregroundStyle(scheme == .dark ? Color(rgb: 0xFFD23C) : Color(rgb: 0xE08A00)) }
        else if scheme == .dark { image.symbolRenderingMode(.multicolor) }
        else {
            let cloud = Color(rgb: 0x7C8794), sun = Color(rgb: 0xE08A00), water = Color(rgb: 0x2F7FD0)
            switch sky {
            case .partly, .thunder: image.symbolRenderingMode(.palette).foregroundStyle(cloud, sun, water)
            case .cloudy: image.symbolRenderingMode(.monochrome).foregroundStyle(cloud)
            default: image.symbolRenderingMode(.palette).foregroundStyle(cloud, water)
            }
        }
    }
}

private struct WeekBlock: View {
    let block: WeekLayout.Block
    let height: CGFloat
    let isPast: Bool
    let isMoving: Bool, canResize: Bool
    let begin: () -> Bool, drag: (CGSize, Bool) -> Void, end: () -> Void, hover: (Bool) -> Void
    let open: () -> Void
    @State private var grabbed: Grab?
    private enum Grab { case moving, resizing, refused }
    /// 下端の、長さを変える範囲
    private var edge: CGFloat { canResize ? min(7, height / 3) : 0 }
    @Environment(\.colorScheme) private var scheme
    @State private var hovering = false
    var body: some View {
        let event = block.event
        let time = event.start.formatted(date: .omitted, time: .shortened) + "–" + event.end.formatted(date: .omitted, time: .shortened)
        // クリックだけでは何もしない。ダブルクリックで編集
        Group {
            VStack(alignment: .leading, spacing: 0) {
                Text(event.title).font(.system(size: 10, weight: .medium)).lineLimit(height >= 48 ? 2 : 1)
                if height >= 23.5 { Text(time).font(.system(size: 9)).monospacedDigit().lineLimit(1).opacity(0.85) }
                if height >= 48, let place = event.location, !place.isEmpty { Text(place).font(.system(size: 9)).lineLimit(1).opacity(0.85) }
            }
            .padding(.horizontal, 5).padding(.top, 1).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background { RoundedRectangle(cornerRadius: 5).fill(blockBase).overlay(RoundedRectangle(cornerRadius: 5).fill(Color(rgb: event.color).opacity((hovering ? 0.75 : 0.55) - (scheme == .light ? 0.12 : 0)))) }
            .clipShape(RoundedRectangle(cornerRadius: 5)).contentShape(Rectangle())
        }
        .onTapGesture(count: 2, perform: open)
        .simultaneousGesture(DragGesture(minimumDistance: 4)
            .onChanged { value in
                if grabbed == nil { grabbed = begin() ? (value.startLocation.y >= height - edge ? .resizing : .moving) : .refused }
                if let grabbed, grabbed != .refused { drag(value.translation, grabbed == .resizing) }
            }
            .onEnded { _ in if grabbed != .refused { end() }; grabbed = nil })
        .onContinuousHover { phase in
            if case .active(let point) = phase { hovering = true; hover(true); (point.y >= height - edge && edge > 0 ? NSCursor.resizeUpDown : .arrow).set() } else { hovering = false; hover(false); NSCursor.arrow.set() }
        }
        .opacity(isMoving ? 0.3 : isPast && !hovering ? 0.6 : 1).background(blockUnder, in: RoundedRectangle(cornerRadius: 5))
        .help([event.title, time, event.location ?? ""].filter { !$0.isEmpty }.joined(separator: "\n"))
        .accessibilityElement(children: .ignore).accessibilityLabel("\(event.title), \(time)").accessibilityAddTraits(.isButton).accessibilityAction(.default, open)
    }
}
