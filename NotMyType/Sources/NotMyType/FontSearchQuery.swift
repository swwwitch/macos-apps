import Foundation

/// A leading caret requests a literal, case-insensitive prefix, not a regex.
struct FontSearchQuery {
    let text: String
    let isPrefix: Bool
    var isEmpty: Bool { text.isEmpty }

    init(_ input: String) {
        let trimmed = input.trimmingCharacters(in: .whitespaces)
        isPrefix = trimmed.hasPrefix("^")
        text = isPrefix ? String(trimmed.dropFirst()) : trimmed
    }

    func matches(_ value: String) -> Bool {
        if isEmpty { return true }
        if isPrefix {
            return value.range(of: text, options: [.anchored, .caseInsensitive], locale: .current) != nil
        }
        return value.localizedCaseInsensitiveContains(text)
    }
}
