import Foundation
import XCTest
#if canImport(NotMyType)
@testable import NotMyType
#else
@testable import NotMyTypeLite
#endif

final class SmartDeactivationTests: XCTestCase {
    func testPrefixesAndEmptyRules() {
        let names = ["FOTK-A", "hgB", "SD-C", "セイビ明朝", "セプテンバー", "タカ太", "FOT-A", "AHG"]
        let files = names.enumerated().map { i, name in
            FontFile(path: i == 0 ? "/FOTK-A.otf" : "/test.otf",
                     faces: [FontFace(postScriptName: i == 1 ? name : "Test", family: i == 2 ? name : "Test", style: "Regular", fullName: "Test", localizedFamily: i >= 3 ? name : nil)])
        }
        XCTAssertEqual(SmartDeactivation.matches(files, rules: SmartDeactivation.initial), Array(files.prefix(6)))
        XCTAssertTrue(SmartDeactivation.matches(files, rules: " ^ \n\n ").isEmpty)
        XCTAssertEqual(SmartDeactivation.matches(files, rules: "  HG \n^hg"), [files[1]])
    }

    func testCopyNames() {
        let a = FontFace(postScriptName: "A-Bold", family: "A", style: "Bold", fullName: "A Bold", localizedFamily: "和文", localizedStyle: "太字")
        let b = FontFace(postScriptName: "B-Regular", family: "B", style: "Regular", fullName: "B Regular")
        let files = [FontFile(path: "/a.ttc", faces: [a,b]), FontFile(path: "/b.otf", faces: [b])]
        XCTAssertEqual(FontNameCopy.text(files, postScript: false), "和文 太字\nB Regular")
        XCTAssertEqual(FontNameCopy.text(files, postScript: true), "A-Bold\nB-Regular")
    }
}
