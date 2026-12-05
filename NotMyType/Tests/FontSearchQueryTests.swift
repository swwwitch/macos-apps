import Foundation

@main struct FontSearchQueryTests {
    static func main() {
        let cases: [(String, String, Bool)] = [
            ("AH", "ABC-AH-Regular", true), ("^AH", "ABC-AH-Regular", false),
            ("^AH", "AH-Regular", true), ("^ah", "AH-Regular", true),
            (" ^AH ", "AH-Regular", true), ("^AH", "Regular", false),
            ("^あ", "あおぞら", true), ("^あ", "新あおぞら", false),
            ("", "Any", true), ("   ", "Any", true), ("^", "Any", true),
            ("^", "", true), ("^A.", "AB", false), ("^A.", "A.Font", true),
            ("A[", "A[Font", true), ("^A[", "A[Font", true),
            ("^^AH", "^AH-Regular", true), ("^AH", "", false),
            ("^é", "e\u{301}cole", true)
        ]
        for (input, value, expected) in cases {
            precondition(FontSearchQuery(input).matches(value) == expected, "\(input): \(value)")
        }
        let names = ["別名", "AnotherFamily", "AH-PostScript", "Another Full Name"]
        precondition(names.contains(where: FontSearchQuery("^AH").matches))
        precondition(!names.contains(where: FontSearchQuery("^PostScript").matches))
        // A large list must not require regex compilation per font.
        let query = FontSearchQuery("^AH")
        let namesLarge = (0..<40_000).map { $0 % 2 == 0 ? "AH-Font\($0)" : "Other-AH\($0)" }
        let start = Date()
        precondition(namesLarge.filter(query.matches).count == 20_000)
        print("PASS \(cases.count + 3) search checks; 40,000 names in \(Date().timeIntervalSince(start)) s")
    }
}
