import Foundation
import CoreFoundation

// Fixed-purpose helper: no caller-supplied paths or arbitrary commands.
struct CapsIndicatorStore {
    let target: URL
    let backup: URL
    let flag = "redesigned_text_cursor"

    func read(_ url: URL) throws -> [String: Any] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [:] }
        let data = try Data(contentsOf: url)
        guard let result = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else {
            throw NSError(domain: "CapsIndicator", code: 1)
        }
        return result
    }
    func write(_ value: [String: Any], to url: URL, mode: Int) throws {
        let data = try PropertyListSerialization.data(fromPropertyList: value, format: .xml, options: 0)
        try data.write(to: url, options: .atomic)
        try FileManager.default.setAttributes([.posixPermissions: mode], ofItemAtPath: url.path)
    }
    func change(hide: Bool) throws {
        var document = try read(target)
        if let value = document[flag], !(value is [String: Any]) { throw NSError(domain: "CapsIndicator", code: 2) }
        var entry = document[flag] as? [String: Any] ?? [:]
        if let value = entry["Enabled"], !(value is NSNumber) { throw NSError(domain: "CapsIndicator", code: 3) }
        if hide {
            if !FileManager.default.fileExists(atPath: backup.path) {
                var original: [String: Any] = ["hadFlag": document[flag] != nil, "hadEnabled": entry["Enabled"] != nil]
                if let value = entry["Enabled"] { original["enabled"] = value }
                try write(original, to: backup, mode: 0o600)
            } else {
                _ = try validatedBackup()
            }
            entry["Enabled"] = false
            document[flag] = entry
        } else {
            // Without our backup, never overwrite an existing external override.
            guard FileManager.default.fileExists(atPath: backup.path) else { throw NSError(domain: "CapsIndicator", code: 4) }
            let original = try validatedBackup()
            if original["hadEnabled"] as? Bool == true { entry["Enabled"] = original["enabled"] }
            else { entry.removeValue(forKey: "Enabled") }
            if entry.isEmpty && original["hadFlag"] as? Bool == false { document.removeValue(forKey: flag) }
            else { document[flag] = entry }
        }
        try write(document, to: target, mode: 0o644)
        let saved = try read(target)
        guard NSDictionary(dictionary: saved).isEqual(to: document) else { throw NSError(domain: "CapsIndicator", code: 5) }
        if !hide { try FileManager.default.removeItem(at: backup) }
    }
    func validatedBackup() throws -> [String: Any] {
        let original = try read(backup)
        guard original["hadFlag"] is Bool, let had = original["hadEnabled"] as? Bool,
              !had || original["enabled"] is NSNumber else { throw NSError(domain: "CapsIndicator", code: 6) }
        return original
    }
}

#if !CAPS_TEST
@main struct CapsIndicatorHelper {
    static func main() {
        guard geteuid() == 0, CommandLine.arguments.count == 2,
              ["hide", "restore"].contains(CommandLine.arguments[1]) else { exit(1) }
        do {
            // Every existing component must be root-owned and not a symlink.
            let paths = ["/Library", "/Library/Preferences", "/Library/Preferences/FeatureFlags", "/Library/Preferences/FeatureFlags/Domain", "/Library/Preferences/FeatureFlags/Domain/UIKit.plist", "/Library/Application Support", "/Library/Application Support/PodiumAssist", "/Library/Application Support/PodiumAssist/CapsIndicatorBackup.plist"]
            for path in paths {
                if let attrs = try? FileManager.default.attributesOfItem(atPath: path) {
                    guard attrs[.type] as? FileAttributeType != .typeSymbolicLink,
                          (attrs[.ownerAccountID] as? NSNumber)?.intValue == 0,
                          ((attrs[.posixPermissions] as? NSNumber)?.intValue ?? 0) & 0o022 == 0 else { exit(2) }
                }
            }
            for path in ["/Library/Preferences/FeatureFlags/Domain", "/Library/Application Support/PodiumAssist"] {
                try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o755])
            }
            try CapsIndicatorStore(target: URL(fileURLWithPath: paths[4]), backup: URL(fileURLWithPath: paths[7])).change(hide: CommandLine.arguments[1] == "hide")
            print(CommandLine.arguments[1] == "hide" ? "hidden" : "restored")
        } catch { fputs("Unable to change Caps Lock indicator settings.\n", stderr); exit(3) }
    }
}
#endif
