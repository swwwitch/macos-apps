import Foundation
import CoreText

@main struct BulkFontUnregistrationTests {
    static func main() async throws {
        let urls = (0..<2436).map { URL(fileURLWithPath: CommandLine.arguments[1]).appendingPathComponent("\($0).ttf") }
        let paths = Array(urls.prefix(3)).map { $0.standardizedFileURL.path }
        func error(_ code: CTFontManagerError, _ urls: [URL]?) -> CFError {
            CFErrorCreate(nil, kCTFontManagerErrorDomain, code.rawValue,
                urls.map { [kCTFontManagerErrorFontURLsKey: $0] as CFDictionary })!
        }
        let collector = FontUnregistrationResult()
        precondition(collector.receive([error(.inUse, [urls[1]])], done: false, paths: paths) == nil)
        let partial = collector.receive([error(.notRegistered, [urls[2]])], done: true, paths: paths)!
        precondition(partial == [paths[1]: CTFontManagerError.inUse.rawValue])
        precondition(collector.receive([], done: true, paths: paths) == nil)
        let unknown = FontUnregistrationResult().receive([error(.inUse, nil)], done: true, paths: paths)!
        precondition(unknown.count == 3)
        let empty = await BulkFontUnregistration.unregister([], scope: .process)
        precondition(empty.isEmpty)
        // Registration is process-local: this test cannot change another app's fonts.
        func register() {
            for url in urls {
                var error: Unmanaged<CFError>?
                precondition(CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error), "register \(url): \(String(describing:error))")
            }
        }
        func verifyRemoved() {
            for i in 0..<urls.count {
                let name = String(format:"NMTProbe9%07d",i)
                let font = CTFontCreateWithName(name as CFString,12,nil)
                precondition(CTFontCopyPostScriptName(font) as String != name, "still registered \(name)")
            }
        }
        register()
        let singleStart = Date()
        for url in urls {
            var error: Unmanaged<CFError>?
            precondition(CTFontManagerUnregisterFontsForURL(url as CFURL,.process,&error))
        }
        let singleTime = Date().timeIntervalSince(singleStart)
        verifyRemoved()
        register()
        let bulkStart = Date()
        for start in stride(from:0,to:urls.count,by:BulkFontUnregistration.batchSize) {
            let chunk = Array(urls[start..<min(start+BulkFontUnregistration.batchSize,urls.count)])
            let failures = await BulkFontUnregistration.unregister(chunk,scope:.process)
            precondition(failures.isEmpty, "\(failures)")
        }
        let bulkTime = Date().timeIntervalSince(bulkStart)
        verifyRemoved()
        let again = await BulkFontUnregistration.unregister(Array(urls.prefix(3)),scope:.process)
        precondition(again.isEmpty)
        print("PASS actual CoreText: 2436 generated process-only fonts removed; individually \(singleTime)s, batches \(bulkTime)s. Not a session/persistent benchmark.")
        print("PASS multiple callbacks, partial errors, unknown errors, already absent, empty, exactly-once completion")
    }
}
