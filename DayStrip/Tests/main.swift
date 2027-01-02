import Foundation
var count = 0
func check(_ condition: Bool, _ name: String) { count += 1; if !condition { print("FAIL: \(name)"); exit(1) } }
var calendar = Calendar(identifier: .gregorian)
calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!; calendar.locale = Locale(identifier: "ja_JP"); calendar.firstWeekday = 1
func at(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 0, _ min: Int = 0, _ s: Int = 0) -> Date { calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min, second: s))! }
func event(_ id: String, _ a: Date, _ b: Date, all: Bool = false) -> DayEvent { DayEvent(id: id, title: id, start: a, end: b, isAllDay: all) }

// 月の表
let december = MonthGrid.days(of: at(2026, 12, 30), calendar)
check(december.count == 42 && december[0] == at(2026, 11, 29) && december[41] == at(2027, 1, 9), "2026年12月（日曜始まり）")
calendar.firstWeekday = 2
check(MonthGrid.days(of: at(2026, 12, 30), calendar)[0] == at(2026, 11, 30), "月曜始まり")
check(MonthGrid.days(of: at(2026, 11, 1), calendar)[6] == at(2026, 11, 1), "1日が日曜で月曜始まり")
check(MonthGrid.weekdaySymbols(calendar).map(\.weekday) == [2, 3, 4, 5, 6, 7, 1], "曜日の並び")
calendar.firstWeekday = 1
check(MonthGrid.weekdaySymbols(calendar).first?.symbol == "日", "日曜")

// 予定
let day = at(2026, 12, 30)
let night = event("night", at(2026, 12, 29, 22), at(2026, 12, 30, 1)), midnight = event("midnight", at(2026, 12, 29, 22), at(2026, 12, 30))
let holiday = event("holiday", at(2026, 12, 30), at(2026, 12, 30, 23, 59, 59), all: true), trip = event("trip", at(2026, 12, 28), at(2026, 12, 31, 23, 59, 59), all: true)
let morning = event("morning", at(2026, 12, 30, 9), at(2026, 12, 30, 10)), evening = event("evening", at(2026, 12, 30, 21), at(2026, 12, 30, 22)), instant = event("instant", at(2026, 12, 30), at(2026, 12, 30))
let tomorrow = event("tomorrow", at(2026, 12, 31, 8), at(2026, 12, 31, 9))
let all = [evening, tomorrow, morning, trip, midnight, night, holiday, instant]
check(Agenda.events(on: day, from: all, calendar).map(\.id) == ["trip", "holiday", "night", "instant", "morning", "evening"], "その日の予定と並び")
check(!holiday.covers(at(2026, 12, 31), calendar), "終日は翌日に出ない")
check(Agenda.next(after: at(2026, 12, 30, 9, 30), in: all, calendar)?.id == "evening", "次の予定")
check(Agenda.next(after: at(2026, 12, 30, 21), in: all, calendar) == nil, "明日の予定は「次」に出さない")

// 週の表
check(WeekLayout.days(containing: at(2026, 12, 30, 15), calendar).first == at(2026, 12, 27), "週の始まり")
let a = event("a", at(2026, 12, 30, 9), at(2026, 12, 30, 11)), b = event("b", at(2026, 12, 30, 10), at(2026, 12, 30, 12)), c = event("c", at(2026, 12, 30, 11), at(2026, 12, 30, 13)), d = event("d", at(2026, 12, 30, 13), at(2026, 12, 30, 13, 10))
let blocks = WeekLayout.blocks(on: day, from: [d, c, b, a, holiday], hours: 8..<23, calendar)
check(blocks.map(\.id) == ["a", "b", "c", "d"] && blocks.map(\.column) == [0, 1, 0, 0] && blocks.map(\.columns) == [2, 2, 2, 1], "重なりの並べ方")
check(blocks[3].end == 13.5, "短い予定の高さ")
let party = event("party", at(2026, 12, 30, 21), at(2026, 12, 31, 5)), dawn = event("dawn", at(2026, 12, 30, 7), at(2026, 12, 30, 8)), edge = event("edge", at(2026, 12, 30, 7, 30), at(2026, 12, 30, 9)), midnightCall = event("call", at(2026, 12, 30, 23), at(2026, 12, 31))
let mixed = [party, dawn, edge, midnightCall, holiday], next = at(2026, 12, 31)
let shownBlocks = WeekLayout.blocks(on: day, from: mixed, hours: 8..<23, calendar)
check(shownBlocks.map(\.id) == ["edge", "party"] && shownBlocks[0].start == 8 && shownBlocks[0].end == 9 && shownBlocks[1].end == 23, "8〜23時に収める")
check(WeekLayout.chips(on: day, from: mixed, hours: 8..<23, calendar).map(\.id) == ["holiday", "dawn", "call"], "時間帯の外の予定も消さない")
check(WeekLayout.blocks(on: next, from: mixed, hours: 8..<23, calendar).isEmpty && WeekLayout.chips(on: next, from: mixed, hours: 8..<23, calendar).isEmpty, "翌日の早朝への続きは出さない")

// マイルストーン
let tokyo = calendar.timeZone
func stone(_ day: String) -> Milestone { Milestone(id: day, day: day, title: day) }
check(stone("2027-01-05").days(from: at(2026, 12, 30, 23, 59), tokyo) == 6 && stone("2026-12-30").days(from: at(2026, 12, 30), tokyo) == 0, "あと何日")
check(Milestone.upcoming([stone("2027-01-05"), stone("2026-12-29"), stone("2026-12-30"), stone("x")], at(2026, 12, 30, 12), tokyo).map(\.id) == ["2026-12-30", "2027-01-05"], "近い順・過ぎたものは除く")
check(Milestone(stone("2027-01-05").dictionary) == stone("2027-01-05") && Milestone(["id": "a"]) == nil, "保存と読み込み")

