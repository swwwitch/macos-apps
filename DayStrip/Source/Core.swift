import Foundation

func L(_ key: String) -> String { NSLocalizedString(key, comment: "") }
func LF(_ key: String, _ args: CVarArg...) -> String { String(format: L(key), arguments: args) }

// MARK: - 予定

struct DayEvent: Identifiable, Equatable {
    let id: String
    let title: String
    var start: Date
    var end: Date
    let isAllDay: Bool
    var location: String? = nil
    var color: UInt32 = 0xE0A81C        // RGB
    var isHoliday = false
    /// ［移動を追加］で入れた予定。カレンダーの色を使わない
    var isTravel = false
    var link: URL? = nil
    var calendarID: String? = nil
    /// 編集のための情報。読み込んだ予定だけが持つ
    var edit: EditTarget? = nil
    /// オンライン会議のリンク
    var meeting: URL? = nil
    /// リマインドの設定を結び付ける ID。先頭を優先。繰り返しは、どの回も同じ
    var reminderKeys: [String] = []

    /// その日に少しでもかかるか。0:00 ちょうどに終わる予定は、その日に含めない
    func covers(_ day: Date, _ calendar: Calendar) -> Bool {
        let from = calendar.startOfDay(for: day)
        guard let to = calendar.date(byAdding: .day, value: 1, to: from) else { return false }
        return start < to && (end > from || start >= from)
    }
}

/// 編集する予定の手がかりと、変えられる範囲
struct EditTarget: Hashable {
    enum Lock: Hashable { case readOnly, invited }   // 書き込めないカレンダー、ほかの方が主催の予定
    var eventID: String
    var start: Date          // 繰り返しのうち、どの回か
    var calendarName = ""
    var lock: Lock? = nil
    var isRecurring = false
    var hasGuests = false
    /// 別のカレンダーへ移せるか。繰り返しの1回だけ・参加者のいる予定は移さない
    var canMove: Bool { lock == nil && !isRecurring && !hasGuests }
}

/// 予定の URL・場所・メモから、オンライン会議のリンクを探す
enum MeetingLink {
    static func find(in texts: [String?]) -> URL? {
        for text in texts.compactMap({ $0 }) {
            var rest = text[...]
            while let range = rest.range(of: #"https://[A-Za-z0-9\-._~:/?#\[\]@!$&'()*+,;=%]+"#, options: [.regularExpression, .caseInsensitive]) {
                var link = String(rest[range]); rest = rest[range.upperBound...]
                for mark in ["&quot;", "&lt;", "&gt;", "&nbsp;"] { if let end = link.range(of: mark) { link = String(link[..<end.lowerBound]) } }   // メモが HTML のことがある
                link = link.replacingOccurrences(of: "&amp;", with: "&")
                while let last = link.last, ".,;:!?'()[]*".contains(last) { link.removeLast() }
                if let url = URL(string: link), isMeeting(url) { return url }
            }
        }
        return nil
    }
    /// 似た名前の別のサイトを開かないよう、ホストは完全に一致するか、そのサブドメインだけ
    private static func isMeeting(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased(), url.user == nil else { return false }
        let path = url.path
        func on(_ domains: String...) -> Bool { domains.contains { host == $0 || host.hasSuffix("." + $0) } }
        func starts(_ list: String...) -> Bool { list.contains { path.hasPrefix($0) } }
        if on("zoom.us", "zoom.com", "zoomgov.com") { return starts("/j/", "/my/", "/w/", "/s/", "/wc/") }
        if host == "meet.google.com" { return path.range(of: #"^/([a-z]{3}-[a-z]{4}-[a-z]{3}$|lookup/)"#, options: .regularExpression) != nil }
        if ["teams.microsoft.com", "teams.live.com", "teams.cloud.microsoft"].contains(host) { return starts("/l/meetup-join/", "/meet/") }
        if on("webex.com") { return path.contains("/meet/") || path.contains("/j.php") || path.contains("/join") }
        if host == "facetime.apple.com" { return starts("/join") }
        return host == "app.slack.com" && starts("/huddle/")
    }
}

enum Agenda {
    /// 終日が先、あとは開始の早い順
    static func events(on day: Date, from all: [DayEvent], _ calendar: Calendar) -> [DayEvent] {
        all.filter { $0.covers(day, calendar) }.sorted {
            if $0.isAllDay != $1.isAllDay { return $0.isAllDay }
            return $0.start == $1.start ? $0.title < $1.title : $0.start < $1.start
        }
    }
    /// 今日これから始まる、いちばん早い予定（終日は除く）
    static func next(after now: Date, in all: [DayEvent], _ calendar: Calendar) -> DayEvent? {
        all.filter { !$0.isAllDay && $0.start > now && calendar.isDate($0.start, inSameDayAs: now) }.min { $0.start < $1.start }
    }
}

/// 移動の予定。通信しない部分だけ
enum Travel {
    static let defaultLead = 10
    static let homeKey = "homeStation"
    /// 移動の予定の色。選んだ色は、カレンダーの色と同じ所（calendarColors）に、この名前で残す
    static let colorKey = "travel", defaultColor: UInt32 = 0x1FA99A
    /// 追加するときにメモへ入れる文（travel.estimate）で見分ける。Macの言語を変えても見分けられるよう、4言語とも見る。文を変えるときは、前の文も残す
    static let marks = ["ja", "en", "zh-Hans", "ko"].compactMap { Bundle.main.path(forResource: $0, ofType: "lproj").flatMap(Bundle.init(path:))?.localizedString(forKey: "travel.estimate", value: "", table: nil) }.filter { !$0.isEmpty }
    static func isTravel(notes: String?, marks: [String] = marks) -> Bool { notes.map { notes in marks.contains { notes.contains($0) } } ?? false }
    static func home(_ defaults: UserDefaults = .standard) -> String { (defaults.string(forKey: homeKey) ?? "").trimmingCharacters(in: .whitespaces) }
    /// 出発する駅の初めの値。最寄駅、なければ前に計算した駅
    static func firstOrigin(_ defaults: UserDefaults = .standard) -> String { let home = home(defaults); return home.isEmpty ? defaults.string(forKey: "travelOrigin") ?? "" : home }
    /// 英語表示のMacでは、地図の駅名が「Shibuya Station」のように返る。漢字の読みをローマ字にして比べる
    static func isSameReading(_ name: String, _ query: String) -> Bool {
        guard name.allSatisfy({ !$0.isLetter || $0.unicodeScalars.allSatisfy { $0.value < 0x250 } }), query.unicodeScalars.contains(where: { $0.value >= 0x3040 }) else { return false }
        let query = bare(query) as CFString, whole = CFRange(location: 0, length: CFStringGetLength(query))
        guard let tokens = CFStringTokenizerCreate(nil, query, whole, kCFStringTokenizerUnitWord, Locale(identifier: "ja") as CFLocale) else { return false }
        var latin = ""
        while !CFStringTokenizerAdvanceToNextToken(tokens).isEmpty { latin += CFStringTokenizerCopyCurrentTokenAttribute(tokens, kCFStringTokenizerAttributeLatinTranscription) as? String ?? "?" }
        func plain(_ text: String) -> String {
            var text = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).filter { $0.isLetter || $0.isNumber || $0 == "?" }
            if text.hasSuffix("station") { text.removeLast(7) }
            for (from, to) in [("ou", "o"), ("oo", "o"), ("uu", "u"), ("mb", "nb"), ("mp", "np"), ("mm", "nm")] { text = text.replacingOccurrences(of: from, with: to) }
            return text
        }
        let reading = plain(latin)
        return reading.count > 1 && !reading.contains("?") && reading == plain(name)
    }
    private static func bare(_ name: String) -> String {
        let plain = (name.applyingTransform(.fullwidthToHalfwidth, reverse: false) ?? name).lowercased().filter { !$0.isWhitespace }
        return plain.count > 1 && plain.hasSuffix("駅") ? String(plain.dropLast()) : plain
    }
    /// 検索の結果から、入力した名前に合うもの。駅は名前の一致だけ（「渋谷区役所」のバス乗り場などを選ばない）。場所は、入力した名前を含むものか、住所・建物名の一部まで
    static func best(_ names: [String], for query: String, stations: Bool) -> Int? {
        let query = bare(query), names = names.map(bare)
        guard !query.isEmpty else { return nil }
        if let exact = names.firstIndex(of: query) ?? names.firstIndex(where: { isSameReading($0, query) }) { return exact }
        // 「押上(スカイツリー前)駅」のように、かっこ書きの付く駅
        if stations { return names.firstIndex { $0.hasPrefix(query + "(") || $0.hasPrefix(query + "（") } }
        // 結果のほうが短いのは、住所の終わり（番地まで）か、建物名のあとに階などを書いたとき
        return names.firstIndex { $0.contains(query) || ($0.count > 3 && (query.hasPrefix($0) || (query.hasSuffix($0) && $0.contains(where: \.isNumber)))) }
    }
    /// 所要時間。秒を切り捨てて表示する時刻どうしの差に合わせる
    static func minutes(from departure: Date, to arrival: Date) -> Int {
        func minute(_ date: Date) -> Int { Int((date.timeIntervalSince1970 / 60).rounded(.down)) }
        return minute(arrival) - minute(departure)
    }
    /// 地図での探し方。駅、「駅」を付けた名前（「東京」は東京駅でなく東京都が返るため）、場所・住所の順
    static func searches(for name: String) -> [(text: String, filtersStations: Bool, isStation: Bool)] {
        let name = name.trimmingCharacters(in: .whitespaces), isJapanese = name.unicodeScalars.contains { $0.value >= 0x3040 }
        return [(name, true, true)] + (isJapanese && !name.hasSuffix("駅") ? [(name + "駅", false, true)] : []) + [(name, false, false)]
    }
    /// 約1か月より先は計算できないので、4週間以内の同じ曜日・時刻で計算する。何週間さかのぼるか
    static func weeksBack(_ arrive: Date, now: Date) -> Int { max(0, Int((arrive.timeIntervalSince(now) / (7 * 86400)).rounded(.up)) - 4) }
    /// 予定のあとの移動。頼んだ時刻より前に出ず、終電のあとなら始発まで待つことがある
    static func isPlausible(departure: Date, arrival: Date, leaving target: Date) -> Bool {
        departure < arrival && departure >= target.addingTimeInterval(-60) && departure < target.addingTimeInterval(8 * 3600) && arrival < departure.addingTimeInterval(24 * 3600)
    }
    /// 予定のあとの移動の出発地。列車の予約（Train to 〓〓）は、場所が乗る駅なので、件名の着く駅を使う
    static func departurePlace(title: String, location: String?, isOnline: Bool) -> String {
        if let train = title.range(of: "Train to ", options: [.caseInsensitive, .anchored]) {
            let place = title[train.upperBound...].trimmingCharacters(in: .whitespaces)
            if !place.isEmpty { return place }
        }
        return destination(title: title, location: location, isOnline: isOnline)
    }
    /// 前後を切り替えたときの、出発と行き先。手で直した場所は入れ替え、候補のままなら、その向きの候補にする
    static func swapped(from: String, to: String, afterEvent: Bool, before: String, after: String) -> (from: String, to: String) {
        afterEvent ? (to == before ? after : to, from) : (to, from == after ? before : from)
    }
    /// 計算の結果が、頼んだ到着時刻に合っているか。遠い日付では、関係のない時刻が返ることがある
    static func isPlausible(departure: Date, arrival: Date, target: Date) -> Bool {
        departure < arrival && arrival <= target.addingTimeInterval(60) && arrival > target.addingTimeInterval(-3600)
    }
    /// 行き先の候補。場所の1行目（URL を除く）、なければ件名の「〜で」「@〜」。欄で直せる
    static func destination(title: String, location: String?, isOnline: Bool) -> String {
        if !isOnline, let place = location?.trimmingCharacters(in: .whitespaces), !place.isEmpty, !place.contains("://") { return place }
        if let at = title.lastIndex(where: { "@＠".contains($0) }) { return title[title.index(after: at)...].trimmingCharacters(in: .whitespaces) }
        if let de = title.range(of: "で"), title.distance(from: title.startIndex, to: de.lowerBound) > 1 { return String(title[..<de.lowerBound]) }
        return title
    }
    /// Yahoo!乗換案内。到着（予定のあとは出発）の時刻を指定して開く。日本時間で渡す
    static func transitLink(from: String, to: String, arrive: Date, isDeparture: Bool = false) -> URL? {
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        let part = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: arrive)
        var link = URLComponents(string: "https://transit.yahoo.co.jp/search/result")!
        func station(_ name: String) -> String { name.count > 1 && name.hasSuffix("駅") ? String(name.dropLast()) : name }
        link.queryItems = [("from", station(from)), ("to", station(to)), ("y", "\(part.year!)"), ("m", String(format: "%02d", part.month!)), ("d", String(format: "%02d", part.day!)),
                           ("hh", String(format: "%02d", part.hour!)), ("m1", "\(part.minute! / 10)"), ("m2", "\(part.minute! % 10)"), ("type", isDeparture ? "1" : "4")].map { URLQueryItem(name: $0.0, value: $0.1) }
        return link.url
    }
}

