import AppKit

enum CapsLockIndicator {
    static let path = "/Library/Preferences/FeatureFlags/Domain/UIKit.plist"
    static let backup = "/Library/Application Support/PodiumAssist/CapsIndicatorBackup.plist"
    private static let confirmedStateKey = "capsIndicatorLastConfirmedHidden"
    static func systemState(_ data: Data?) -> Bool? {
        guard let data,
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else { return nil }
        guard let entry = plist["redesigned_text_cursor"] as? [String: Any],
              let enabled = entry["Enabled"] as? NSNumber else { return false }
        return !enabled.boolValue
    }
    static func displayedHidden(system: Bool?, canRestore: Bool, confirmed: Bool) -> Bool {
        system ?? (canRestore && confirmed)
    }
    static var canReadSystemState: Bool { systemState(FileManager.default.contents(atPath: path)) != nil }
    static var hidden: Bool {
        displayedHidden(system: systemState(FileManager.default.contents(atPath: path)),
                        canRestore: canRestore, confirmed: UserDefaults.standard.bool(forKey: confirmedStateKey))
    }
    static func confirmedOutput(_ output: String?, hide: Bool) -> Bool {
        output?.trimmingCharacters(in: .whitespacesAndNewlines) == (hide ? "hidden" : "restored")
    }
    static var canRestore: Bool { FileManager.default.fileExists(atPath: backup) }

    @MainActor static func setHidden(_ hide: Bool) -> Bool {
        let alert = NSAlert()
        alert.messageText = L("キャップスロックインジケータを非表示にする")
        alert.informativeText = L("管理者認証とMacの再起動が必要です。入力ソースなど、ほかのテキストカーソル表示にも影響します。OFFにすると変更前の設定に戻します。この設定はプリセットに保存されません。")
        alert.addButton(withTitle: L("続ける"))
        alert.addButton(withTitle: L("キャンセル"))
        guard alert.runModal() == .alertFirstButtonReturn,
              let helper = Bundle.main.url(forAuxiliaryExecutable: "CapsIndicatorHelper") else { return false }
        func quote(_ s: String) -> String { "'" + s.replacingOccurrences(of: "'", with: "'\\''") + "'" }
        let command = quote(helper.path) + (hide ? " hide" : " restore")
        let literal = command.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
        var error: NSDictionary?
        let result = NSAppleScript(source: "do shell script \"\(literal)\" with administrator privileges")?.executeAndReturnError(&error)
        // FeatureFlags can be root-only (0700). The privileged helper already
        // read back the protected file; do not reclassify that success using an
        // unprivileged read that cannot traverse its parent directory.
        guard error == nil, confirmedOutput(result?.stringValue, hide: hide) else { return false }
        UserDefaults.standard.set(hide, forKey: confirmedStateKey)
        return true
    }
}
