import AppKit

enum CapsLockIndicator {
    static let path = "/Library/Preferences/FeatureFlags/Domain/UIKit.plist"
    static let backup = "/Library/Application Support/PodiumAssist/CapsIndicatorBackup.plist"
    static var hidden: Bool {
        guard let data = FileManager.default.contents(atPath: path),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let entry = plist["redesigned_text_cursor"] as? [String: Any],
              let enabled = entry["Enabled"] as? NSNumber else { return false }
        return !enabled.boolValue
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
        NSAppleScript(source: "do shell script \"\(literal)\" with administrator privileges")?.executeAndReturnError(&error)
        return error == nil && (hide ? hidden : !canRestore)
    }
}