/// 閉じているときの表示。option＋クリックで上の3つを順に切り替える
enum CompactMode: String, CaseIterable {
    case date, range, until, title
    static let key = "compactMode"
    var next: Self { switch self { case .date: return .range; case .range: return .until; case .until, .title: return .date } }
    /// 日付が出ているか。次の予定がないときは、ほかの表示でも日付を出す
    func showsDate(hasNext: Bool) -> Bool { self == .date || self == .range || !hasNext }
}

/// 上端に日付を出している間、メニューバーの標準の時計から日付と曜日を消す。
/// macOS の設定（コントロールセンター > 時計のオプション）を書き換えるので、元の値を控えて、やめるとき・終了するときに戻す
struct MenuBarClock {
    static let key = "hidesClockDate"
    private static let saved = "clockDateBefore", hidden = ["ShowDate": 2, "ShowDayOfWeek": 0]   // ShowDate：0 余裕があるとき、1 常に、2 表示しない
    var domain = "com.apple.menuextra.clock"
    var defaults = UserDefaults.standard

    func setHidden(_ hides: Bool) { hides ? hide() : restore() }
    /// 控えがあれば、もう消してある（強制終了のあとも）。その後に利用者が変えた値は書き換えない
    private func hide() {
        guard defaults.dictionary(forKey: Self.saved) == nil else { return }
        defaults.set(Self.hidden.keys.reduce(into: [String: Int]()) { $0[$1] = value($1) }, forKey: Self.saved)
        for (name, value) in Self.hidden { write(name, value) }
        CFPreferencesAppSynchronize(domain as CFString)
    }
    private func restore() {
        guard let before = defaults.dictionary(forKey: Self.saved) as? [String: Int] else { return }
        defaults.removeObject(forKey: Self.saved)
        for (name, ours) in Self.hidden where value(name) == ours { write(name, before[name]) }
        CFPreferencesAppSynchronize(domain as CFString)
    }
    private func value(_ name: String) -> Int? {
        CFPreferencesAppSynchronize(domain as CFString)
        return (CFPreferencesCopyAppValue(name as CFString, domain as CFString) as? NSNumber)?.intValue
    }
    private func write(_ name: String, _ value: Int?) {
        let new: CFPropertyList? = value.map { name == "ShowDate" ? NSNumber(value: $0) : NSNumber(value: $0 != 0) }
        CFPreferencesSetAppValue(name as CFString, new, domain as CFString)
    }
}

/// 予定の〓分前のお知らせ
enum Reminder {
    /// 設定の分。0 は「なし」で、分を決めた予定だけに知らせる
    static let range = 0...120, defaultMinutes = 0, sampleMinutes = 5
    /// 始まってから、表示を残す時間
    static let stays = 300.0
    /// 予定ごとの分の欄に入力した数字。0 は知らせない、空欄や数字でないものは nil（設定どおり）。全角でもよい
    static func typed(_ text: String) -> Int? {
        let plain = (text.applyingTransform(.fullwidthToHalfwidth, reverse: false) ?? text).trimmingCharacters(in: .whitespaces)
        guard !plain.isEmpty, plain.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        return min(range.upperBound, Int(plain) ?? range.upperBound)
    }
    /// 予定ごとの設定（なければ nil、0 は知らせない）と、設定画面の分から。知らせないなら nil
    static func effective(_ own: Int?, standard: Int) -> Int? { let value = minutes(own ?? standard); return value == 0 ? nil : value }
    /// リマインドを出す時刻。知らせないなら nil
    static func time(start: Date, own: Int?, standard: Int) -> Date? { effective(own, standard: standard).map { start.addingTimeInterval(-Double($0) * 60) } }
    static func minutes(_ saved: Int?) -> Int { min(range.upperBound, max(range.lowerBound, saved ?? defaultMinutes)) }
    /// いま知らせる予定。スリープや直前の追加で〓分前を過ぎていても、始まる前なら知らせる。終日は除き、別のカレンダーにある同じ予定は1つにする
    static func due(_ events: [DayEvent], at now: Date, done: Set<String>, minutes: (DayEvent) -> Int?) -> [DayEvent] {
        func key(_ event: DayEvent) -> String { "\(event.start.timeIntervalSince1970) \(event.title)" }
        var seen = Set(events.filter { done.contains($0.id) }.map(key))
        return events.filter { event in
            guard !event.isAllDay, event.start > now, let minutes = minutes(event), event.start.addingTimeInterval(-Double(minutes) * 60) <= now else { return false }
            return seen.insert(key(event)).inserted
        }
    }
    static func minutesLeft(until start: Date, at now: Date) -> Int { max(0, Int((start.timeIntervalSince(now) / 60).rounded(.up))) }
}

