import Foundation
import XCTest
#if canImport(NotMyType)
@testable import NotMyType
#else
@testable import NotMyTypeLite
#endif

final class PerformanceTests: XCTestCase, @unchecked Sendable {
    private func font(_ name: String, path: String? = nil) -> FontFile {
        FontFile(path: path ?? "/test/\(name).otf", faces: [FontFace(postScriptName: name, family: name, style: "Regular", fullName: name)])
    }

    func testRegistrationDeltaAlsoChecksDuplicates() throws {
        let a = font("Same", path: "/test/a.otf"), b = font("Same", path: "/test/b.otf"), other = font("Other")
        let files = [a, b, other]
        var calls = 0
        let first = try FontStateSnapshot.refresh(files: files, paths: [a.path, other.path], previous: nil,
            exists: { _ in true }, isSystem: { _ in false }, resolve: { f in calls += 1; return f.id == b.id ? .conflict(a.path) : .active })
        XCTAssertEqual(calls, 3)
        calls = 0
        let next = try FontStateSnapshot.refresh(files: files, paths: [b.path, other.path], previous: first,
            exists: { _ in true }, isSystem: { _ in false }, resolve: { f in calls += 1; return f.id == a.id ? .conflict(b.path) : .active })
        XCTAssertEqual(calls, 2)
        XCTAssertEqual(next.states[a.id], .conflict(b.path))
        XCTAssertEqual(next.states[b.id], .active)
        XCTAssertEqual(next.states[other.id], .active)
    }

    func testUnknownAndSamePathExternalChangesForceReconciliation() throws {
        let files = [font("One"), font("Two")]
        let paths = Set(files.map(\.path))
        let first = try FontStateSnapshot.refresh(files: files, paths: paths, previous: nil,
            exists: { _ in true }, isSystem: { _ in false }, resolve: { _ in .active })
        for nextPaths in [paths, paths.union(["/external/unknown.otf"])] {
            var calls = 0
            _ = try FontStateSnapshot.refresh(files: files, paths: nextPaths, previous: first,
                exists: { _ in true }, isSystem: { _ in false }, resolve: { _ in calls += 1; return .inactive })
            XCTAssertEqual(calls, files.count)
        }
    }

    func testMissingRestoredRemovedAndChangedFiles() throws {
        var a = font("One"), b = font("Two")
        let first = try FontStateSnapshot.refresh(files: [a,b], paths: [b.path], previous: nil,
            exists: { $0 != a.path }, isSystem: { _ in false }, resolve: { _ in .active })
        XCTAssertEqual(first.states[a.id], .missing)
        a.faces[0].postScriptName = "NewOne"
        let next = try FontStateSnapshot.refresh(files: [a], paths: [a.path], previous: first,
            exists: { _ in true }, isSystem: { _ in false }, resolve: { _ in .inactive })
        XCTAssertEqual(next.states[a.id], .inactive)
        XCTAssertNil(next.states[b.id])
    }

    func testLargeCatalogDeltaLookupCount() throws {
        let files = (0..<38_000).map { font("Font\($0)") }
        let paths = Set(files.map(\.path))
        let first = try FontStateSnapshot.refresh(files: files, paths: paths, previous: nil,
            exists: { _ in true }, isSystem: { _ in false }, resolve: { _ in .active })
        var calls = 0
        let next = try FontStateSnapshot.refresh(files: files, paths: paths.subtracting([files[0].path]), previous: first,
            exists: { _ in true }, isSystem: { _ in false }, resolve: { _ in calls += 1; return .inactive })
        XCTAssertEqual(calls, 1)
        XCTAssertEqual(next.states.count, 38_000)
        print("PASS 38,000 files: one known registration delta requires 1 resolver call")
    }

