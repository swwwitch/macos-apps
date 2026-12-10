import Foundation
import XCTest
#if canImport(NotMyType)
@testable import NotMyType
#else
@testable import NotMyTypeLite
#endif

final class ComparisonTests: XCTestCase {
    func testSharedSetsAndManualOwnership() throws {
        let shared = UUID(), a = UUID(), manual = UUID()
        var state = ActivationOwnership()
        state.activated([shared, a, manual], owner: "A", alreadyActive: [manual])
        state.activated([shared], owner: "B", alreadyActive: [shared])
        XCTAssertEqual(state.protectedIDs(excluding: "A"), [shared, manual])
        state.released([shared, a, manual], owner: "A")
        XCTAssertEqual(state.groups["B"], [shared])
        XCTAssertEqual(state.protectedIDs(excluding: "B"), [manual])
        state.released([shared], owner: "B")
        XCTAssertTrue(state.groups.isEmpty)
        XCTAssertEqual(state.retained, [manual])
        let restored = try JSONDecoder().decode(ActivationOwnership.self, from: JSONEncoder().encode(state))
        XCTAssertEqual(restored, state)
    }
    func testFailureRetryExplicitOverrideAndMembershipRemoval() {
        let ok = UUID(), failed = UUID(), shared = UUID()
        var state = ActivationOwnership()
        state.activated([ok, failed, shared], owner: "set", alreadyActive: [])
        state.activated([shared], owner: "project", alreadyActive: [shared])
        state.released([ok, shared], owner: "set")
        XCTAssertEqual(state.groups["set"], [failed])
        state.released([shared], owner: nil)
        XCTAssertFalse(state.owned.contains(shared))
        state.reconcile([:])
        XCTAssertTrue(state.groups.isEmpty)
        XCTAssertEqual(state.retained, [failed])
    }
    func testLegacyAndNoteRoundTripAndMergeByPathOnly() throws {
        let legacy = try JSONDecoder().decode(LibraryData.self, from: Data("{}".utf8))
        XCTAssertTrue(legacy.usageNotes.isEmpty)
        let face = FontFace(postScriptName: "Same", family: "Same", style: "Regular", fullName: "Same")
        let a = FontFile(path: "/a.otf", faces: [face])
        let b = FontFile(path: "/b.otf", faces: [face])
        var local = LibraryData(); local.files = [a]
        var remote = LibraryData(); remote.files = [b]
        var note = FontUsageNote(); note.usage = "Web: unverified"; note.licenseURL = "https://example.org/terms"
        remote.usageNotes[b.id.uuidString] = note
        _ = local.merge(remote)
        XCTAssertNil(local.usageNotes[a.id.uuidString])
        XCTAssertEqual(local.usageNotes[b.id.uuidString], note)
        var cache = LibraryEncodingCache()
        let restored = try JSONDecoder().decode(LibraryData.self, from: cache.encode(local))
        XCTAssertEqual(restored.usageNotes, local.usageNotes)
    }
    #if canImport(NotMyType)
    func testCSVQuotesNewlinesFormulaAndUnknown() {
        let face = FontFace(postScriptName: "PS", family: "日本語", style: "Regular", fullName: "日本語")
        let file = FontFile(path: "/test.otf", faces: [face])
        var note = FontUsageNote(); note.source = "=SUM(1,2)"; note.usage = "line1\n\"line2\""
        let csv = FontReport.csv(files: [file], notes: [file.id.uuidString: note], missing: ["Missing"])
        XCTAssertTrue(csv.hasPrefix("\u{feff}"))
        XCTAssertTrue(csv.contains("\"'=SUM(1,2)\""))
        XCTAssertTrue(csv.contains("\"line1\n\"\"line2\"\"\""))
        XCTAssertTrue(csv.contains("Unverified"))
        XCTAssertTrue(csv.contains("Missing from library; unverified"))
    }
    #endif
}