// MARK: - 週の表

/// 下の段（今日のタスク・インボックス・セミナー出演予定）の幅
enum BottomLayout {
    static let gap = 8.0, minWidth = 170.0
    /// 3つ並ぶときは 2:2:3、2つのときは半分ずつ
    static func defaults(_ count: Int) -> [Double] { count == 3 ? [2, 2, 3] : Array(repeating: 1, count: count) }
    /// 比から幅を出す。保存した比が使えないときは初期値
    static func widths(_ saved: [Double]?, count: Int, total: Double) -> [Double] {
        guard count > 0 else { return [] }
        let room = total - gap * Double(count - 1)
        func split(_ parts: [Double]) -> [Double] { let sum = parts.reduce(0, +); return parts.map { room * $0 / sum } }
        if let saved, saved.count == count, saved.allSatisfy({ $0.isFinite && $0 > 0 }) {
            let widths = split(saved)
            if widths.allSatisfy({ $0 >= minWidth - 0.5 }) { return widths }
        }
        return split(defaults(count))
    }
    /// 境目（index とその右の間）を動かす。ほかの欄の幅は変えない
    static func moved(_ widths: [Double], edge index: Int, by delta: Double) -> [Double] {
        guard widths.indices.contains(index), widths.indices.contains(index + 1) else { return widths }
        let delta = max(minWidth - widths[index], min(widths[index + 1] - minWidth, delta))
        var result = widths
        result[index] += delta; result[index + 1] -= delta
        return result
    }
    /// 幅に入るタスクの列の数
    static func columns(_ width: Double) -> Int { min(3, max(1, Int(width / 240))) }
}

enum WeekLayout {
    struct Block: Identifiable, Equatable {
        let event: DayEvent
        let start: Double, end: Double     // その日の 0:00 からの時間
        var column = 0, columns = 1
        var id: String { event.id }
    }
    static func days(containing day: Date, _ calendar: Calendar) -> [Date] {
        let start = calendar.startOfDay(for: day), lead = (calendar.component(.weekday, from: start) - calendar.firstWeekday + 7) % 7
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0 - lead, to: start) }
    }
    /// 週の表の高さ。choice は利用者が決めた高さ、available は画面に収まる高さ
    static let defaultHeight = 505.0, minHeight = 300.0
    static func height(choice: Double?, available: Double) -> Double { min(max(minHeight, choice ?? defaultHeight), max(minHeight, available)) }
    /// 表示する時間帯の初期値。設定の「カレンダー」で変えられる
    static let defaultHours = 8..<23
    /// 保存した値から。欠けている・前後が逆・範囲の外なら初期値
    static func hours(start: Int?, end: Int?) -> Range<Int> {
        let from = start ?? defaultHours.lowerBound, to = end ?? defaultHours.upperBound
        return from >= 0 && to <= 24 && from < to ? from..<to : defaultHours
    }
    private static func isOutside(_ event: DayEvent, _ from: Date, _ hours: Range<Int>) -> Bool {
        let start = event.start.timeIntervalSince(from) / 3600, end = event.end.timeIntervalSince(from) / 3600
        return start >= Double(hours.upperBound) || (start < Double(hours.lowerBound) && end <= Double(hours.lowerBound))
    }
    /// 表に入らない予定：終日と、時間帯の外で始まって終わるもの。前の日からの続きは、前の日の列に出ているので除く
    static func chips(on day: Date, from all: [DayEvent], hours: Range<Int>, _ calendar: Calendar) -> [DayEvent] {
        let from = calendar.startOfDay(for: day)
        return Agenda.events(on: day, from: all, calendar).filter { $0.isAllDay || ($0.start >= from && isOutside($0, from, hours)) }
    }
    /// 終日を除く、その日の分。日をまたぐ予定は日ごとに分け、時間が重なる予定は横に並べる
    static func blocks(on day: Date, from all: [DayEvent], hours: Range<Int>, _ calendar: Calendar) -> [Block] {
        let from = calendar.startOfDay(for: day)
        var result: [Block] = Agenda.events(on: day, from: all, calendar).filter { !$0.isAllDay && !isOutside($0, from, hours) }.map { event in
            let start = min(Double(hours.upperBound) - 0.5, max(Double(hours.lowerBound), event.start.timeIntervalSince(from) / 3600)), end = min(Double(hours.upperBound), event.end.timeIntervalSince(from) / 3600)
            return Block(event: event, start: start, end: max(start + 0.5, end))   // 短い予定も読める高さにする
        }
        var first = 0, ends: [Double] = []      // ひと続きに重なる組の先頭と、列ごとの終わり
        func close(_ upTo: Int) { for index in first..<upTo { result[index].columns = max(1, ends.count) } }
        for index in result.indices {
            if let latest = ends.max(), result[index].start >= latest { close(index); first = index; ends = [] }
            if let free = ends.firstIndex(where: { $0 <= result[index].start }) { result[index].column = free; ends[free] = result[index].end }
            else { result[index].column = ends.count; ends.append(result[index].end) }
        }
        close(result.count)
        return result
    }
}

// MARK: - 予定のドラッグ

/// 週の表で予定をつかんで動かす・長さを変える。15分刻み
enum EventMove {
    static let step = 15.0
    /// 縦の動きが刻みの半分に満たなければ、時刻はそのまま（曜日だけを変えるとき）
    private static func snapped(_ minute: Double, by delta: Double) -> Double { abs(delta) < step / 2 ? minute : ((minute + delta) / step).rounded() * step }
    private static func at(_ minute: Double, _ day: Date, _ calendar: Calendar) -> Date? {
        let whole = Int(minute)
        if whole >= 1440 { return calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: day)) }   // 24:00
        return calendar.date(bySettingHour: whole / 60, minute: whole % 60, second: 0, of: day)
    }
    static func moved(_ event: DayEvent, minutes: Double, days: Int, hours: Range<Int>, _ calendar: Calendar) -> (start: Date, end: Date)? {
        let day = calendar.startOfDay(for: event.start), from = Double(calendar.component(.hour, from: event.start) * 60 + calendar.component(.minute, from: event.start))
        guard let target = calendar.date(byAdding: .day, value: days, to: day) else { return nil }
        // 表の外へ出さない。もとから外にある予定は、もとの位置まで
        let to = min(max(snapped(from, by: minutes), min(from, Double(hours.lowerBound * 60))), max(from, Double(hours.upperBound * 60) - step))
        if to == from, days == 0 { return (event.start, event.end) }
        // 時刻が同じなら、秒も含めてそのまま日だけ移す
        guard let start = to == from ? calendar.date(byAdding: .day, value: days, to: event.start) : at(to, target, calendar) else { return nil }
        return (start, start.addingTimeInterval(event.end.timeIntervalSince(event.start)))
    }
    /// 下端のドラッグ。その日のうちに終わる予定だけ
    static func resized(_ event: DayEvent, minutes: Double, hours: Range<Int>, _ calendar: Calendar) -> (start: Date, end: Date)? {
        guard canResize(event, hours: hours, calendar) else { return nil }
        let day = calendar.startOfDay(for: event.start)
        func minute(_ date: Date) -> Double { Double(calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date)) }
        let from = calendar.isDate(event.end, inSameDayAs: event.start) ? minute(event.end) : 1440, to = min(max(snapped(from, by: minutes), minute(event.start) + step), Double(hours.upperBound * 60))
        if to == from { return (event.start, event.end) }
        return at(to, day, calendar).map { (event.start, $0) }
    }
    static func canResize(_ event: DayEvent, hours: Range<Int>, _ calendar: Calendar) -> Bool {
        guard event.end > event.start, let limit = at(Double(hours.upperBound * 60), event.start, calendar) else { return false }
        return event.end <= limit   // 24:00 までの表では、翌日の 0:00 ちょうどに終わる予定も入る
    }
}

// MARK: - 予定の追加

/// 入力中の予定。時刻は 0:00 からの分。終わりが始まりより前なら、翌日の時刻とみなす
struct EventDraft: Equatable {
    var title = ""
    var day: Date
    var startMinute: Int
    var endMinute: Int
    var isAllDay = false
    var calendarID: String?
    /// 何日か続く予定で、開始の日のあとに続く日数
    var extraDays = 0
    /// もとから長さ0の予定（時刻だけの印）
    private(set) var isMoment = false
    /// リマインドの分。nil は設定どおり、0 は知らせない。カレンダーには書かない
    var reminder: Int?
    /// すでにある予定の編集なら、その予定
    var edit: EditTarget?