    func testSearchNamesPrefixAndRebuild() async throws {
        let index = FontSearchIndex()
        var a = font("Other")
        a.faces.append(FontFace(postScriptName: "AH-Second", family: "別名", style: "Regular", fullName: "別名"))
        let b = font("ABC-AH"), c = font("AH-First")
        let files = [a,b,c]
        let prefix = try await index.search("^ah", files: files, revision: 1)
        XCTAssertEqual(prefix, [a.id,c.id])
        let contains = try await index.search("AH", files: files, revision: 1)
        XCTAssertEqual(contains, Set(files.map(\.id)))
        let removed = try await index.search("^AH", files: [b], revision: 2)
        XCTAssertTrue(removed.isEmpty)
        let entry = FontSearchIndex.Entry(names: ["Other", "AH-Menu"], metadata: "Maker-XYZ")
        XCTAssertTrue(entry.matches(FontSearchQuery("^AH")))
        XCTAssertFalse(entry.matches(FontSearchQuery("^Maker")))
        XCTAssertTrue(entry.matches(FontSearchQuery("Maker")))
    }

    func testCanceledSearchDoesNotPoisonNextIndex() async throws {
        let index = FontSearchIndex()
        let files = (0..<38_000).map { font("AH-\($0)") }
        let old = Task { try await index.search("^AH", files: files, revision: 1) }
        old.cancel()
        do { _ = try await old.value; XCTFail("Expected cancellation") } catch is CancellationError {} catch { throw error }
        let new = try await index.search("^No", files: files, revision: 1)
        XCTAssertTrue(new.isEmpty)
        let again = try await index.search("^AH", files: files, revision: 1)
        XCTAssertEqual(again.count, files.count)
    }

    func testEncodingMatchesExistingFormatAcrossEdits() throws {
        var cache = LibraryEncodingCache()
        var data = LibraryData()
        data.files = [font("Quote\"日本語\\newline\n", path: NSHomeDirectory()+"/Library/Fonts/日本語.otf")]
        data.sets = [FontSet(name: "Set", files: data.files.map(\.id))]
        data.projects = [FontProject(name: "Project")]
        data.folderRules = [FolderRule(preferred: NSHomeDirectory()+"/Library/Fonts", other: "/Library/Fonts")]
        data.active = Set(data.files.map(\.id))
        for pass in 0..<5 {
            if pass == 1 { data.favorites.insert("Favorite"); data.sets[0].name = "Edited" }
            if pass == 2 { data.files[0].faces[0].family = "Changed"; data.files[0].deactivatedAt = Date() }
            if pass == 3 { data.files.removeAll() }
            if pass == 4 { data.files = [font("Restored")] }
            let old = try JSONEncoder().encode(data.mapPaths { PortablePath.encode($0) })
            let new = try cache.encode(data)
            XCTAssertEqual(try JSONSerialization.jsonObject(with: old) as? NSDictionary,
                           try JSONSerialization.jsonObject(with: new) as? NSDictionary)
            let decoded = try JSONDecoder().decode(LibraryData.self, from: new)
            XCTAssertEqual(decoded.files.count, data.files.count)
            XCTAssertEqual(decoded.sets, data.sets)
        }
    }

    func testWarmEncodingBenchmarkAndRoundTrip() throws {
        var data = LibraryData()
        data.files = (0..<10_000).map { font("Font\($0)") }
        var cache = LibraryEncodingCache()
        _ = try cache.encode(data)
        data.sets = [FontSet(name: "New set", files: [data.files[0].id])]
        let start = Date()
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let baseline = try encoder.encode(data.mapPaths { PortablePath.encode($0) })
        let oldTime = Date().timeIntervalSince(start)
        let warmStart = Date()
        let encoded = try cache.encode(data)
        let newTime = Date().timeIntervalSince(warmStart)
        XCTAssertEqual(try JSONSerialization.jsonObject(with: baseline) as? NSDictionary,
                       try JSONSerialization.jsonObject(with: encoded) as? NSDictionary)
        print("10,000 files encoding only: previous=\(oldTime)s cached=\(newTime)s bytes=\(baseline.count)/\(encoded.count)")
    }
}
