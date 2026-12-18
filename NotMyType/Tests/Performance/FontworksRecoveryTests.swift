import Foundation
import XCTest
#if canImport(NotMyType)
@testable import NotMyType
#else
@testable import NotMyTypeLite
#endif

final class FontworksRecoveryTests: XCTestCase {
    private func font(_ path: String, on: Double? = nil, off: Double? = nil) -> FontFile {
        var f = FontFile(path: path, faces: [FontFace(postScriptName: "HummingPro-D", family: "Humming", style: "D", fullName: "Humming D")])
        f.activatedAt = on.map { Date(timeIntervalSince1970: $0) }
        f.deactivatedAt = off.map { Date(timeIntervalSince1970: $0) }
        return f
    }

    func testNewerActionWinsRegardlessOfSyncOrder() {
        let path = "/sample/FOT-HummingPro-D.otf"
        var a = LibraryData(), b = LibraryData()
        a.files = [font(path, on: 1)]
        a.active = [a.files[0].id]
        b.files = [font(path, off: 2)]
        for (left, right) in [(a,b), (b,a)] {
            var merged = left
            _ = merged.merge(right)
            XCTAssertTrue(merged.active.isEmpty)
            XCTAssertEqual(merged.files.first?.deactivatedAt, b.files.first?.deactivatedAt)
            XCTAssertEqual(merged.files.first?.activatedAt, a.files.first?.activatedAt)
        }
        a.files[0].activatedAt = Date(timeIntervalSince1970: 3)
        for (left, right) in [(a,b), (b,a)] {
            var merged = left
            _ = merged.merge(right)
            XCTAssertEqual(merged.active, [merged.files[0].id])
        }
    }

    func testReplacementAndReactivation() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let old = font("/sample/FOT-HummingPro-D.otf", off: 2)
        var data = LibraryData()
        data.files = [old]
        XCTAssertEqual(FontworksRecovery.disabled(in: data, saved: [:]), ["HummingPro-D"])
        FontworksRecovery.remember([old], defaults: defaults)
        data.files = [font(SystemFolder.user.path + "/FOT-HummingPro-D.otf")]
        let saved = FontworksRecovery.saved(defaults)
        XCTAssertEqual(FontworksRecovery.disabled(in: data, saved: saved), ["HummingPro-D"])
        data.active = [data.files[0].id]
        XCTAssertTrue(FontworksRecovery.disabled(in: data, saved: saved).isEmpty)
        data.active = []
        data.files[0].activatedAt = Date(timeIntervalSince1970: 3)
        FontworksRecovery.remember(data.files, defaults: defaults)
        data.files = [old]
        XCTAssertTrue(FontworksRecovery.disabled(in: data, saved: FontworksRecovery.saved(defaults)).isEmpty)
    }

    func testOnlyDirectFontworksFilesWithExactNames() {
        let root = SystemFolder.user.path
        let name = "HummingPro-D"
        func match(_ path: String, _ names: Set<String>) -> Bool {
            FontworksRecovery.matches(URL(fileURLWithPath: path), names: names, disabled: [name])
        }
        let target = root + "/FOT-HummingPro-D.otf"
        XCTAssertTrue(match(target, [name]))
        XCTAssertFalse(match(target, ["HummingPro-M"]))
        XCTAssertFalse(match(target, [name, "Other"]))
        XCTAssertFalse(match(target, []))
        XCTAssertFalse(match(root + "/Other.otf", [name]))
        XCTAssertFalse(match(root + "/sub/FOT-A.otf", [name]))
        XCTAssertFalse(match("/Library/Fonts/FOT-A.otf", [name]))
        var data = LibraryData()
        data.files = [font("/sample/Other.otf", off: 3)]
        XCTAssertTrue(FontworksRecovery.disabled(in: data, saved: [:]).isEmpty)
    }
}