    /// 件名のほかはそろっているか。変換中の件名は、［追加］を押した時点で確定してから確かめる
    var canSubmit: Bool { calendarID != nil && edit?.lock == nil && (isAllDay || startMinute != endMinute || extraDays > 0 || isMoment) }
    var isValid: Bool { canSubmit && (edit != nil || !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }

    func interval(_ calendar: Calendar) -> (start: Date, end: Date)? {
        let base = calendar.startOfDay(for: day)
        guard let last = calendar.date(byAdding: .day, value: extraDays, to: base) else { return nil }
        if isAllDay { return (base, last) }   // EventKit の終日は、終わりの日を含む
        guard startMinute != endMinute || extraDays > 0 || isMoment, let next = calendar.date(byAdding: .day, value: 1, to: last),
              let start = calendar.date(bySettingHour: startMinute / 60, minute: startMinute % 60, second: 0, of: base),
              let end = calendar.date(bySettingHour: endMinute / 60, minute: endMinute % 60, second: 0, of: endMinute < startMinute ? next : last) else { return nil }
        return (start, end)
    }

    /// すでにある予定から。untitled は件名のない予定に付けた仮の名前
    init?(editing event: DayEvent, untitled: String, _ calendar: Calendar) {
        guard let edit = event.edit else { return nil }
        let first = calendar.startOfDay(for: event.start)
        // 終日の終わりは、その日の 23:59:59 か、翌日の 0:00
        let last = calendar.startOfDay(for: event.isAllDay ? max(event.start, event.end.addingTimeInterval(-1)) : event.end)
        let days = calendar.dateComponents([.day], from: first, to: last).day ?? 0
        func minute(_ date: Date) -> Int { calendar.component(.hour, from: date) * 60 + calendar.component(.minute, from: date) }
        self.init(title: event.title == untitled ? "" : event.title, day: first, startMinute: event.isAllDay ? 540 : minute(event.start), endMinute: event.isAllDay ? 600 : minute(event.end), isAllDay: event.isAllDay, calendarID: event.calendarID)
        extraDays = event.isAllDay ? days : max(0, days - (endMinute < startMinute ? 1 : 0))
        isMoment = !event.isAllDay && event.start == event.end
        self.edit = edit
    }
    init(title: String = "", day: Date, startMinute: Int, endMinute: Int, isAllDay: Bool = false, calendarID: String? = nil) {
        self.title = title; self.day = day; self.startMinute = startMinute; self.endMinute = endMinute; self.isAllDay = isAllDay; self.calendarID = calendarID
    }

    /// 表の上の位置（始点・終点）から時間帯を決める。30分刻み、クリックだけなら1時間
    static func minutes(from a: CGFloat, to b: CGFloat, hourHeight: CGFloat, hours: Range<Int>) -> (start: Int, end: Int) {
        let limit = hours.count * 2
        func slot(_ y: CGFloat) -> Int { min(limit - 1, max(0, Int((y / hourHeight * 2).rounded(.down)))) }
        let first = slot(min(a, b)), last = slot(max(a, b))
        let end = abs(a - b) < 4 ? first + 2 : last + 1
        return (hours.lowerBound * 60 + first * 30, (hours.lowerBound * 60 + end * 30) % 1440)
    }
}

// MARK: - マイルストーン

/// 日付は「2027-01-05」の形で持つ。時差のある場所へ移っても日がずれない
struct Milestone: Identifiable, Equatable {
    let id: String
    var day: String
    var title: String
    /// 「13:00」の形。未入力は空（以下、どれも同じ）
    var start = "", end = ""
    /// 本編の長さ（分）
    var minutes = ""
    /// 開催の形式。未選択は空
    enum Format: String, CaseIterable { case none = "", online, real }
    var format = Format.none
    var region = ""
    /// 告知、アーカイブ、フォローアップのページ
    var link = "", archive = "", followUp = ""
    /// 出張旅費の対象か、その数
    var isTravel = false
    var travelCount = ""
    /// 新しい版で増えた項目。消さずに書き戻す
    private var others: [String: String] = [:]

    init(id: String, day: String, title: String) { self.id = id; self.day = day; self.title = title }
    init?(_ values: [String: String]) {
        guard let id = values["id"], let day = values["day"], let title = values["title"] else { return nil }
        self.init(id: id, day: day, title: title)
        start = values["start"] ?? ""; end = values["end"] ?? ""; minutes = values["minutes"] ?? ""
        format = Format(rawValue: values["format"] ?? "") ?? .none
        region = values["region"] ?? ""; link = values["url"] ?? ""; archive = values["archive"] ?? ""; followUp = values["followUp"] ?? ""
        isTravel = values["travel"] == "1"; travelCount = values["travelCount"] ?? ""
        others = values.filter { !Self.keys.contains($0.key) }
    }
    private static let keys: Set = ["id", "day", "title", "start", "end", "minutes", "format", "region", "url", "archive", "followUp", "travel", "travelCount"]
    /// 1.37 までと同じ形に、入力した項目だけを足す
    var dictionary: [String: String] {
        let extra = ["start": start, "end": end, "minutes": minutes, "format": format.rawValue, "region": region, "url": link, "archive": archive, "followUp": followUp, "travel": isTravel ? "1" : "", "travelCount": travelCount].filter { !$0.value.isEmpty }
        return others.merging(extra) { $1 }.merging(["id": id, "day": day, "title": title]) { $1 }
    }

    var year: Int? { Int(day.prefix(4)) }
    var mainMinutes: Int { Int(minutes) ?? 0 }
    /// 対象でなければ0
    var travelTotal: Int { isTravel ? Int(travelCount) ?? 0 : 0 }
    var travelOrder: Int { isTravel ? 1 : 0 }
    /// 開いてよいのは http と https だけ
    static func url(_ text: String) -> URL? {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let parts = URLComponents(string: text.contains("://") ? text : "https://" + text), ["http", "https"].contains(parts.scheme?.lowercased()), parts.host?.contains(".") == true else { return nil }
        return parts.url
    }
    private static func half(_ text: String) -> String { (text.applyingTransform(.fullwidthToHalfwidth, reverse: false) ?? text).trimmingCharacters(in: .whitespacesAndNewlines) }
    /// 「13:00」「1300」「13」「13時30分」を「13:00」の形に。空は空、読めなければ nil。朝までの回のため、29:59まで
    static func time(_ text: String) -> String? {
        let text = half(text)
        if text.isEmpty { return "" }
        let parts = text.split { !("0"..."9").contains($0) }.map(String.init)
        guard let first = parts.first, parts.count <= 2, parts.allSatisfy({ $0.count <= 4 }) else { return nil }
        let joined = parts.count == 1 && first.count > 2, number = Int(first) ?? 0
        let hour = joined ? number / 100 : number, minute = joined ? number % 100 : parts.count == 2 ? Int(parts[1]) ?? 0 : 0
        return hour < 30 && minute < 60 ? String(format: "%02d:%02d", hour, minute) : nil
    }
    /// 0〜9999の数。空は空、読めなければ nil
    static func number(_ text: String) -> String? {
        let text = half(text)
        if text.isEmpty { return "" }
        return text.count <= 4 && text.allSatisfy { ("0"..."9").contains($0) } ? Int(text).map(String.init) : nil
    }

    enum Part { case start, end, minutes }
    private static func clock(_ text: String) -> Int? {
        let parts = text.split(separator: ":").compactMap { Int($0) }
        return parts.count == 2 ? parts[0] * 60 + parts[1] : nil
    }
    /// 開始・終了・本編のうち、edited を直したあとに、空いている1つを計算する。
    /// filled は前に自動で入れた欄で、もとの値を直すと計算し直す。手で入れた値と、いま空にした欄には入れない。返すのは、自動で入れた欄
    mutating func complete(edited: Part, filled: Part?) -> Part? {
        let previous = filled == edited ? nil : filled
        guard let target = previous ?? (minutes.isEmpty && edited != .minutes ? .minutes : end.isEmpty && edited != .end ? .end : nil) else { return nil }
        var result = ""
        if let from = Self.clock(start) {
            if target == .minutes { if let to = Self.clock(end), to > from { result = "\(to - from)" } }
            else if let length = Int(minutes), length > 0, from + length < 30 * 60 { result = String(format: "%02d:%02d", (from + length) / 60, (from + length) % 60) }
        }
        if target == .minutes { minutes = result } else { end = result }
        return result.isEmpty ? nil : target
    }

