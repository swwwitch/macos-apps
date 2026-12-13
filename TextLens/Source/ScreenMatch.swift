import Foundation

/// Finds a typed query in recognized lines. OCR puts spaces between Japanese characters and
/// mixes full- and half-width forms, so both sides are compared without spaces, case or width.
enum ScreenMatch {
    /// The folded characters of one original character (usually one, sometimes none or several).
    static func fold(_ character: Character) -> [Character] {
        if character.isWhitespace { return [] }
        return Array(String(character).folding(options: [.caseInsensitive, .widthInsensitive], locale: nil))
    }

    static func folded(_ text: String) -> [Character] { text.flatMap(fold) }

    /// Ranges of `query` in `text`, not overlapping, in reading order. Each range covers whole original characters.
    static func ranges(of query: String, in text: String) -> [Range<String.Index>] {
        let needle = folded(query)
        guard !needle.isEmpty else { return [] }
        var hay: [Character] = []
        var origin: [Range<String.Index>] = []   // original character for each folded character
        var index = text.startIndex
        while index < text.endIndex {
            let next = text.index(after: index)
            for c in fold(text[index]) { hay.append(c); origin.append(index..<next) }
            index = next
        }
        guard hay.count >= needle.count else { return [] }
        var found: [Range<String.Index>] = []
        var start = 0
        while start + needle.count <= hay.count {
            if hay[start] == needle[0] && Array(hay[start..<start + needle.count]) == needle {
                found.append(origin[start].lowerBound..<origin[start + needle.count - 1].upperBound)
                start += needle.count
            } else {
                start += 1
            }
        }
        return found
    }
}
