import Foundation
import CoreText

/// Collect callback errors until CoreText explicitly reports completion.
/// Unknown/unattributed errors fail the whole batch rather than claiming success.
final class FontUnregistrationResult: @unchecked Sendable {
    private let lock = NSLock()
    private var codes: [String: Int] = [:]
    private var unattributed: Int?
    private var finished = false

    func receive(_ errors: [CFError], done: Bool, paths: [String]) -> [String: Int]? {
        lock.lock()
        defer { lock.unlock() }
        guard !finished else { return nil }
        for error in errors {
            let code = CFErrorGetCode(error)
            if code == CTFontManagerError.notRegistered.rawValue { continue }
            let info = CFErrorCopyUserInfo(error) as NSDictionary
            guard let urls = info[kCTFontManagerErrorFontURLsKey] as? [URL], !urls.isEmpty,
                  urls.allSatisfy({ paths.contains($0.standardizedFileURL.path) }) else {
                unattributed = code
                continue
            }
            for url in urls { codes[url.standardizedFileURL.path] = code }
        }
        guard done else { return nil }
        finished = true
        if let unattributed {
            for path in paths where codes[path] == nil { codes[path] = unattributed }
        }
        return codes
    }
}

enum BulkFontUnregistration {
    static let batchSize = 64

    static func unregister(_ urls: [URL], scope: CTFontManagerScope) async -> [String: Int] {
        guard !urls.isEmpty else { return [:] }
        let paths = urls.map { $0.standardizedFileURL.path }
        let result = FontUnregistrationResult()
        return await withCheckedContinuation { continuation in
            CTFontManagerUnregisterFontURLs(urls as CFArray, scope) { errors, done in
                let values = errors as NSArray as! [CFError]
                if let codes = result.receive(values, done: done, paths: paths) {
                    continuation.resume(returning: codes)
                }
                return true
            }
        }
    }
}
