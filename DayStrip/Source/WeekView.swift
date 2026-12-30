import AppKit
import SwiftUI

/// 週の予定。横に7日、縦に時刻
struct WeekCard: View {
    @ObservedObject var store: CalendarStore
    @State private var drag: (day: Date, from: CGFloat, to: CGFloat)?
    private let gutter: CGFloat = 38, hours = WeekLayout.hours

    var body: some View {
        let calendar = store.calendar, days = store.week
        let chips = days.map { WeekLayout.chips(on: $0, from: store.weekEvents, calendar) }
        let columns = days.map { WeekLayout.blocks(on: $0, from: store.weekEvents, calendar) }
        VStack(spacing: 0) {
            HStack {
                Text(title(days, calendar)).font(.system(size: 13, weight: .semibold))
                Spacer()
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
            // 残りの高さに、8:00〜23:00 をちょうど収める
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
        let isToday = calendar.isDate(day, inSameDayAs: store.now), isSelected = calendar.isDate(day, inSameDayAs: store.selected)
        let holiday = store.weekEvents.contains { $0.isHoliday && $0.covers(day, calendar) }
        return Button { store.select(day) } label: {
            HStack(spacing: 5) {
                Text("\(calendar.component(.day, from: day))").font(.system(size: 15, weight: isToday ? .bold : .regular)).monospacedDigit()
                    .foregroundStyle(isToday ? .black : dayTint(calendar.component(.weekday, from: day), holiday))
                    .frame(width: 28, height: 21)
                    .background { if isToday { Capsule().fill(mustard) } else if isSelected { Capsule().strokeBorder(.ink.opacity(0.7), lineWidth: 1) } }
                Text(day, format: .dateTime.weekday(.abbreviated)).font(.system(size: 10.5)).foregroundStyle(dayTint(calendar.component(.weekday, from: day), holiday).opacity(0.85))
            }.frame(maxWidth: .infinity).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(day.formatted(.dateTime.month(.wide).day().weekday(.wide)))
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
                }.onTapGesture(count: 2) { store.beginEdit(event) }.help(event.title)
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
                    WeekBlock(block: block, height: height, isPast: block.event.end <= store.now) { store.beginEdit(block.event) }
                        .frame(width: slot - 1, height: height)
                        .offset(x: 2 + slot * CGFloat(block.column), y: (CGFloat(block.start) - CGFloat(hours.lowerBound)) * hourHeight + 1)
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

private struct WeekBlock: View {
    let block: WeekLayout.Block
    let height: CGFloat
    let isPast: Bool
    let open: () -> Void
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
        .onTapGesture(count: 2, perform: open).onHover { hovering = $0 }.opacity(isPast && !hovering ? 0.6 : 1).background(blockUnder, in: RoundedRectangle(cornerRadius: 5))
        .help([event.title, time, event.location ?? ""].filter { !$0.isEmpty }.joined(separator: "\n"))
        .accessibilityElement(children: .ignore).accessibilityLabel("\(event.title), \(time)").accessibilityAddTraits(.isButton).accessibilityAction(.default, open)
    }
}