    static func text(_ date: Date, _ zone: TimeZone = .current) -> String {
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = zone
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }
    private static func date(_ day: String, _ zone: TimeZone) -> Date? {
        let parts = day.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = zone
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
    var date: Date? { Self.date(day, .current) }
    /// あと何日。今日は0、過ぎたら負
    func days(from now: Date, _ zone: TimeZone = .current) -> Int? {
        let utc = TimeZone(identifier: "UTC")!
        guard let to = Self.date(day, utc), let from = Self.date(Self.text(now, zone), utc) else { return nil }
        return Int((to.timeIntervalSince(from) / 86400).rounded())
    }
    /// 近い順。過ぎたものは除く
    static func upcoming(_ items: [Milestone], _ now: Date, _ zone: TimeZone = .current) -> [Milestone] {
        items.filter { ($0.days(from: now, zone) ?? -1) >= 0 }.sorted { ($0.day, $0.start, $0.title) < ($1.day, $1.start, $1.title) }
    }
}

// MARK: - 今日のタスク（Things・リマインダー）

struct TodayTask: Identifiable, Equatable {
    let id: String
    let name: String
    var due: Date?
    /// 期限に時刻があるか（リマインダー）
    var hasTime = false
    /// 今日の何時か。表示用
    var time: Date?
    /// パネルで完了にしたもの。閉じるまで残し、もう一度押すと戻せる
    var isDone = false
    /// 繰り返しは、完了にすると次の回へ進むので戻せない
    var isRepeating = false

    /// 読み直した一覧に、完了にしたものを元の位置で残す
    static func merge(_ list: [TodayTask], done: [(index: Int, task: TodayTask)]) -> [TodayTask] {
        var result = list
        for (index, task) in done.sorted(by: { $0.index < $1.index }) where !result.contains(where: { $0.id == task.id }) { result.insert(task, at: min(index, result.count)) }
        return result
    }

    /// 過ぎたもの→今日の時刻順→時刻のないもの。日付は過ぎたものだけに出す（今日のものは「今日のタスク」なので要らない）
    static func reminders(_ items: [TodayTask], now: Date, _ calendar: Calendar) -> [TodayTask] {
        let today = calendar.startOfDay(for: now)
        func group(_ due: Date, _ hasTime: Bool) -> Int { due < today ? 0 : hasTime ? 1 : 2 }
        return items.compactMap { item -> (TodayTask, Date)? in item.due.map { (item, $0) } }
            .filter { calendar.startOfDay(for: $0.1) <= today }
            .sorted { a, b in
                let first = group(a.1, a.0.hasTime), second = group(b.1, b.0.hasTime)
                return first != second ? first < second : a.1 != b.1 ? a.1 < b.1 : a.0.name.localizedStandardCompare(b.0.name) == .orderedAscending
            }
            .map { item, due in
                var item = item
                item.due = due < today ? due : nil
                item.time = due >= today && item.hasTime ? due : nil
                return item
            }
    }

    /// 項目ごとに読むので、途中で一覧が変わると数が合わない。ずれた組み合わせを見せずに失敗とする
    static func parse(_ data: Data) throws -> [TodayTask] {
        struct Reply: Decodable { let ids: [String]; let names: [String]; let statuses: [String]; let due: [Double?] }
        let reply = try JSONDecoder().decode(Reply.self, from: data), count = reply.ids.count
        guard reply.names.count == count, reply.statuses.count == count, reply.due.count == count else { throw CocoaError(.coderReadCorrupt) }
        return (0..<count).filter { reply.statuses[$0] == "open" }.map { TodayTask(id: reply.ids[$0], name: reply.names[$0], due: reply.due[$0].map(Date.init(timeIntervalSince1970:))) }
    }
}

/// Things の URL スキームで、日時（リマインダー）つきで追加する。AppleScript では時刻を渡せない
enum ThingsLink {
    /// 初めに入れる日時：次の正時。23時台は翌日の0時になる
    static func firstTime(after now: Date, _ calendar: Calendar) -> Date {
        calendar.nextDate(after: now, matching: DateComponents(minute: 0, second: 0), matchingPolicy: .nextTime) ?? now.addingTimeInterval(3600)
    }
    /// 時刻はそのままで、日付だけを変える
    static func moved(_ time: Date, to day: Date, _ calendar: Calendar) -> Date {
        calendar.date(bySettingHour: calendar.component(.hour, from: time), minute: calendar.component(.minute, from: time), second: 0, of: day) ?? time
    }
    /// 日付は、和暦などの設定によらず西暦で書く
    static func add(_ name: String, at time: Date, _ zone: TimeZone = .current) -> URL? {
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = zone
        let c = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: time)
        // 「+」「&」なども文字のまま届くように、英数字以外はすべて変換する
        guard let title = name.addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")) else { return nil }
        return URL(string: "things:///add?title=\(title)&when=" + String(format: "%04d-%02d-%02d@%02d:%02d", c.year!, c.month!, c.day!, c.hour!, c.minute!) + "&reveal=false")
    }
}

/// 同時に作った、カレンダーの予定と Things のタスクの組
struct LinkedTask: Codable, Equatable {
    let taskID: String
    var eventID: String
    var externalID: String
    var calendarID: String
    var title: String
    var start: Date
    /// 完了・予定がないことに気づいた時刻。元に戻れば nil
    var taskDone: Date?
    var eventGone: Date?
    /// カレンダーに予定が1つも見えない。読み込みの途中かもしれないので、長く待つ
    var isCalendarEmpty = false

    static let minutes = 30
    static func link(_ taskID: String) -> URL? { URL(string: "things:///show?id=" + taskID) }
    /// 見張るのは、予定の日時から90日まで
    func isOld(_ now: Date) -> Bool { now.timeIntervalSince(start) > 90 * 86400 }
    /// 完了になってから約1分、そのままなら true
    mutating func noteTask(isDone: Bool, _ now: Date) -> Bool {
        guard isDone else { taskDone = nil; return false }
        guard let since = taskDone else { taskDone = now; return false }
        return now.timeIntervalSince(since) >= 50
    }
    mutating func noteGone(_ now: Date, isEmpty: Bool) {
        if eventGone == nil { eventGone = now }
        isCalendarEmpty = isEmpty
    }
    /// 約2分続けて見つからなければ、削除されたとみなす。カレンダーが空なら1時間
    func isEventGone(_ now: Date) -> Bool { eventGone.map { now.timeIntervalSince($0) >= (isCalendarEmpty ? 3600 : 110) } ?? false }
}

// MARK: - 保存先の自動選択

/// 設定で選んでいないとき、名前で保存先を決めるカレンダー
enum CalendarNames {
    static let travel = ["移動・宿泊", "移動", "Travel", "行程", "이동"], tasks = ["リマインダー", "Reminders", "提醒事项", "미리 알림"]
    /// 名前が一致する番号。候補の順を優先し、前後の空白と大文字・小文字、全角・半角の違いは問わない
    static func match(_ titles: [String], _ names: [String]) -> Int? {
        func plain(_ text: String) -> String { text.trimmingCharacters(in: .whitespacesAndNewlines).folding(options: [.caseInsensitive, .widthInsensitive], locale: nil) }
        let titles = titles.map(plain)
        return names.lazy.compactMap { titles.firstIndex(of: plain($0)) }.first
    }
}

// MARK: - ショートカット

/// パネルで使う、修飾キーなしのショートカット（Google カレンダーと同じキー）
enum PanelKey: Equatable {
    case next, previous, today, create, edit, delete, undo, goTo, reload, settings, list

