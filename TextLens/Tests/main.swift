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
