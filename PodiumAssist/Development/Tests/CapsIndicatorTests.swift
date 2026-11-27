import Foundation
@main struct Tests {
    static func main() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = CapsIndicatorStore(target: dir.appendingPathComponent("target.plist"), backup: dir.appendingPathComponent("backup.plist"))
        for original: [String: Any] in [[:], ["other": ["Enabled": true]], ["redesigned_text_cursor": ["Enabled": true, "other": 7]], ["redesigned_text_cursor": ["Enabled": false]], ["redesigned_text_cursor": [:]]] {
            try store.write(original, to: store.target, mode: 0o600)
            try store.change(hide: true)
            try store.change(hide: true)
            let hidden = try store.read(store.target)
            assert((hidden["redesigned_text_cursor"] as? [String: Any])?["Enabled"] as? Bool == false)
            try store.change(hide: false)
            let restored = try store.read(store.target)
            assert(NSDictionary(dictionary: restored).isEqual(to: original))
        }
        try Data("invalid".utf8).write(to: store.target)
        do { try store.change(hide: true); fatalError("Invalid plist accepted") } catch {}
        let untouched = try Data(contentsOf: store.target)
        assert(untouched == Data("invalid".utf8))
        print("PASS: hide, repeated hide, restore absent/true/false, preserve unrelated values, reject malformed plist")
    }
}