    private static let letters: [Character: PanelKey] = ["n": .next, "j": .next, "p": .previous, "k": .previous, "t": .today, "c": .create, "e": .edit, "z": .undo, "g": .goTo, "r": .reload, "s": .settings, "?": .list]
    private static let positions: [UInt16: PanelKey] = [45: .next, 38: .next, 35: .previous, 40: .previous, 17: .today, 8: .create, 14: .edit, 6: .undo, 5: .goTo, 15: .reload, 1: .settings]
    /// characters は、shift 以外の修飾キーを除いた文字
    static func from(characters: String, keyCode: UInt16, shift: Bool) -> PanelKey? {
        if keyCode == 51 || keyCode == 117 { return .delete }
        guard let key = characters.lowercased().first else { return nil }
        if key.isASCII { return letters[key] }
        // かな入力などで英字にならないときは、キーの位置で見る
        return keyCode == 44 && shift ? .list : positions[keyCode]
    }
    /// 押し続けて繰り返してよいのは、週の移動だけ
    var repeats: Bool { self == .next || self == .previous }
}

/// 日付の入力。「15」「1/15」「2027/1/15」「0115」「20270115」。区切りは数字以外なら何でもよい
enum DateEntry {
    static func parse(_ text: String, near now: Date, month: Date, _ calendar: Calendar) -> Date? {
        var gregorian = Calendar(identifier: .gregorian); gregorian.timeZone = calendar.timeZone
        func date(_ y: Int, _ m: Int, _ d: Int) -> Date? {
            guard (1900...2200).contains(y), (1...12).contains(m), (1...31).contains(d), let found = gregorian.date(from: DateComponents(year: y, month: m, day: d)) else { return nil }
            return gregorian.component(.day, from: found) == d ? found : nil   // 2/30 などは、翌月に送らない
        }
        /// 年を省いたら、今日にいちばん近い年
        func nearest(_ m: Int, _ d: Int) -> Date? {
            let year = gregorian.component(.year, from: now)
            return (year - 1...year + 1).compactMap { date($0, m, d) }.min { abs($0.timeIntervalSince(now)) < abs($1.timeIntervalSince(now)) }
        }
        let half = text.applyingTransform(.fullwidthToHalfwidth, reverse: false) ?? text
        let parts = half.split { !("0"..."9").contains($0) }.map(String.init), n = parts.compactMap { Int($0) }
        guard n.count == parts.count else { return nil }
        switch n.count {
        case 1:
            if parts[0].count <= 2 { return date(gregorian.component(.year, from: month), gregorian.component(.month, from: month), n[0]) }
            if parts[0].count == 4 { return nearest(n[0] / 100, n[0] % 100) }
            return parts[0].count == 8 ? date(n[0] / 10000, n[0] / 100 % 100, n[0] % 100) : nil
        case 2: return nearest(n[0], n[1])
        case 3: return n[2] >= 1000 ? date(n[2], n[0], n[1]) : date(n[0] < 100 ? 2000 + n[0] : n[0], n[1], n[2])
        default: return nil
        }
    }
}

// MARK: - 月の表

enum MonthGrid {
    /// その月を含む6週間（42日）。週の始まりは calendar.firstWeekday に従う
    static func days(of month: Date, _ calendar: Calendar) -> [Date] {
        guard let first = calendar.dateInterval(of: .month, for: month)?.start else { return [] }
        let lead = (calendar.component(.weekday, from: first) - calendar.firstWeekday + 7) % 7
        return (0..<42).compactMap { calendar.date(byAdding: .day, value: $0 - lead, to: first) }
    }
    static func weekdaySymbols(_ calendar: Calendar) -> [(symbol: String, weekday: Int)] {
        (0..<7).map { let index = (calendar.firstWeekday - 1 + $0) % 7; return (calendar.veryShortStandaloneWeekdaySymbols[index], index + 1) }
    }
}

// MARK: - 天気

enum Sky: String {
    case clear, partly, cloudy, fog, drizzle, rain, heavyRain, sleet, snow, thunder

    /// WMO の天気コード（Open-Meteo の weather_code）
    init(code: Int) {
        switch code {
        case 0, 1: self = .clear
        case 2: self = .partly
        case 45, 48: self = .fog
        case 51, 53, 55: self = .drizzle
        case 61, 63, 80, 81: self = .rain
        case 65, 82: self = .heavyRain
        case 56, 57, 66, 67: self = .sleet
        case 71, 73, 75, 77, 85, 86: self = .snow
        case 95, 96, 99: self = .thunder
        default: self = .cloudy
        }
    }
    func symbol(day: Bool) -> String {
        switch self {
        case .clear: return day ? "sun.max.fill" : "moon.stars.fill"
        case .partly: return day ? "cloud.sun.fill" : "cloud.moon.fill"
        case .cloudy: return "cloud.fill"
        case .fog: return "cloud.fog.fill"
        case .drizzle: return "cloud.drizzle.fill"
        case .rain: return "cloud.rain.fill"
        case .heavyRain: return "cloud.heavyrain.fill"
        case .sleet: return "cloud.sleet.fill"
        case .snow: return "cloud.snow.fill"
        case .thunder: return "cloud.bolt.rain.fill"
        }
    }
    var name: String { L("sky." + rawValue) }
}

struct Weather: Equatable {
    struct Hour: Equatable, Identifiable { let id: Int; let label: String; let temperature: Double; let sky: Sky; let isDay: Bool }
    struct Day: Equatable, Identifiable { let id: Int; let date: Date; let sky: Sky; let high: Double; let low: Double; let rainChance: Int? }
    /// 予報の日付は場所の現地の日付。Mac の時間帯に左右されないよう、UTC の暦で扱う
    static let dayCalendar: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "UTC")!; return c }()
    let temperature: Double
    let sky: Sky
    let isDay: Bool
    let high: Double
    let low: Double
    let rainChance: Int?
    let hours: [Hour]
    let days: [Day]
    /// 過ぎた7日間の実績
    var past: [Day] = []
    var fetched = Date()
    /// その日の予報。なければ nil（過ぎた日と、7日より先）
    func day(_ date: Date, _ calendar: Calendar) -> Day? {
        var local = Calendar(identifier: .gregorian); local.timeZone = calendar.timeZone
        let wanted = local.dateComponents([.year, .month, .day], from: date)
        return days.first { Self.dayCalendar.dateComponents([.year, .month, .day], from: $0.date) == wanted }
    }

    static func url(latitude: Double, longitude: Double) -> URL {
        // 約1km単位に丸めて送る
        let position = String(format: "latitude=%.2f&longitude=%.2f", locale: Locale(identifier: "en_US_POSIX"), latitude, longitude)
        return URL(string: "https://api.open-meteo.com/v1/forecast?\(position)&current=temperature_2m,weather_code,is_day&hourly=temperature_2m,weather_code,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=auto&forecast_days=7&past_days=7&forecast_hours=13")!
    }

    static func parse(_ data: Data) throws -> Weather {
        struct Reply: Decodable {
            struct Current: Decodable { let time: String; let temperature_2m: Double; let weather_code: Int; let is_day: Int }
            struct Hourly: Decodable { let time: [String]; let temperature_2m: [Double?]; let weather_code: [Int?]; let is_day: [Int?] }
            struct Daily: Decodable { let time: [String]; let weather_code: [Int?]; let temperature_2m_max: [Double?]; let temperature_2m_min: [Double?]; let precipitation_probability_max: [Int?]? }
            let current: Current; let hourly: Hourly; let daily: Daily
        }
        let reply = try JSONDecoder().decode(Reply.self, from: data)
        let now = reply.current, count = min(reply.hourly.time.count, reply.hourly.temperature_2m.count, reply.hourly.weather_code.count, reply.hourly.is_day.count)
        // いまの時間を除き、3時間おきに4つ
        let hours: [Hour] = stride(from: 3, to: count, by: 3).prefix(4).compactMap { index in
            guard let temperature = reply.hourly.temperature_2m[index], let code = reply.hourly.weather_code[index],
                  let hour = Int(reply.hourly.time[index].suffix(5).prefix(2)) else { return nil }
            return Hour(id: index, label: "\(hour)", temperature: temperature, sky: Sky(code: code), isDay: reply.hourly.is_day[index] != 0)
        }
        let daily = reply.daily
        // 先頭に過ぎた日が付くので、今日の位置を日付で探す
        let today = daily.time.firstIndex(of: String(now.time.prefix(10))) ?? 0
        let all: [Day] = daily.time.indices.compactMap { index in
            let parts = daily.time[index].split(separator: "-").compactMap { Int($0) }
            func value<T>(_ list: [T?]?) -> T? { list.flatMap { $0.indices.contains(index) ? $0[index] : nil } }
            guard parts.count == 3, let date = dayCalendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])),
                  let code = value(daily.weather_code), let high = value(daily.temperature_2m_max), let low = value(daily.temperature_2m_min) else { return nil }
            return Day(id: index - today, date: date, sky: Sky(code: code), high: high, low: low, rainChance: value(daily.precipitation_probability_max))
        }
        func first<T>(_ list: [T?]?) -> T? { list.flatMap { $0.indices.contains(today) ? $0[today] : nil } }
        return Weather(temperature: now.temperature_2m, sky: Sky(code: now.weather_code), isDay: now.is_day != 0,
                       high: first(daily.temperature_2m_max) ?? now.temperature_2m,
                       low: first(daily.temperature_2m_min) ?? now.temperature_2m,
                       rainChance: first(daily.precipitation_probability_max), hours: hours, days: all.filter { (0..<7).contains($0.id) }, past: all.filter { $0.id < 0 })
    }
    /// −0° と表示しない
    static func degrees(_ value: Double) -> String { "\(Int(value.rounded()))°" }
    /// 閉じているときの「9-4」（今日の最高-最低）。氷点下があるときは、マイナスと紛れないよう「3/-2」
    var compactRange: String {
        let top = Int(high.rounded()), bottom = Int(low.rounded())
        return "\(top)\(top < 0 || bottom < 0 ? "/" : "-")\(bottom)"
    }
}

