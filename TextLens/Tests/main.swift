import Foundation
func check(_ condition: @autoclosure () -> Bool, _ message: String) { if !condition() { fatalError(message) } }
check(OCRText.clean("日 本 語\nHello world (test)", join: true, parens: true) == "日本語\nHello world （test）", "Japanese spacing, Latin words and line breaks")
check(OCRText.clean("日 本 (A)", join: false, parens: false) == "日 本 (A)", "disabled rules preserve original")
check(OCRText.clean("日\t本　語", join: true, parens: false) == "日本語", "horizontal Japanese spacing")
check(OCRText.clean("", join: true, parens: true).isEmpty, "empty input")
print("PASS: formatting preserves lines and Latin spaces; preferences disable rules")

// Screen search matching
func spans(_ q: String, _ t: String) -> [String] { ScreenMatch.ranges(of: q, in: t).map { String(t[$0]) } }
check(spans("日本語", "日 本 語の本") == ["日 本 語"], "OCR spaces between Japanese characters are ignored")
check(spans("abc", "xABCx abc") == ["ABC", "abc"], "case-insensitive, all matches")
check(spans("ＡＢ１", "ab1") == ["ab1"], "full-width query matches half-width text")
check(spans("テスト", "ﾃｽﾄです") == ["ﾃｽﾄ"], "half-width katakana")
check(spans("aa", "aaaa") == ["aa", "aa"], "matches do not overlap")
check(spans("ガ", "カ") == [], "voiced marks are not ignored")
check(spans(" ", "a b").isEmpty && spans("", "abc").isEmpty, "blank query finds nothing")
check(spans("文字", "😀文字😀") == ["文字"], "ranges stay on character boundaries")
print("PASS: screen search matching ignores case, width and OCR spaces")

check(spans("abc", "Ａ Bｃ") == ["Ａ Bｃ"], "default combined match")
for mask in 0..<8 {
    let options = ScreenMatch.Options(matchCase: mask & 1 != 0, ignoreSpaces: mask & 2 == 0, matchWidth: mask & 4 != 0)
    func matches(_ q: String, _ t: String) -> Bool {
        !ScreenMatch.ranges(of: q, in: t, options: options).isEmpty
    }
    check(matches("a", "A") == !options.matchCase, "case")
    check(matches("ab", "a b") == options.ignoreSpaces, "text spaces")
    check(matches("a　b", "ab") == options.ignoreSpaces, "query spaces")
    check(matches("カ", "ｶ") == !options.matchWidth, "kana width")
    check(matches("A", "Ａ") == !options.matchWidth, "Latin width")
    check(matches("abc", "Ａ Bｃ") == (mask == 0), "combined")
    check(matches("Ａ Bｃ", "Ａ Bｃ"), "exact")
}
print("PASS: all eight screen search option combinations")
