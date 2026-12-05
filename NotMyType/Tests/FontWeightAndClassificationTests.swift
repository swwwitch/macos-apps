import Foundation

struct SmartSet: Codable, Identifiable, Hashable, Sendable { var id = UUID() }

@main struct FontWeightAndClassificationTests {
    struct Fixture: Decodable { var cases: [Case] }
    struct Case: Decodable { var family: String; var style: String; var name: String; var normalized: String; var score: Int }
    static func face(_ family: String, _ style: String, _ name: String) -> FontFace {
        FontFace(postScriptName: name, family: family, style: style, fullName: family + " " + style)
    }
    static func main() throws {
        let fixture = try JSONDecoder().decode(Fixture.self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        for c in fixture.cases {
            precondition(FontWeightOrder.normalize(c.style) == c.normalized, "normalize: \(c.style)")
            let f = face(c.family, c.style, c.name)
            precondition(FontWeightOrder.score(f) == c.score, "score: \(c.family) / \(c.style): \(FontWeightOrder.score(f)) != \(c.score)")
            precondition(FontWeightOrder.score(f) == c.score, "cached score")
        }
        // A collection sorts by its lightest face; equal scores keep PostScript order.
        let bold = face("Example", "Bold", "Z-Bold"), light = face("Example", "Light", "A-Light")
        let collection = FontFile(path: "/test/collection.ttc", faces: [bold, light])
        let regular = FontFile(path: "/test/regular.otf", faces: [face("Example", "Regular", "B-Regular")])
        precondition(FontWeightOrder.sorted([regular, collection]).map(\.id) == [collection.id, regular.id])
        let faces = FontWeightOrder.sorted([(file: collection, face: bold), (file: collection, face: light)])
        precondition(faces.map(\.face.postScriptName) == ["A-Light", "Z-Bold"])

        var staticFont = FontFile(path: "/test/Neokuro-Regular.otf", faces: [face("Neokuro", "Regular", "Neokuro-Regular")])
        staticFont.isVariable = false
        var vf = FontFile(path: "/test/NeokuroVF.ttf", faces: [face("Neokuro VF", "Regular", "NeokuroVF-Regular")])
        vf.isVariable = false // old metadata must also classify correctly
        precondition(!FontKind.variable.matches(staticFont) && FontKind.variable.matches(vf))
        var unrelated = FontFile(path: "/test/other.ttf", faces: [face("Neokuro Poster", "Regular", "NeokuroPoster-Regular")])
        precondition(!unrelated.isVariableFont && !FontClassification.isNeokuro(unrelated.faces[0]))
        unrelated.isVariable = true
        precondition(unrelated.isVariableFont)
        precondition(FontClassification.isNeokuroVariable(face("", "", "NeokuroVF-Bold")))
        precondition(!FontClassification.isNeokuroVariable(face("", "", "NeokuroVFake")))
        let restored = try JSONDecoder().decode(FontFile.self, from: JSONEncoder().encode(vf))
        precondition(restored.id == vf.id && restored.isVariable == false && restored.isVariableFont)
#if !LITE
        precondition(staticFont.isAdobeFontsCatalog && vf.isAdobeFontsCatalog)
        precondition(!unrelated.isAdobeFontsCatalog)
        precondition(SystemFolder.of(vf.path) != .adobeFonts) // classification does not change activation ownership
        let adobe = FontFile(path: SystemFolder.adobeFonts.path + "/.font.otf", faces: unrelated.faces)
        precondition(adobe.isAdobeFontsCatalog)
#endif
        print("PASS \(fixture.cases.count) JSX parity cases, cache, collection ordering, Neokuro classification, legacy metadata round-trip")
    }
}