// MARK: - 服装の記録

/// 外出した日の服装と、その日に会った人。1回の外出で1件
struct Outfit: Identifiable, Codable, Equatable {
    let id: String
    var day: String          // 2027-01-02 の形
    var wear = ""
    var people = ""          // 入力したまま。「、」かカンマか改行で区切る
    var place = ""
    /// 写真のファイル名。撮った時刻で始まるので、名前の順が撮った順
    var photos: [String] = []
    /// 削除した写真の控え。別の端末から戻ってこないように残す
    var removedPhotos: [String] = []
    /// 最後に編集した時刻。1.47 までの記録にはない
    var updated = Date.distantPast
    /// 削除した記録も、印だけを残す。ファイルがないことと、まだ届いていないことを区別するため
    var deleted = false
    init(id: String, day: String) { self.id = id; self.day = day }
    private enum CodingKeys: String, CodingKey { case id, day, wear, people, place, photos, removedPhotos, updated, deleted }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id); day = try c.decode(String.self, forKey: .day)
        wear = try c.decodeIfPresent(String.self, forKey: .wear) ?? ""; people = try c.decodeIfPresent(String.self, forKey: .people) ?? ""; place = try c.decodeIfPresent(String.self, forKey: .place) ?? ""
        photos = try c.decodeIfPresent([String].self, forKey: .photos) ?? []; removedPhotos = try c.decodeIfPresent([String].self, forKey: .removedPhotos) ?? []
        updated = try c.decodeIfPresent(Date.self, forKey: .updated) ?? .distantPast; deleted = try c.decodeIfPresent(Bool.self, forKey: .deleted) ?? false
    }
    /// まだ何も入れていない
    var isBlank: Bool { photos.isEmpty && [wear, people, place].allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } }
    mutating func removePhoto(_ name: String) { photos.removeAll { $0 == name }; if !removedPhotos.contains(name) { removedPhotos = (removedPhotos + [name]).sorted() } }
    /// 内容を消して、削除の印だけにする
    mutating func erase() { photos.forEach { removePhoto($0) }; wear = ""; people = ""; place = ""; deleted = true }
    /// その人と、この記録より前の日に会ったときの記録。新しい順
    static func previous(_ items: [Outfit], with name: String, before item: Outfit) -> [Outfit] {
        items.filter { $0.id != item.id && $0.day < item.day && $0.names.contains(name) }.sorted { ($0.day, $0.id) > ($1.day, $1.id) }
    }

    /// 「・」は外国の人の名前に使うので、区切りにしない
    var names: [String] {
        var seen = Set<String>()
        return people.components(separatedBy: CharacterSet(charactersIn: "、,，\n")).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty && seen.insert($0).inserted }
    }
    mutating func addPerson(_ name: String) { if !names.contains(name) { people = (names + [name]).joined(separator: "、") } }
    var date: Date? { Milestone(id: id, day: day, title: "").date }
    /// これまでに入れた人。回数の多い順、同じなら最近の順
    static func known(_ items: [Outfit]) -> [String] {
        var count: [String: (Int, String)] = [:]
        for item in items { for name in item.names { let old = count[name] ?? (0, ""); count[name] = (old.0 + 1, max(old.1, item.day)) } }
        return count.sorted { ($0.value.0, $0.value.1, $1.key) > ($1.value.0, $1.value.1, $0.key) }.map(\.key)
    }
}
/// iPhone と Mac の記録を1つにまとめる
enum OutfitMerge {
    /// 文字と日付は新しい編集を採り、写真は両方を残す。どちらの端末で行っても、同じ結果になる
    static func merged(_ a: Outfit, _ b: Outfit) -> Outfit {
        func rank(_ item: Outfit) -> (Date, String) { (item.updated, [item.deleted ? "1" : "0", item.day, item.wear, item.people, item.place].joined(separator: "\n")) }
        var item = rank(a) >= rank(b) ? a : b
        let removed = Set(a.removedPhotos + b.removedPhotos)
        item.removedPhotos = removed.sorted()
        item.photos = Set(a.photos + b.photos).subtracting(removed).sorted()
        if item.deleted { item.erase() }
        return item
    }
    /// 片方にしかない記録は残す。並びは a、b だけにあるもの、の順
    static func merged(_ a: [Outfit], _ b: [Outfit]) -> [Outfit] {
        var list: [Outfit] = [], index: [String: Int] = [:]
        for item in a + b {
            if let at = index[item.id] { list[at] = merged(list[at], item) } else { index[item.id] = list.count; list.append(item) }
        }
        return list
    }
    /// ファイル名に使ってよいか。フォルダーの外を指す名前を受け付けない
    static func isSafe(_ name: String) -> Bool { !name.isEmpty && name.count <= 100 && name.unicodeScalars.allSatisfy { $0.isASCII && ($0.properties.isAlphabetic || ("0"..."9").contains($0) || $0 == "-") } }
}
/// 一覧の1行。人ごとの表示では、2人に会った日を2行に分ける
struct OutfitRow: Identifiable, Equatable {
    let item: Outfit, person: String
    var id: String { item.id + "\t" + person }
    static func order(byPerson: Bool) -> [KeyPathComparator<OutfitRow>] {
        let day = KeyPathComparator(\OutfitRow.item.day, order: .reverse)
        return byPerson ? [KeyPathComparator(\OutfitRow.person), day] : [day]
    }
    static func rows(_ items: [Outfit], byPerson: Bool, query: String, order: [KeyPathComparator<OutfitRow>]) -> [OutfitRow] {
        let query = query.trimmingCharacters(in: .whitespaces)
        let all = items.flatMap { item -> [OutfitRow] in
            let names = item.names
            return byPerson && !names.isEmpty ? names.map { OutfitRow(item: item, person: $0) } : [OutfitRow(item: item, person: names.joined(separator: "、"))]
        }.filter { row in query.isEmpty || [row.person, row.item.wear, row.item.place].contains { $0.localizedStandardContains(query) } }.sorted(using: order)
        // 人ごとでは、会った人のない記録を後ろにまとめる
        return byPerson ? all.filter { !$0.person.isEmpty } + all.filter { $0.person.isEmpty } : all
    }
}

// MARK: - 体重の記録

