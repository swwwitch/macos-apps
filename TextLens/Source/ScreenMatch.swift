import Foundation

/// Finds a typed query in recognized lines. OCR puts spaces between Japanese characters and
/// mixes full- and half-width forms, so both sides are compared without spaces, case or width.
enum ScreenMatch {
    struct Options {
        var matchCase = false
        var ignoreSpaces = true
        var matchWidth = false

        var folding: String.CompareOptions {
            var flags: String.CompareOptions = []
            if !matchCase { flags.insert(.caseInsensitive) }
            if !matchWidth { flags.insert(.widthInsensitive) }
            return flags
        }
    }

    /// The folded characters of one original character (usually one, sometimes none or several).
    static func fold(_ character: Character, options: Options) -> [Character] {
        if options.ignoreSpaces && character.isWhitespace { return [] }
        return Array(String(character).folding(options: options.folding, locale: nil))
    }

    static func folded(_ text: String, options: Options = Options()) -> [Character] {
        text.flatMap { fold($0, options: options) }
    }

    /// Ranges of `query` in `text`, not overlapping, in reading order. Each range covers whole original characters.
    static func ranges(of query: String, in text: String, options: Options = Options()) -> [Range<String.Index>] {
        let needle = folded(query, options: options)
        guard !needle.isEmpty else { return [] }
        var hay: [Character] = []
        var origin: [Range<String.Index>] = []   // original character for each folded character
        var index = text.startIndex
        while index < text.endIndex {
            let next = text.index(after: index)
            for c in fold(text[index], options: options) { hay.append(c); origin.append(index..<next) }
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