// 天気
let json = """
{"current":{"time":"2026-12-30T06:00","temperature_2m":-0.4,"weather_code":65,"is_day":0},
"hourly":{"time":["2026-12-30T06:00","2026-12-30T07:00","2026-12-30T08:00","2026-12-30T09:00","2026-12-30T10:00","2026-12-30T11:00","2026-12-30T12:00"],"temperature_2m":[1,2,3,4,5,6,null],"weather_code":[0,0,0,2,0,0,0],"is_day":[0,0,1,1,1,1,1]},
"daily":{"time":["2026-12-30","2026-12-31","2027-01-01"],"weather_code":[2,63,null],"temperature_2m_max":[9.1,10,15],"temperature_2m_min":[-2.6,2.3,1.1],"precipitation_probability_max":[null,94,98]}}
"""
let weather = try Weather.parse(Data(json.utf8))
check(weather.sky == .heavyRain && !weather.isDay && weather.rainChance == nil, "現在の天気")
check(weather.hours.map(\.label) == ["9"] && weather.hours[0].sky == .partly, "3時間おき・欠けた値は飛ばす")
check(Weather.degrees(weather.temperature) == "0°" && Weather.degrees(weather.low) == "-3°", "気温の丸め")
func range(_ high: Double, _ low: Double) -> String { Weather(temperature: 8, sky: .clear, isDay: true, high: high, low: low, rainChance: nil, hours: [], days: []).compactRange }
check(range(9.1, 3.6) == "9-4" && range(5, -0.4) == "5-0" && weather.compactRange == "9/-3" && range(-1, -4) == "-1/-4", "閉じているときの最高-最低")
check(weather.days.count == 2 && weather.days[1].sky == .rain && weather.days[1].rainChance == 94 && Weather.dayCalendar.component(.weekday, from: weather.days[1].date) == 5, "日ごとの天気・欠けた日は飛ばす")
check(Weather.url(latitude: 0, longitude: 0).query!.contains("forecast_days=7"), "7日分を取る")
check((try? Weather.parse(Data("{\"error\":true}".utf8))) == nil, "エラーの返事")
check(Weather.url(latitude: 35.6895, longitude: 139.6917).query!.hasPrefix("latitude=35.69&longitude=139.69&"), "位置は丸めて送る")
let things = try TodayTask.parse(Data(#"{"ids":["a","b"],"names":["1","2"],"statuses":["open","completed"],"due":[0,null]}"#.utf8))
check(things.map(\.id) == ["a"] && things[0].due == Date(timeIntervalSince1970: 0), "Things：未完了だけ")
check((try? TodayTask.parse(Data(#"{"ids":["a","b"],"names":["1"],"statuses":["open","open"],"due":[null,null]}"#.utf8))) == nil, "Things：数が合わない返事は使わない")
let reminderNow = at(2026, 12, 30, 10)
let reminders = TodayTask.reminders([
    TodayTask(id: "allday", name: "b", due: at(2026, 12, 30), hasTime: false), TodayTask(id: "evening", name: "a", due: at(2026, 12, 30, 18), hasTime: true),
    TodayTask(id: "morning", name: "c", due: at(2026, 12, 30, 9), hasTime: true), TodayTask(id: "old", name: "d", due: at(2026, 12, 28), hasTime: false),
    TodayTask(id: "tomorrow", name: "e", due: at(2026, 12, 31), hasTime: false), TodayTask(id: "allday2", name: "a", due: at(2026, 12, 30), hasTime: false)], now: reminderNow, calendar)
check(reminders.map(\.id) == ["old", "morning", "evening", "allday2", "allday"], "リマインダー：過ぎたもの・時刻順・時刻なし、明日は除く")
check(reminders.map(\.due) == [at(2026, 12, 28), nil, nil, nil, nil] && reminders.map(\.time) == [nil, at(2026, 12, 30, 9), at(2026, 12, 30, 18), nil, nil], "リマインダー：日付は過ぎたものだけ、時刻は今日のものだけ")
check(WeekLayout.height(choice: nil, available: 700) == 505 && WeekLayout.height(choice: nil, available: 420) == 420 && WeekLayout.height(choice: 640, available: 700) == 640, "週の表の高さ：初期値・小さい画面・選んだ高さ")
do {
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    func at(_ minutes: Double, _ title: String, allDay: Bool = false, id: String? = nil) -> DayEvent { DayEvent(id: id ?? title, title: title, start: now.addingTimeInterval(minutes * 60), end: now.addingTimeInterval(minutes * 60 + 3600), isAllDay: allDay) }
    let list = [at(5, "ちょうど"), at(5.1, "まだ"), at(2, "過ぎた"), at(0, "開始"), at(-3, "開始後"), at(3, "終日", allDay: true), at(5, "ちょうど", id: "写し")]
    check(Reminder.due(list, at: now, done: []) { _ in 5 }.map(\.id) == ["ちょうど", "過ぎた"], "リマインド：〓分前から開始まで・終日と重複を除く")
    check(Reminder.due(list, at: now, done: ["ちょうど", "過ぎた"]) { _ in 5 }.isEmpty, "リマインド：一度だけ")
    let own = [at(30, "30分前"), at(30, "設定どおり"), at(4, "なし"), at(4, "3分前")], table = ["30分前": 30, "なし": 0, "3分前": 3]
    check(Reminder.due(own, at: now, done: []) { Reminder.effective(table[$0.title], standard: 5) }.map(\.title) == ["30分前"], "リマインド：予定ごとの分")
    check(Reminder.time(start: now, own: 60, standard: 5) == now.addingTimeInterval(-3600) && Reminder.time(start: now, own: nil, standard: 5) == now.addingTimeInterval(-300) && Reminder.time(start: now, own: 0, standard: 5) == nil, "リマインド：出る時刻")
    check(["60", "６０", " 7 ", "0", "999", "99999999999999999999"].map(Reminder.typed) == [60, 60, 7, 0, 120, 120] && ["", "abc", "-5", "1.5"].map(Reminder.typed) == [nil, nil, nil, nil], "リマインド：数字の入力")
    check(Reminder.minutes(nil) == 0 && Reminder.minutes(-3) == 0 && Reminder.effective(nil, standard: 0) == nil && Reminder.effective(0, standard: 5) == nil && Reminder.effective(10, standard: 0) == 10 && Reminder.effective(nil, standard: 5) == 5 && Reminder.minutes(999) == 120 && Reminder.minutes(30) == 30, "リマインド：分の範囲")
    check(Reminder.minutesLeft(until: now.addingTimeInterval(298), at: now) == 5 && Reminder.minutesLeft(until: now.addingTimeInterval(-1), at: now) == 0, "リマインド：残りの分")
}
check(CompactMode.date.next == .range && CompactMode.range.next == .until && CompactMode.until.next == .date && CompactMode.title.next == .date, "閉じているときの表示の切り替え")
let bottom = BottomLayout.widths(nil, count: 3, total: 988)
check(bottom.map { ($0 * 7 / 972).rounded() } == [2, 2, 3] && abs(bottom.reduce(0, +) - 972) < 0.01 && BottomLayout.widths(nil, count: 2, total: 988) == [490, 490] && BottomLayout.widths([1], count: 1, total: 988) == [988], "下の段の幅：2:2:3、2つなら半分ずつ")
let widened = BottomLayout.moved(bottom, edge: 1, by: 60)
check(widened[0] == bottom[0] && abs(widened[1] - bottom[1] - 60) < 0.01 && abs(widened.reduce(0, +) - 972) < 0.01 && zip(BottomLayout.widths(widened, count: 3, total: 988), widened).allSatisfy { abs($0 - $1) < 0.01 }, "下の段の幅：境目を動かす・保存した幅に戻る")
check(abs(BottomLayout.moved(bottom, edge: 0, by: -999)[0] - 170) < 0.01 && abs(BottomLayout.moved(bottom, edge: 1, by: 999)[2] - 170) < 0.01 && BottomLayout.moved(bottom, edge: 2, by: 50) == bottom, "下の段の幅：最小の幅")
check(BottomLayout.widths([1, 1], count: 3, total: 988) == bottom && BottomLayout.widths([0, 1, 1], count: 3, total: 988) == bottom && BottomLayout.widths([1, 50, 50], count: 3, total: 988) == bottom, "下の段の幅：使えない値は初期値")
check(BottomLayout.columns(988) == 3 && BottomLayout.columns(490) == 2 && BottomLayout.columns(277) == 1 && BottomLayout.columns(170) == 1, "タスクの列の数")
check(WeekLayout.height(choice: 900, available: 700) == 700 && WeekLayout.height(choice: 10, available: 700) == 300 && WeekLayout.height(choice: 900, available: 200) == 300, "週の表の高さ：画面と最小の範囲に収める")
var jst = Calendar(identifier: .gregorian); jst.timeZone = TimeZone(identifier: "Asia/Tokyo")!
let draftDay = jst.date(from: DateComponents(year: 2026, month: 12, day: 31, hour: 15))!
var draft = EventDraft(title: " ", day: draftDay, startMinute: 21 * 60, endMinute: 5 * 60, calendarID: "a")
check(!draft.isValid, "件名が空なら追加できない")
draft.title = "朝まで"
check(draft.isValid && draft.interval(jst)! == (jst.date(from: DateComponents(year: 2026, month: 12, day: 31, hour: 21))!, jst.date(from: DateComponents(year: 2027, month: 1, day: 1, hour: 5))!), "終わりが早い時刻なら翌日（年またぎ）")
draft.endMinute = 21 * 60
check(!draft.isValid && draft.interval(jst) == nil, "長さ0は追加できない")
draft.isAllDay = true
check(draft.isValid && draft.interval(jst)!.start == jst.startOfDay(for: draftDay) && draft.interval(jst)!.end == jst.startOfDay(for: draftDay), "終日")
draft.calendarID = nil
check(!draft.isValid, "保存先がなければ追加できない")
func editing(_ a: Date, _ b: Date, all: Bool = false, _ edit: EditTarget = EditTarget(eventID: "x", start: Date())) -> EventDraft {
    var e = event("無題", a, b, all: all); e.calendarID = "a"; e.edit = edit; return EventDraft(editing: e, untitled: "無題", calendar)! }
func same(_ d: EventDraft, _ a: Date, _ b: Date) -> Bool { d.interval(calendar).map { $0.start == a && $0.end == b } ?? false }
check(same(editing(at(2026, 12, 30, 9), at(2026, 12, 30, 10, 30)), at(2026, 12, 30, 9), at(2026, 12, 30, 10, 30)), "編集：同じ日")
let overnight = editing(at(2026, 12, 31, 21), at(2027, 1, 1, 5))
check(overnight.extraDays == 0 && same(overnight, at(2026, 12, 31, 21), at(2027, 1, 1, 5)), "編集：朝まで")
let long = editing(at(2026, 12, 30, 9), at(2027, 1, 2, 18)), overDays = editing(at(2026, 12, 30, 21), at(2027, 1, 2, 5)), whole = editing(at(2026, 12, 30, 9), at(2026, 12, 31, 9)), toMidnight = editing(at(2026, 12, 30, 22), at(2026, 12, 31))
check(long.extraDays == 3 && same(long, at(2026, 12, 30, 9), at(2027, 1, 2, 18)) && overDays.extraDays == 2 && same(overDays, at(2026, 12, 30, 21), at(2027, 1, 2, 5)), "編集：何日か続く予定の長さを保つ")
check(whole.isValid && same(whole, at(2026, 12, 30, 9), at(2026, 12, 31, 9)) && same(toMidnight, at(2026, 12, 30, 22), at(2026, 12, 31)), "編集：ちょうど24時間・0:00まで")
for end in [at(2027, 1, 1, 23, 59, 59), at(2027, 1, 2)] { let d = editing(at(2026, 12, 30), end, all: true); check(d.extraDays == 2 && same(d, at(2026, 12, 30), at(2027, 1, 1)), "編集：3日間の終日") }
check(editing(at(2026, 12, 30), at(2026, 12, 30, 23, 59, 59), all: true).extraDays == 0 && overnight.title.isEmpty && overnight.isValid, "編集：1日の終日・件名のない予定")
check(!editing(at(2026, 12, 30, 9), at(2026, 12, 30, 10), EditTarget(eventID: "x", start: Date(), lock: .invited)).canSubmit && EventDraft(editing: event("x", Date(), Date()), untitled: "", calendar) == nil, "編集：できない予定")
let moment = editing(at(2026, 12, 30, 9), at(2026, 12, 30, 9)); check(moment.canSubmit && same(moment, at(2026, 12, 30, 9), at(2026, 12, 30, 9)), "編集：長さ0の予定")
check(!EditTarget(eventID: "x", start: Date(), isRecurring: true).canMove && EditTarget(eventID: "x", start: Date()).canMove, "編集：繰り返しはカレンダーを移さない")
func drag(_ a: CGFloat, _ b: CGFloat) -> [Int] { let r = EventDraft.minutes(from: a, to: b, hourHeight: 24, hours: 8..<23); return [r.start, r.end] }
check(drag(0, 0) == [480, 540] && drag(37, 38) == [570, 630], "クリックは30分刻みで1時間")
check(drag(24, 70) == [540, 660] && drag(70, 24) == [540, 660], "ドラッグは上下どちらからでも")
check(drag(359, 359) == [1350, 1410] && drag(-50, 900) == [480, 1380], "表の端に収める")
// 予定のドラッグ
func clock(_ d: Date) -> String { let c = calendar.dateComponents([.day, .hour, .minute], from: d); return "\(c.day!) \(c.hour!):\(c.minute!)" }
func move(_ e: DayEvent, _ minutes: Double, _ days: Int = 0) -> [String] { EventMove.moved(e, minutes: minutes, days: days, hours: 8..<23, calendar).map { [clock($0.start), clock($0.end)] } ?? [] }
func size(_ e: DayEvent, _ minutes: Double) -> [String] { EventMove.resized(e, minutes: minutes, hours: 8..<23, calendar).map { [clock($0.start), clock($0.end)] } ?? [] }
let lesson = event("x", at(2026, 12, 30, 10, 10), at(2026, 12, 30, 11, 10)), allNight = event("y", at(2026, 12, 30, 21), at(2026, 12, 31, 5))
check(move(lesson, 22) == ["30 10:30", "30 11:30"] && move(lesson, -30) == ["30 9:45", "30 10:45"], "ドラッグ：15分刻み")
check(move(lesson, 5, 2) == ["1 10:10", "1 11:10"] && move(lesson, 5) == ["30 10:10", "30 11:10"], "ドラッグ：横だけなら時刻を保つ（年またぎ）")
check(move(lesson, -900) == ["30 8:0", "30 9:0"] && move(lesson, 9000) == ["30 22:45", "30 23:45"], "ドラッグ：表の外へ出さない")
check(move(allNight, 60) == ["30 22:0", "31 6:0"], "ドラッグ：日をまたぐ長さを保つ")
check(move(event("z", at(2026, 12, 30, 7), at(2026, 12, 30, 9)), -60) == ["30 7:0", "30 9:0"], "ドラッグ：もとから早い予定")
check(size(lesson, 20) == ["30 10:10", "30 11:30"] && size(lesson, -300) == ["30 10:10", "30 10:25"] && size(lesson, 9000) == ["30 10:10", "30 23:0"], "下端：長さ、最短15分、表の終わりまで")
check(size(allNight, 30).isEmpty && !EventMove.canResize(event("m", at(2026, 12, 30, 9), at(2026, 12, 30, 9)), hours: 8..<23, calendar), "下端：日をまたぐ予定・長さ0の予定は対象外")
// 時間帯の設定
check(WeekLayout.hours(start: nil, end: nil) == 8..<23 && WeekLayout.hours(start: 9, end: 18) == 9..<18 && WeekLayout.hours(start: 0, end: 24) == 0..<24, "時間帯：初期値と設定")
check(WeekLayout.hours(start: 18, end: 9) == 8..<23 && WeekLayout.hours(start: -1, end: 30) == 8..<23, "時間帯：正しくない値は初期値")
let dinner = event("e", at(2026, 12, 30, 19), at(2026, 12, 30, 20)), late = event("l", at(2026, 12, 30, 22), at(2026, 12, 31)), eve = at(2026, 12, 30)
check(WeekLayout.chips(on: eve, from: [dinner, lesson], hours: 8..<18, calendar).map(\.id) == [dinner.id] && WeekLayout.blocks(on: eve, from: [dinner, lesson], hours: 8..<18, calendar).map(\.id) == [lesson.id], "時間帯：18時までなら夜の予定は日付の下")
check(WeekLayout.blocks(on: eve, from: [late], hours: 0..<24, calendar).first?.end == 24 && WeekLayout.chips(on: eve, from: [late], hours: 0..<24, calendar).isEmpty, "時間帯：24時間")
check(EventMove.canResize(late, hours: 0..<24, calendar) && !EventMove.canResize(late, hours: 8..<23, calendar), "時間帯：0:00までの予定の下端")
check(EventMove.resized(late, minutes: -60, hours: 0..<24, calendar).map { clock($0.end) } == "30 23:0" && EventMove.resized(lesson, minutes: 9000, hours: 0..<24, calendar).map { clock($0.end) } == "31 0:0", "時間帯：24:00まで伸ばす・戻す")
calendar.firstWeekday = 4
check(calendar.component(.weekday, from: WeekLayout.days(containing: eve, calendar)[0]) == 4 && MonthGrid.weekdaySymbols(calendar)[0].weekday == 4, "週の始まり：水曜")
calendar.firstWeekday = 1
var finished = TodayTask(id: "b", name: "b"); finished.isDone = true
let rest = ["a", "c"].map { TodayTask(id: $0, name: $0) }
check(TodayTask.merge(rest, done: [(1, finished)]).map(\.id) == ["a", "b", "c"] && TodayTask.merge([], done: [(1, finished)]).map(\.id) == ["b"], "完了：元の位置に残す")
check(TodayTask.merge([TodayTask(id: "b", name: "b")], done: [(0, finished)]).count == 1, "完了：二重に出さない")
// オンライン会議
func meeting(_ texts: String?...) -> String? { MeetingLink.find(in: texts)?.absoluteString }
check(meeting(nil, "会議室", "参加：https://us02web.zoom.us/j/123?pwd=a.1）です") == "https://us02web.zoom.us/j/123?pwd=a.1", "会議：Zoom、日本語の文の中")
check(meeting(#"<a href="https://example.com/">x</a> <a href="https://teams.microsoft.com/l/meetup-join/19%3a/0?a=1&amp;b=2">"#) == "https://teams.microsoft.com/l/meetup-join/19%3a/0?a=1&b=2", "会議：HTML のメモ、ほかのリンクは飛ばす")
check(meeting("https://meet.google.com/abc-defg-hij.") == "https://meet.google.com/abc-defg-hij" && meeting("https://company.webex.com/meet/taro") != nil && meeting("https://facetime.apple.com/join#v=1") != nil, "会議：Meet・Webex・FaceTime")
check(meeting("https://zoom.us.example.com/j/1", "https://evilzoom.us/j/1", "https://zoom.us@example.com/j/1", "http://zoom.us/j/1", "https://zoom.us/pricing", "https://meet.google.com/", nil) == nil, "会議：似た別のサイト・会議でないページは出さない")
check(weather.day(at(2026, 12, 31, 23), calendar)?.sky == .rain && weather.day(at(2026, 12, 29), calendar) == nil && weather.day(at(2027, 1, 1), calendar) == nil, "日付から天気を探す")
// 天気の記録
func reply(_ today: String, _ codes: [Int], _ days: [String]) -> Weather { try! Weather.parse(Data("""
{"current":{"time":"\(today)T10:30","temperature_2m":5,"weather_code":0,"is_day":1},"hourly":{"time":[],"temperature_2m":[],"weather_code":[],"is_day":[]},
"daily":{"time":\(days),"weather_code":\(codes),"temperature_2m_max":\(codes),"temperature_2m_min":\(codes),"precipitation_probability_max":\(codes)}}
""".utf8)) }
let first = reply("2026-12-30", [61, 2, 63], ["2026-12-29", "2026-12-30", "2026-12-31"])
check(first.days.map(\.id) == [0, 1] && first.past.count == 1 && first.high == 2 && first.rainChance == 2 && first.day(at(2026, 12, 30), calendar)?.sky == .partly, "過ぎた日が付いても、今日は今日のまま")
let log1 = WeatherLog.merged([:], first, place: "東京", latitude: 35.69, longitude: 139.69)
check(log1.keys.sorted() == ["2026-12-30"] && log1["2026-12-30"]?.sky == "partly", "記録：始めた日より前と、先の予報は残さない")
let second = reply("2027-01-01", [61, 71, 0], ["2026-12-30", "2026-12-31", "2027-01-01"])
let log2 = WeatherLog.merged(log1, second, place: "東京", latitude: 35.69, longitude: 139.69), log3 = WeatherLog.merged(log1, second, place: "大阪", latitude: 34.69, longitude: 135.5)
check(log2.mapValues(\.sky) == ["2026-12-30": "rain", "2026-12-31": "snow", "2027-01-01": "clear"], "記録：過ぎた日は実績で確定、使わなかった日も補う")
check(log3["2026-12-30"] == log1["2026-12-30"] && log3["2027-01-01"]?.place == "大阪", "記録：場所を変えても、前の場所の日は変えない")
// 服装の記録
do {
    func outfit(_ id: String, _ day: String, _ wear: String, _ people: String) -> Outfit { var o = Outfit(id: id, day: day); o.wear = wear; o.people = people; return o }
    let list = [outfit("a", "2027-01-02", "紺のジャケット", "B子、A太"), outfit("b", "2026-12-20", "黒のコート", " A太 ,A太"), outfit("c", "2027-01-01", "セーター", "")]
    func ids(_ byPerson: Bool, _ query: String = "") -> [String] { OutfitRow.rows(list, byPerson: byPerson, query: query, order: OutfitRow.order(byPerson: byPerson)).map { $0.person + ":" + $0.item.id } }
    check(list[1].names == ["A太"] && outfit("x", "", "", "ジョン・スミス，C\nD").names == ["ジョン・スミス", "C", "D"], "服装：名前の区切り、空白と重複を除く、「・」では分けない")
    check(ids(true) == ["A太:a", "A太:b", "B子:a", ":c"], "服装：人ごとに新しい順、会った人なしは最後")
    check(ids(false) == ["B子、A太:a", ":c", "A太:b"], "服装：日付順は1回の外出で1行")
    check(ids(true, "A太") == ["A太:a", "A太:b"] && ids(true, "セーター") == [":c"], "服装：名前・服装で検索")
    check(Outfit.known(list) == ["A太", "B子"], "服装：よく会う人から順に")
    var added = list[0]; added.addPerson("A太"); added.addPerson("C")
    check(added.names == ["B子", "A太", "C"], "服装：名前のボタンで追加、重複しない")
    check((try? JSONDecoder().decode([Outfit].self, from: JSONEncoder().encode(list))) == list, "服装：保存して読み直しても同じ")
    let old = try? JSONDecoder().decode([Outfit].self, from: Data(#"[{"id":"a","day":"2027-01-02","wear":"紺","people":"A太","place":""}]"#.utf8))
    check(old?.first?.wear == "紺" && old?.first?.photos == [] && old?.first?.deleted == false, "服装：1.47 までの記録を読める")
    check(Outfit.previous(list, with: "A太", before: list[0]).map(\.id) == ["b"] && Outfit.previous(list, with: "A太", before: list[1]).isEmpty, "服装：前に会ったときの記録は、この記録より前の日だけ")

    // まとめる規則
    func at(_ item: Outfit, _ time: Double, _ photos: [String] = []) -> Outfit { var item = item; item.updated = Date(timeIntervalSinceReferenceDate: time); item.photos = photos; return item }
    let phone = at(outfit("a", "2027-01-02", "iPhoneで直した", "A太"), 20, ["p1"]), mac = at(outfit("a", "2027-01-02", "Macで直した", "A太"), 10, ["p2"])
    let both = OutfitMerge.merged(phone, mac)
    check(both.wear == "iPhoneで直した" && both.photos == ["p1", "p2"] && OutfitMerge.merged(mac, phone) == both && OutfitMerge.merged(both, mac) == both, "同期：新しい編集を採り、写真は両方残し、どちらの順でも同じ")
    var noPhoto = at(phone, 30, ["p1"]); noPhoto.removePhoto("p1")
    check(OutfitMerge.merged(noPhoto, phone).photos == [] && OutfitMerge.merged(phone, noPhoto).removedPhotos == ["p1"], "同期：削除した写真は戻らない")
    var gone = at(phone, 40, ["p1"]); gone.erase()
    check(OutfitMerge.merged([mac], [gone]).first.map { $0.deleted && $0.photos.isEmpty && $0.wear.isEmpty && $0.removedPhotos == ["p1", "p2"] } == true, "同期：削除した記録は戻らず、内容と写真も残さない")
    let tie = at(outfit("a", "2027-01-02", "別", "A太"), 20)
    check(OutfitMerge.merged(phone, tie) == OutfitMerge.merged(tie, phone), "同期：同じ時刻でも結果が分かれない")
    check(OutfitMerge.isSafe("20270102-AB") && !OutfitMerge.isSafe("../a") && !OutfitMerge.isSafe("") && !OutfitMerge.isSafe("あ"), "同期：フォルダーの外を指す名前を使わない")
}
// 2台の間のやりとり。一時フォルダーを iCloud に見立てる
do {
    let base = FileManager.default.temporaryDirectory.appendingPathComponent("daystrip-sync-" + UUID().uuidString), cloud = base.appendingPathComponent("cloud")
    defer { try? FileManager.default.removeItem(at: base) }
    let phone = OutfitStore(home: base.appendingPathComponent("phone"), folder: { cloud }), mac = OutfitStore(home: base.appendingPathComponent("mac"), folder: { cloud })
    func round() async { await phone.syncNow(); await mac.syncNow(); await phone.syncNow() }
    let id = phone.add(); phone.update(id) { $0.wear = "紺"; $0.people = "A太" }
    let saved = phone.addPhoto(Data("jpeg".utf8), to: id)
    await round()
    let there = mac.items.first, photo = there?.photos.first ?? "", macPhoto = mac.photoURL(photo)
    check(saved && there?.wear == "紺" && macPhoto.flatMap { try? Data(contentsOf: $0) } == Data("jpeg".utf8), "同期：iPhoneの記録と写真がMacに届く")
    mac.update(id) { $0.place = "銀座" }; await round()
    let back = phone.items.first
    check(back?.place == "銀座" && back?.photos == [photo], "同期：Macの編集がiPhoneに届く")
    let stamp = { try? FileManager.default.attributesOfItem(atPath: cloud.appendingPathComponent(id + ".json").path)[.modificationDate] as? Date }
    let before = stamp(); await round(); check(stamp() == before, "同期：変わりがなければ書き込まない")
    let reopened = OutfitStore(home: base.appendingPathComponent("mac"), folder: { nil }).items
    check(reopened.first?.place == "銀座", "同期：iCloudが使えなくても、端末の中の記録で開ける")
    try? FileManager.default.removeItem(at: cloud); await round()
    let kept = phone.items.count, refilled = FileManager.default.fileExists(atPath: cloud.appendingPathComponent(photo + ".jpg").path)
    check(kept == 1 && refilled, "同期：iCloudのフォルダーが消えても、記録を消さずに送り直す")
    try? Data("壊れた".utf8).write(to: cloud.appendingPathComponent(id + ".json")); await mac.syncNow()
    let state = mac.sync, broken = try? String(contentsOf: cloud.appendingPathComponent(id + ".json"), encoding: .utf8)
    check(state == .failed && broken == "壊れた", "同期：読めないファイルは上書きせず、失敗と表示する")
    try? FileManager.default.removeItem(at: cloud.appendingPathComponent(id + ".json")); await round()
    mac.remove(id); await round()
    let left = phone.items.isEmpty, phonePhoto = phone.photoURL(photo)
    check(left && !FileManager.default.fileExists(atPath: cloud.appendingPathComponent(photo + ".jpg").path) && phonePhoto.map { !FileManager.default.fileExists(atPath: $0.path) } == true, "同期：削除すると、もう一方とiCloudの写真も消える")
    let blank = phone.add(); phone.removeIfBlank(blank)
    let none = phone.items.isEmpty; check(none, "服装：何も入れない記録は残さない")
}
// 体重の記録
do {
    // 会社の番号2＋前置き6＋0xCF から13バイト。60.50kg = 6050 = 0x17A2
    func raw(_ state: UInt8) -> Data { Data([0xFF, 0xFF, 1, 2, 3, 4, 5, 6, 0xCF, 0, 0, 0xA2, 0x17, 0, 0, 0, 0, state, 0, 0, 0]) }
    check(ScalePacket(raw(0)) == ScalePacket(kg: 60.5, isFinal: true) && ScalePacket(raw(1)) == ScalePacket(kg: 60.5, isFinal: false), "体重：決まった値と途中の値を読む")
    check(ScalePacket(raw(0).dropLast()) == nil && ScalePacket(Data(repeating: 0, count: 21)) == nil && ScalePacket(Data()) == nil, "体重：形の異なるものは読まない")
    check(ScalePacket.isScale("eufy T9148") && !ScalePacket.isScale("eufy T9140") && !ScalePacket.isScale(nil), "体重：機種名")
    func run(_ steps: [(Double, Bool, Double)], last: Double?) -> [Double] {
        var w = WeighIn(), last = last, out: [Double] = []
        for (kg, final, time) in steps { if let v = w.handle(ScalePacket(kg: kg, isFinal: final), at: Date(timeIntervalSince1970: time), last: last) { out.append(v); last = v } }
        return out
    }
    check(run([(30, false, 0), (60.5, false, 1), (60.5, true, 2), (60.5, true, 3), (60.5, true, 9)], last: nil) == [60.5], "体重：1回の計測で1件")
    check(run([(60.5, false, 1), (60.5, true, 2)], last: 60.5) == [60.5] && run([(60.5, true, 2)], last: 60.5) == [], "体重：測れば前と同じ値でも記録、残りの知らせは記録しない")
    check(run([(60.5, true, 0), (60.5, true, 100)], last: 61) == [60.5], "体重：途中を受け取れなくても記録、あとの残りは記録しない")
    check(run([(50, false, 0), (60.5, true, 1), (40, false, 10), (60.3, true, 12)], last: nil) == [60.5, 60.3] && run([(5, false, 0), (5, true, 1)], last: nil) == [], "体重：続けて測った分、軽すぎるもの")
    let old = WeightRecord(date: Date(), kg: 60)
    check(WeighIn.isUsual(65, last: old) && !WeighIn.isUsual(66, last: old) && WeighIn.isUsual(90, last: nil), "体重：5kgを超えて異なるものは確かめる")
    check(WeightRecord.parse("６０．５") == 60.5 && WeightRecord.parse("6") == nil && WeightRecord.parse("abc") == nil, "体重：手での入力")
}
// eufy Life からの取り込み
do {
    let json = """
    {"res_code":1,"data":[
      {"customer_id":"me","create_time":1000000,"update_time":1900000,"scale_data":{"weight":605,"body_fat":20.5,"muscle_mass":45.2,"bmi":22,"water":55.3,"bone_mass":2.9,"bmr":1480,"body_age":40,"visceral_fat":8}},
      {"customer_id":"me","create_time":0,"update_time":2000000,"scale_data":{"weight":610,"body_fat":0}},
      {"customer_id":"you","create_time":1500000,"scale_data":{"weight":480}},
      {"customer_id":"me","create_time":3000000,"scale_data":{"weight":0}}, {"customer_id":"me","create_time":3000000}]}
    """
    let reply = CloudWeight.parse(Data(json.utf8)), all = reply?.records ?? [], mine = all.filter { $0.customer == "me" }
    check(reply?.ok == true && all.count == 3 && mine.first?.kg == 60.5 && mine.first?.date == Date(timeIntervalSince1970: 1_000_000) && mine.first?.body == BodyValues(fat: 20.5, muscle: 45.2, bmi: 22, water: 55.3, bone: 2.9, bmr: 1480, age: 40, visceral: 8), "eufy：記録を読む、測った時刻を使う")
    check(mine.last?.body.isEmpty == true && mine.last?.date == Date(timeIntervalSince1970: 2_000_000), "eufy：0は測れなかったもの、時刻がなければ更新の時刻")
    check(CloudWeight.parse(Data(#"{"res_code":401}"#.utf8))?.ok == false && CloudWeight.parse(Data("<html>".utf8)) == nil && CloudWeight.parse(Data(#"{"res_code":1,"data":null}"#.utf8))?.records.isEmpty == true, "eufy：無効なトークン、読めない返事、0件")
    check(EufyProfile.list(all).map(\.id) == ["me", "you"] && EufyProfile.list(all).first?.kg == 61, "eufy：人ごとの最新の記録")
    let local = WeightRecord(date: Date(timeIntervalSince1970: 1_000_120), kg: 60.45)
    let once = WeightMerge.merged([local], mine, removed: [])
    check(once.count == 2 && once[0].id == local.id && once[0].kg == 60.45 && once[0].body?.fat == 20.5 && once[1].body == nil, "eufy：同じ計測は Bluetooth の記録にまとめる")
    check(WeightMerge.merged(once, mine, removed: []) == once, "eufy：もう一度取り込んでも増えない")
    check(WeightMerge.merged([WeightRecord(date: local.date, kg: 62)], mine, removed: []).count == 3, "eufy：体重の異なるものは別の計測")
    check(WeightMerge.merged([once[0]], mine, removed: [RemovedWeight(cloud: once[1].cloud, date: once[1].date, kg: once[1].kg)]).count == 1 && WeightMerge.merged([], mine, removed: [RemovedWeight(cloud: nil, date: local.date, kg: local.kg)]).count == 1, "eufy：削除した記録は戻さない")
    check((try? JSONDecoder().decode(WeightRecord.self, from: Data(#"{"id":"a","date":0,"kg":60}"#.utf8)))?.body == nil && (try? JSONDecoder().decode(WeightRecord.self, from: JSONEncoder().encode(once[0]))) == once[0], "eufy：前の版の記録も読める")
}
// 近似曲線
do {
    func day(_ d: Double) -> Date { Date(timeIntervalSince1970: d * 86400) }
    let line = TrendCurve.points((0..<30).map { (day(Double($0)), 60 + Double($0) * 0.1) }, count: 30)
    check(line.count == 30 && line.enumerated().allSatisfy { abs($1.value - (60 + Double($0) * 0.1)) < 1e-6 }, "近似曲線：まっすぐな増減は、そのまま通る")
    let noisy = TrendCurve.points((0..<60).map { (day(Double($0)), $0 % 2 == 0 ? 59 : 61) })
    check(noisy.first?.date == day(0) && noisy.last?.date == day(59) && noisy.allSatisfy { abs($0.value - 60) < 0.3 }, "近似曲線：日ごとの上下をならす")
    check(TrendCurve.points([(day(0), 60), (day(1), 61)]).isEmpty && TrendCurve.points([(day(0), 60), (day(0), 61), (day(0), 62)]).isEmpty, "近似曲線：記録が足りなければ出さない")
    check(TrendCurve.points([(day(0), 60), (day(0), 60), (day(400), 64)]).allSatisfy { $0.value.isFinite && (59...65).contains($0.value) }, "近似曲線：間があいても乱れない")
}
// 修飾キーの2度押し。(キー, 時刻, 操作の累計)
func taps(_ steps: [(ModifierDoubleTap.Keys, Double, UInt32)]) -> [Bool] { var s = ModifierDoubleTap(); return steps.map { s.handle($0.0, time: $0.1, activity: $0.2) } }
check(taps([(.target, 0, 5), (.none, 0.1, 5), (.target, 0.25, 5), (.none, 0.35, 5)]) == [false, false, false, true], "2度押し：2回目を離したとき")
check(!taps([(.target, 0, 5), (.none, 0.1, 6), (.target, 0.2, 6), (.none, 0.3, 7)]).contains(true), "2度押し：⌃C を2回は数えない")
check(!taps([(.target, 0, 5), (.none, 0.1, 5), (.target, 0.2, 5), (.none, 0.3, 6)]).contains(true) && !taps([(.target, 0, 5), (.none, 0.1, 5), (.target, 0.2, 6), (.none, 0.3, 6)]).contains(true), "2度押し：2回目が ⌃C・間に文字を打ったときは数えない")
check(!taps([(.target, 0, 5), (.none, 0.1, 5), (.target, 0.6, 5), (.none, 0.7, 5)]).contains(true) && !taps([(.target, 0, 5), (.none, 0.6, 5), (.target, 0.7, 5), (.none, 0.8, 5)]).contains(true), "2度押し：間があく・長く押すときは数えない")
check(!taps([(.target, 0, 5), (.other, 0.05, 5), (.target, 0.1, 5), (.none, 0.15, 5), (.target, 0.2, 5), (.none, 0.3, 5)]).contains(true), "2度押し：ほかの修飾キーが混ざったら数えない")
check(taps([(.target, 0, 5), (.none, 0.1, 5), (.target, 0.2, 5), (.none, 0.3, 5), (.target, 0.4, 5), (.none, 0.5, 5)]).filter { $0 }.count == 1, "2度押し：3回押しても1回だけ")
// Things の日時つきの追加
do {
    var tokyo = Calendar(identifier: .gregorian); tokyo.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    func at(_ text: String) -> Date { ISO8601DateFormatter().date(from: text + "+09:00")! }
    check(ThingsLink.add("A&B+C #1 請求", at: at("2027-01-05T18:00:00"), tokyo.timeZone)?.absoluteString == "things:///add?title=A%26B%2BC%20%231%20%E8%AB%8B%E6%B1%82&when=2027-01-05@18:00&reveal=false", "Things：日時つきのURL")
    check(ThingsLink.add("x", at: at("2027-01-05T09:05:00"), tokyo.timeZone)?.absoluteString.contains("when=2027-01-05@09:05") == true, "Things：時刻は2桁")
    check(ThingsLink.firstTime(after: at("2027-01-01T14:20:00"), tokyo) == at("2027-01-01T15:00:00") && ThingsLink.firstTime(after: at("2027-12-31T23:30:00"), tokyo) == at("2028-01-01T00:00:00"), "Things：初めは次の正時")
    check(ThingsLink.moved(at("2027-01-05T18:30:00"), to: at("2027-01-02T09:00:00"), tokyo) == at("2027-01-02T18:30:00"), "Things：日付だけを変える")
}
// 移動
check(Travel.best(["押上(スカイツリー前)駅", "上野駅"], for: "東京駅", stations: true) == nil && Travel.best(["高座渋谷駅", "渋谷駅"], for: "渋谷", stations: true) == 1 && Travel.best(["押上(スカイツリー前)駅"], for: "押上", stations: true) == 0 && Travel.best(["渋谷区役所 - 1番のりば"], for: "渋谷区役所", stations: true) == nil, "移動：駅は名前の一致")
check(Travel.best(["NTT幕張ビル2階"], for: "渋谷で打ち合わせ", stations: false) == nil && Travel.best(["宇田川町1-1"], for: "東京都渋谷区宇田川町１-１", stations: false) == 0 && Travel.best(["XYZ"], for: "存在しない場所の名前xyz", stations: false) == nil && Travel.best(["渋谷ヒカリエ"], for: "渋谷ヒカリエ 8階", stations: false) == 0 && Travel.best(["駅"], for: "東京駅", stations: false) == nil, "移動：場所は関係のないものを使わない")
check(Travel.best(["Oshiage 'SKYTREE' Station", "Tokyo Station"], for: "東京駅", stations: true) == 1 && Travel.best(["Akihabara Station"], for: "秋葉原", stations: true) == 0 && Travel.best(["Shimbashi Station"], for: "新橋駅", stations: true) == 0 && Travel.best(["Shibuya Station"], for: "渋谷", stations: true) == 0 && Travel.best(["Ueno Station"], for: "渋谷", stations: true) == nil && Travel.best(["XYZ"], for: "存在しない場所の名前xyz", stations: false) == nil, "移動：英語で返った駅名を読みで照合")
do {
    let suite = "test.daystrip.home", defaults = UserDefaults(suiteName: suite)!; defaults.removePersistentDomain(forName: suite)
    let none = Travel.firstOrigin(defaults); defaults.set("上野駅", forKey: "travelOrigin"); let last = Travel.firstOrigin(defaults)
    defaults.set(" 東京駅 ", forKey: Travel.homeKey); let home = Travel.firstOrigin(defaults); defaults.set(" ", forKey: Travel.homeKey)
    check(none == "" && last == "上野駅" && home == "東京駅" && Travel.firstOrigin(defaults) == "上野駅", "移動：出発は最寄駅、なければ前の駅")
    defaults.removePersistentDomain(forName: suite)
}
check(Travel.minutes(from: Date(timeIntervalSince1970: 0), to: Date(timeIntervalSince1970: 1859)) == 30 && Travel.minutes(from: Date(timeIntervalSince1970: 50), to: Date(timeIntervalSince1970: 1805)) == 30, "移動：所要時間は表示の時刻の差")
check(Travel.isTravel(notes: "時刻は目安です。\nhttps://example.com", marks: ["時刻は目安です。", "Times"]) && !Travel.isTravel(notes: "打ち合わせのメモ", marks: ["時刻は目安です。"]) && !Travel.isTravel(notes: nil, marks: ["時刻は目安です。"]), "移動：メモで見分ける")
check(Travel.searches(for: "東京").map(\.text) == ["東京", "東京駅", "東京"] && Travel.searches(for: "東京駅").map(\.text) == ["東京駅", "東京駅"] && Travel.searches(for: "Tokyo").count == 2 && Travel.best(["東京駅"], for: "東京", stations: true) == 0 && Travel.best(["東京都"], for: "東京", stations: true) == nil, "移動：駅のない名前を、駅として先に探す")
do {
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    check([1.0, 26, 28, 29, 35, 36, 365].map { Travel.weeksBack(now + $0 * 86400, now: now) } == [0, 0, 0, 1, 1, 2, 49], "移動：先の日付は4週間以内の同じ曜日で計算")
}
check(Travel.departurePlace(title: "Train to 東京", location: "新大阪", isOnline: false) == "東京" && Travel.departurePlace(title: "打ち合わせ", location: "渋谷", isOnline: false) == "渋谷" && Travel.departurePlace(title: "Train to ", location: "京都", isOnline: false) == "京都", "移動：予定のあとの出発地")
do {
    let a = Travel.swapped(from: "上野駅", to: "新大阪", afterEvent: true, before: "新大阪", after: "東京"), b = Travel.swapped(from: a.from, to: a.to, afterEvent: false, before: "新大阪", after: "東京")
    let c = Travel.swapped(from: "上野駅", to: "品川", afterEvent: true, before: "新大阪", after: "東京")
    check(a == ("東京", "上野駅") && b == ("上野駅", "新大阪") && c == ("品川", "上野駅"), "移動：前とあとの切り替え")
    let time = Date(timeIntervalSince1970: 1_800_000_000)
    check(Travel.isPlausible(departure: time, arrival: time + 1800, leaving: time) && Travel.isPlausible(departure: time + 14400, arrival: time + 16000, leaving: time) && !Travel.isPlausible(departure: time - 600, arrival: time + 600, leaving: time) && !Travel.isPlausible(departure: time - 300000, arrival: time - 299000, leaving: time), "移動：出る時刻に合う結果だけ")
    check(Travel.transitLink(from: "東京駅", to: "上野駅", arrive: time, isDeparture: true)?.query()?.hasSuffix("type=1") == true, "移動：乗換案内は出発時刻で")
}
check(Travel.destination(title: "Train to 新大阪", location: "東京", isOnline: false) == "東京", "移動：列車の予約は、乗る駅へ")
check(Travel.destination(title: "秋葉原", location: nil, isOnline: false) == "秋葉原" && Travel.destination(title: "渋谷で打ち合わせ", location: "", isOnline: false) == "渋谷" && Travel.destination(title: "打ち合わせ＠上野", location: nil, isOnline: false) == "上野" && Travel.destination(title: "会議", location: "新宿駅", isOnline: false) == "新宿駅" && Travel.destination(title: "会議", location: "オンライン", isOnline: true) == "会議", "移動：行き先の候補")
do {
    let target = ISO8601DateFormatter().date(from: "2026-12-31T17:25:00+09:00")!
    check(Travel.transitLink(from: "東京駅", to: "渋谷駅", arrive: target)?.query(percentEncoded: false) == "from=東京&to=渋谷&y=2026&m=12&d=31&hh=17&m1=2&m2=5&type=4", "移動：乗換案内のリンク")
    check(Travel.isPlausible(departure: target - 1800, arrival: target - 120, target: target) && !Travel.isPlausible(departure: target - 60000, arrival: target - 50000, target: target) && !Travel.isPlausible(departure: target - 600, arrival: target + 600, target: target), "移動：頼んだ時刻に合う結果だけ")
}
do {
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    var pair = LinkedTask(taskID: "T1", eventID: "E1", externalID: "", calendarID: "C1", title: "x", start: now)
    check(!pair.noteTask(isDone: true, now) && !pair.noteTask(isDone: true, now + 30) && pair.noteTask(isDone: true, now + 60), "組：完了のまま約1分で予定を削除")
    check(!pair.noteTask(isDone: false, now + 61) && !pair.noteTask(isDone: true, now + 62), "組：未完了に戻したら、待ち直す")
    check(!pair.isEventGone(now), "組：予定があるうちは消さない")
    pair.noteGone(now, isEmpty: false); pair.noteGone(now + 60, isEmpty: false)
    check(!pair.isEventGone(now + 60) && pair.isEventGone(now + 120), "組：約2分続けて見つからなければ、削除とみなす")
    pair.noteGone(now + 60, isEmpty: true)
    check(!pair.isEventGone(now + 120) && pair.isEventGone(now + 3600), "組：カレンダーが空なら1時間待つ")
    check(!pair.isOld(now + 89 * 86400) && pair.isOld(now + 91 * 86400), "組：見張るのは90日まで")
    check((try? JSONDecoder().decode(LinkedTask.self, from: JSONEncoder().encode(pair))) == pair && LinkedTask.link("T1")?.absoluteString == "things:///show?id=T1", "組：記録と目印")
}
do {
    var item = stone("2027-01-05")
    check(item.dictionary == ["id": "2027-01-05", "day": "2027-01-05", "title": "2027-01-05"], "セミナー：未入力の項目は保存しない")
    item.start = "13:00"; item.end = "17:00"; item.minutes = "90"; item.format = .online; item.region = "大阪"; item.link = "https://example.com/a"; item.isTravel = true; item.travelCount = "2"
    check(Milestone(item.dictionary) == item && item.travelTotal == 2 && item.mainMinutes == 90 && item.year == 2027, "セミナー：保存と読み込み")
    check(item.dictionary["format"] == "online" && Milestone(["id": "a", "day": "2027-01-05", "title": "x"])?.format == Milestone.Format.none, "セミナー：形式の保存と、未選択")
    item.archive = "https://example.com/b"; item.followUp = "https://example.com/c"
    check(item.dictionary["archive"] == "https://example.com/b" && item.dictionary["followUp"] == "https://example.com/c" && item.dictionary["url"] == "https://example.com/a" && Milestone(item.dictionary) == item, "セミナー：アーカイブとフォローアップのURL")
    item.isTravel = false; check(item.travelTotal == 0 && Milestone(item.dictionary)?.travelCount == "2", "セミナー：対象から外すと数えない")
    check(Milestone(["id": "a", "day": "2027-01-05", "title": "x", "later": "y"])?.dictionary["later"] == "y", "セミナー：知らない項目を消さない")
    check(["13:00", "1300", "13", "９時３０分", "930", "25:30", ""].map { Milestone.time($0) } == ["13:00", "13:00", "13:00", "09:30", "09:30", "25:30", ""] && Milestone.time("30:00") == nil && Milestone.time("12:60") == nil && Milestone.time("午後") == nil && Milestone.time("1:2:3") == nil, "セミナー：時刻の入力")
    check(["90", "９０", "007", ""].map { Milestone.number($0) } == ["90", "90", "7", ""] && Milestone.number("-1") == nil && Milestone.number("12345") == nil, "セミナー：数の入力")
    func fill(_ start: String, _ end: String, _ minutes: String, _ edited: Milestone.Part, _ filled: Milestone.Part? = nil) -> [String] {
        var m = stone("x"); m.start = start; m.end = end; m.minutes = minutes
        let part = m.complete(edited: edited, filled: filled)
        return [m.end, m.minutes, part.map { "\($0)" } ?? "-"]
    }
    check(fill("13:00", "17:30", "", .end) == ["17:30", "270", "minutes"] && fill("21:00", "26:00", "", .start) == ["26:00", "300", "minutes"], "計算：開始と終了から本編")
    check(fill("13:00", "", "90", .minutes) == ["14:30", "90", "end"] && fill("23:00", "", "120", .start) == ["25:00", "120", "end"], "計算：開始と本編から終了")
    check(fill("13:45", "17:45", "60", .end) == ["17:45", "60", "-"] && fill("13:45", "17:45", "60", .start) == ["17:45", "60", "-"] && fill("13:45", "17:45", "60", .minutes) == ["17:45", "60", "-"], "計算：手で入れた値は変えない")
    check(fill("13:00", "17:00", "", .minutes) == ["17:00", "", "-"] && fill("13:00", "", "90", .end) == ["", "90", "-"], "計算：空にした欄は埋め戻さない")
    check(fill("13:00", "16:00", "240", .end, .minutes) == ["16:00", "180", "minutes"] && fill("14:00", "14:30", "90", .start, .end) == ["15:30", "90", "end"] && fill("13:00", "15:00", "60", .minutes, .minutes) == ["15:00", "60", "-"], "計算：自動で入れた欄は、もとの値に合わせて直す")
    check(fill("13:00", "12:00", "", .end) == ["12:00", "", "-"] && fill("13:00", "13:00", "", .end) == ["13:00", "", "-"] && fill("29:00", "", "60", .minutes) == ["", "60", "-"] && fill("13:00", "", "0", .minutes) == ["", "0", "-"] && fill("", "17:00", "", .end) == ["17:00", "", "-"] && fill("13:00", "", "240", .end, .minutes) == ["", "", "-"], "計算：計算できないときは空欄")
    func url(_ text: String) -> String? { var m = stone("x"); m.link = text; return Milestone.url(m.link)?.absoluteString }
    check(url("example.com/a") == "https://example.com/a" && url("http://a.jp") == "http://a.jp" && url("file:///etc") == nil && url("javascript://a.b") == nil && url("") == nil, "セミナー：開けるのは http と https だけ")
}
check(CalendarNames.match(["仕事", "リマインダー", "移動・宿泊"], CalendarNames.travel) == 2 && CalendarNames.match(["仕事", "リマインダー "], CalendarNames.tasks) == 1 && CalendarNames.match(["移動", "移動・宿泊"], CalendarNames.travel) == 1, "保存先：名前で選ぶ")
check(CalendarNames.match(["仕事", "移動の記録"], CalendarNames.travel) == nil && CalendarNames.match([], CalendarNames.tasks) == nil && CalendarNames.match(["reminders"], CalendarNames.tasks) == 0, "保存先：合うものがなければ選ばない")
do {
    func key(_ text: String, _ code: UInt16 = 999, _ shift: Bool = false) -> PanelKey? { PanelKey.from(characters: text, keyCode: code, shift: shift) }
    check(["n", "J", "p", "k", "t", "c", "e", "z", "g", "r", "s", "?"].map { key($0) } == [.next, .next, .previous, .previous, .today, .create, .edit, .undo, .goTo, .reload, .settings, .list], "キー：英字")
    check(key("み", 45) == .next && key("ま", 38) == .next && key("と", 1) == .settings && key("・", 44, true) == .list && key("め", 44) == nil && key("\u{7F}", 51) == .delete && key("\u{F728}", 117) == .delete, "キー：かな入力と削除")
    check(key("a") == nil && key("1") == nil && key("/", 44) == nil && key("", 45) == nil, "キー：ほかのキーは受けない")
    var tokyo = Calendar(identifier: .gregorian); tokyo.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    func at(_ y: Int, _ m: Int, _ d: Int) -> Date { tokyo.date(from: DateComponents(year: y, month: m, day: d))! }
    let now = at(2027, 1, 1).addingTimeInterval(3600 * 9)
    func go(_ text: String) -> Date? { DateEntry.parse(text, near: now, month: at(2027, 3, 1), tokyo) }
    check(go("1/15") == at(2027, 1, 15) && go("12/20") == at(2026, 12, 20) && go("１月５日") == at(2027, 1, 5) && go("1・15") == at(2027, 1, 15) && go("0115") == at(2027, 1, 15), "日付の入力：年を省くと、近い年")
    check(go("2028/2/29") == at(2028, 2, 29) && go("20270401") == at(2027, 4, 1) && go("4/1/2027") == at(2027, 4, 1) && go("27.4.1") == at(2027, 4, 1) && go("15") == at(2027, 3, 15), "日付の入力：年つき・日だけ")
    check(go("2/30") == nil && go("13/1") == nil && go("") == nil && go("abc") == nil && go("123") == nil && go("99999999999999999999") == nil, "日付の入力：ない日付")
}
// 標準の時計の日付。本物の設定ではなく、試験用の保存先で確かめる
check(CompactMode.date.showsDate(hasNext: true) && CompactMode.range.showsDate(hasNext: true) && !CompactMode.until.showsDate(hasNext: true) && !CompactMode.title.showsDate(hasNext: true) && CompactMode.until.showsDate(hasNext: false), "時計：日付が出ている表示")
do {
    let domain = "test.daystrip.clock.\(getpid())", mine = "test.daystrip.mine.\(getpid())"
    let clock = MenuBarClock(domain: domain, defaults: UserDefaults(suiteName: mine)!), prefs = UserDefaults(suiteName: domain)!
    func now() -> [Int?] { ["ShowDate", "ShowDayOfWeek"].map { (CFPreferencesCopyAppValue($0 as CFString, domain as CFString) as? NSNumber)?.intValue } }
    func set(_ name: String, _ value: Int) { CFPreferencesSetAppValue(name as CFString, value as CFNumber, domain as CFString); CFPreferencesAppSynchronize(domain as CFString) }
    set("ShowDate", 1); set("ShowDayOfWeek", 1)
    clock.setHidden(false); check(now() == [1, 1], "時計：消していなければ触らない")
    clock.setHidden(true); clock.setHidden(true); check(now() == [2, 0], "時計：日付と曜日を消す")
    clock.setHidden(false); check(now() == [1, 1], "時計：2回消しても、元の値に戻す")
    clock.setHidden(true); set("ShowDate", 0); clock.setHidden(true); check(now() == [0, 0], "時計：利用者が変えた値は消し直さない")
    clock.setHidden(false); check(now() == [0, 1], "時計：利用者が変えた値は残して、ほかを戻す")
    for name in ["ShowDate", "ShowDayOfWeek"] { CFPreferencesSetAppValue(name as CFString, nil, domain as CFString) }
    clock.setHidden(true); clock.setHidden(false); check(now() == [nil, nil], "時計：未設定だった値は、未設定に戻す")
    prefs.removePersistentDomain(forName: domain); prefs.removePersistentDomain(forName: mine)
}
print("PASS: \(count) checks")