struct WeightRecord: Identifiable, Codable, Equatable {
    var id = UUID().uuidString
    let date: Date
    let kg: Double
    /// eufy Life から取り込んだもの。元の記録の番号と、体脂肪率など
    var cloud: String? = nil
    var body: BodyValues? = nil
    static let range = 20.0...250.0
    /// 手で入力した体重。全角の数字も読む
    static func parse(_ text: String) -> Double? {
        let plain = (text.applyingTransform(.fullwidthToHalfwidth, reverse: false) ?? text).trimmingCharacters(in: .whitespaces)
        return Double(plain).flatMap { range.contains($0) ? $0 : nil }
    }
}
/// 体脂肪率など。体重計が測れなかった項目は nil
struct BodyValues: Codable, Equatable {
    var fat, muscle, bmi, water, bone, bmr, age, visceral: Double?
    var isEmpty: Bool { self == BodyValues() }
}
/// eufy Life のサーバーにある1回分の記録
struct CloudWeight: Equatable {
    let customer: String, date: Date, kg: Double, body: BodyValues
    var key: String { "\(customer)_\(Int(date.timeIntervalSince1970))" }
    /// 読めない返事は nil。ok が false ならトークンが無効
    static func parse(_ data: Data) -> (ok: Bool, records: [CloudWeight])? {
        guard let reply = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let code = (reply["res_code"] as? NSNumber)?.intValue else { return nil }
        let list = reply["data"] as? [[String: Any]] ?? []
        return (code == 1, list.compactMap { item in
            func number(_ value: Any?) -> Double? { (value as? NSNumber).map(\.doubleValue).flatMap { $0 > 0 ? $0 : nil } }
            // update_time はサーバーでまとめて書き換わることがあるので、測った時刻の create_time を先に使う
            guard let customer = item["customer_id"] as? String, !customer.isEmpty, let scale = item["scale_data"] as? [String: Any],
                  let time = number(item["create_time"]) ?? number(item["update_time"]),
                  let kg = number(scale["weight"]).map({ $0 / 10 }), WeightRecord.range.contains(kg) else { return nil }
            func value(_ key: String) -> Double? { number(scale[key]) }
            return CloudWeight(customer: customer, date: Date(timeIntervalSince1970: time), kg: kg,
                               body: BodyValues(fat: value("body_fat"), muscle: value("muscle_mass"), bmi: value("bmi"), water: value("water"), bone: value("bone_mass"), bmr: value("bmr"), age: value("body_age"), visceral: value("visceral_fat")))
        })
    }
}
struct EufyProfile: Equatable, Identifiable {
    let id: String, date: Date, kg: Double
    /// 記録にある人と、それぞれの最新の記録。新しい順
    static func list(_ records: [CloudWeight]) -> [EufyProfile] {
        Dictionary(grouping: records, by: \.customer).compactMap { id, items in items.max { $0.date < $1.date }.map { EufyProfile(id: id, date: $0.date, kg: $0.kg) } }.sorted { ($0.date, $0.id) > ($1.date, $1.id) }
    }
}
/// グラフの近似曲線。日ごとの上下をならし、ゆるやかな増減を見せる
enum TrendCurve {
    struct Point: Equatable, Identifiable { let date: Date, value: Double; var id: Date { date } }
    /// 各時点の近くの記録ほど重く見て、直線を当てはめる（局所回帰）。3件未満か、同じ時刻だけなら出さない
    static func points(_ data: [(date: Date, value: Double)], count: Int = 80) -> [Point] {
        guard data.count >= 3, count > 1, let first = data.map(\.date).min(), let last = data.map(\.date).max(), last > first else { return [] }
        let span = last.timeIntervalSince(first), width = max(span / 10, 2 * 86400)
        return (0..<count).map { index in
            let at = span * Double(index) / Double(count - 1)
            var w = 0.0, wx = 0.0, wy = 0.0, wxx = 0.0, wxy = 0.0
            for item in data {
                let x = (item.date.timeIntervalSince(first) - at) / width, weight = exp(-x * x / 2)
                w += weight; wx += weight * x; wy += weight * item.value; wxx += weight * x * x; wxy += weight * x * item.value
            }
            let spread = w * wxx - wx * wx
            // 近くに1か所しか記録がないときは、傾きを決められないので平均にする
            return Point(date: first.addingTimeInterval(at), value: spread > 1e-9 * w * w ? (wxx * wy - wx * wxy) / spread : wy / w)
        }
    }
}
/// 削除した記録の控え。サーバーから取り込み直して、元に戻さないため
struct RemovedWeight: Codable, Equatable { var cloud: String?; let date: Date; let kg: Double }
enum WeightMerge {
    /// Bluetooth で受けた記録と、サーバーの記録が同じ計測か。サーバーの体重は0.1kg単位
    static func isSame(_ date: Date, _ kg: Double, _ item: CloudWeight) -> Bool { abs(date.timeIntervalSince(item.date)) <= 600 && abs(kg - item.kg) <= 0.15 }
    static func merged(_ items: [WeightRecord], _ new: [CloudWeight], removed: [RemovedWeight]) -> [WeightRecord] {
        var items = items
        var index = Dictionary(items.enumerated().compactMap { i, item in item.cloud.map { ($0, i) } }) { first, _ in first }
        for item in new.sorted(by: { $0.date < $1.date }) {
            if removed.contains(where: { $0.cloud == item.key || ($0.cloud == nil && isSame($0.date, $0.kg, item)) }) { continue }
            let body = item.body.isEmpty ? nil : item.body
            if let i = index[item.key] { if let body { items[i].body = body } }
            else if let i = items.indices.filter({ items[$0].cloud == nil && isSame(items[$0].date, items[$0].kg, item) }).min(by: { abs(items[$0].date.timeIntervalSince(item.date)) < abs(items[$1].date.timeIntervalSince(item.date)) }) {
                items[i].cloud = item.key; items[i].body = body; index[item.key] = i
            } else { index[item.key] = items.count; items.append(WeightRecord(date: item.date, kg: item.kg, cloud: item.key, body: body)) }
        }
        return items.sorted { $0.date < $1.date }
    }
}
/// eufy Smart Scale P2（T9148）・P2 Pro（T9149）が周囲に知らせている内容。
/// 形は MIT ライセンスの eufylife-ble-client（bdr99）による。先頭の2バイトは会社の番号で、CoreBluetooth では付いたまま届く
struct ScalePacket: Equatable {
    let kg: Double
    let isFinal: Bool
    init(kg: Double, isFinal: Bool) { self.kg = kg; self.isFinal = isFinal }
    init?(_ data: Data) {
        let bytes = [UInt8](data)
        guard bytes.count == 21, bytes[8] == 0xCF else { return nil }
        kg = Double(Int(bytes[12]) << 8 | Int(bytes[11])) / 100
        isFinal = bytes[17] == 0
    }
    static func isScale(_ name: String?) -> Bool { name.map { $0.hasPrefix("eufy T9148") || $0.hasPrefix("eufy T9149") } ?? false }
}
/// 1回の計測につき、決まった体重を1度だけ返す。体重計は、決まったあとも同じ体重を知らせ続ける
struct WeighIn {
    static let gap: TimeInterval = 60
    private var measuring = false, reported = false
    private var heard: Date?
    /// last は直前に受け取った体重。途中を受け取れず、同じ値だけが届いたときは、前回の残りとみなす
    mutating func handle(_ packet: ScalePacket, at now: Date, last: Double?) -> Double? {
        if let heard, now.timeIntervalSince(heard) > Self.gap { measuring = false; reported = false }
        heard = now
        guard packet.isFinal else { if packet.kg > 0 { measuring = true; reported = false }; return nil }
        guard !reported, WeightRecord.range.contains(packet.kg), measuring || packet.kg != last else { return nil }
        reported = true; measuring = false
        return packet.kg
    }
    /// 家族や荷物の重さを混ぜないよう、前の記録と5kgを超えて異なるものは確かめる
    static func isUsual(_ kg: Double, last: WeightRecord?) -> Bool { last.map { abs($0.kg - kg) <= 5 } ?? true }
}

// MARK: - 天気の記録

/// その日の天気の控え。日付（2026-12-30 の形）ごとに1つ
struct WeatherRecord: Codable, Equatable {
    var sky: String, high: Double, low: Double
    var place: String, latitude: Double, longitude: Double
}
enum WeatherLog {
    static let first = "2026-12-30"   // 記録を始めた日
    /// 今日の分は取得のたびに新しくし、過ぎた日は実績で確定する。
    /// 場所を変えたあとに、前の場所で記録した日を書き換えない
    static func merged(_ log: [String: WeatherRecord], _ weather: Weather, place: String, latitude: Double, longitude: Double) -> [String: WeatherRecord] {
        var log = log
        for day in weather.past + weather.days.filter({ $0.id == 0 }) {
            let key = Milestone.text(day.date, TimeZone(identifier: "UTC")!)
            guard key >= first else { continue }
            if day.id < 0, let old = log[key], abs(old.latitude - latitude) > 0.01 || abs(old.longitude - longitude) > 0.01 { continue }
            log[key] = WeatherRecord(sky: day.sky.rawValue, high: day.high, low: day.low, place: place, latitude: (latitude * 100).rounded() / 100, longitude: (longitude * 100).rounded() / 100)
        }
        return log
    }
}

// MARK: - 修飾キーの2度押し

/// 2度押しに使うキー（設定で選ぶ）
enum TapKey: String, CaseIterable, Identifiable {
    case shift, control, option, command
    static let key = "doubleTapKey"
    var id: String { rawValue }
    var label: String { ["shift": "⇧ shift", "control": "⌃ control", "option": "⌥ option", "command": "⌘ command"][rawValue]! }
}

/// 選んだ修飾キーだけを短く2回押して離したか。2回目を離した時点で決める。
/// activity はキー・クリック・スクロールの累計。間に増えていたら（⌃C、⌃クリックなど）数えない
struct ModifierDoubleTap {
    static let limit = 0.4   // 押している長さと、1回目と2回目の間
    enum Keys { case none, target, other }
    private var pressed: (time: Double, activity: UInt32)?
    private var tapped: (time: Double, activity: UInt32)?
    private var blocked = false   // ほかの修飾キーが混ざったら、すべて離すまで待つ

    mutating func handle(_ keys: Keys, time: Double, activity: UInt32) -> Bool {
        switch keys {
        case .other: pressed = nil; tapped = nil; blocked = true
        case .target:
            guard !blocked, pressed == nil else { return false }   // 左右のもう一方を足しても、1回のまま
            if let tap = tapped, time - tap.time > Self.limit || tap.activity != activity { tapped = nil }
            pressed = (time, activity)
        case .none:
            blocked = false
            guard let press = pressed else { return false }
            pressed = nil
            guard time - press.time <= Self.limit, press.activity == activity else { tapped = nil; return false }
            if tapped != nil { tapped = nil; return true }
            tapped = (time, activity)
        }
        return false
    }
}
