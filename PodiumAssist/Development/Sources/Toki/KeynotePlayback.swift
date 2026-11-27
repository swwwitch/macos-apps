import SwiftUI
import AppKit
import ApplicationServices

@MainActor final class KeynotePlayback: ObservableObject {
    enum Mode: Int { case fullscreen, window }
    @Published var mode: Mode?
    @Published var available = false
    @Published var busy = false
    @Published var message = ""
    static let bundleIDs = ["com.apple.Keynote", "com.apple.iWork.Keynote"]
    private var app: NSRunningApplication? {
        let apps = Self.bundleIDs.flatMap { NSRunningApplication.runningApplications(withBundleIdentifier: $0) }
        return apps.first(where: { $0.isActive }) ?? apps.first
    }
    private func attribute(_ name: String, _ element: AXUIElement) -> CFTypeRef? {
        SystemSettingsSwitch.attribute(name, of: element)
    }
    private func children(_ element: AXUIElement) -> [AXUIElement] {
        attribute(kAXChildrenAttribute, element) as? [AXUIElement] ?? []
    }
    private func playMenu() -> AXUIElement? {
        guard let app else { return nil }
        let root = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(root, 1)
        guard let bar = attribute(kAXMenuBarAttribute, root) else { return nil }
        let menuBar = unsafeBitCast(bar, to: AXUIElement.self)
        guard let play = children(menuBar).first(where: { ["再生", "Play", "재생", "播放"].contains(attribute(kAXTitleAttribute, $0) as? String ?? "") }) else { return nil }
        return play
    }
    private func items() -> (AXUIElement, AXUIElement)? {
        guard let play = playMenu() else { return nil }
        let entries = children(play).flatMap(children)
        let fullTitles = ["フルスクリーン表示", "In Fullscreen", "In Full Screen", "전체 화면에서", "在全屏幕中"]
        let windowTitles = ["ウインドウ表示", "In Window", "윈도우에서", "在窗口中"]
        guard let full = entries.first(where: { fullTitles.contains(attribute(kAXTitleAttribute, $0) as? String ?? "") }),
              let window = entries.first(where: { windowTitles.contains(attribute(kAXTitleAttribute, $0) as? String ?? "") }) else { return nil }
        return (full, window)
    }
    private func marked(_ element: AXUIElement) -> Bool {
        !(attribute(kAXMenuItemMarkCharAttribute, element) as? String ?? "").isEmpty
    }
    private var ignoreActivationUntil = Date.distantPast
    private func closeMenu() {
        guard let play = playMenu() else { return }
        for menu in children(play) { AXUIElementPerformAction(menu, kAXCancelAction as CFString) }
    }
    private func openValidatedMenu(_ keynote: NSRunningApplication) async -> Bool {
        keynote.activate(options: [])
        for _ in 0..<15 {
            if keynote.isActive { break }
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
        guard keynote.isActive, let play = playMenu(),
              AXUIElementPerformAction(play, kAXPressAction as CFString) == .success else { return false }
        try? await Task.sleep(nanoseconds: 200_000_000)
        return keynote.isActive
    }
    private func readState() {
        available = false
        mode = nil
        guard let (full, window) = items() else { message = L("Keynoteの再生メニューを確認できませんでした。"); return }
        available = (attribute(kAXEnabledAttribute, full) as? NSNumber)?.boolValue == true
            && (attribute(kAXEnabledAttribute, window) as? NSNumber)?.boolValue == true
        if marked(full) != marked(window) { mode = marked(full) ? .fullscreen : .window }
        message = available ? "" : L("Keynoteでプレゼンテーションを開き、再生を停止してください。")
    }
    func refreshOnActivation() {
        guard Date() >= ignoreActivationUntil else { return }
        refresh()
    }
    func refresh() { update(nil) }
    func select(_ value: Mode) { update(value) }
    private func update(_ requested: Mode?) {
        guard !busy else { return }
        available = false
        guard AccessibilitySection.isTrusted else { mode = nil; message = AccessibilityText.text("blocked"); return }
        guard let keynote = app else { mode = nil; message = L("Keynoteでプレゼンテーションを開いてください。"); return }
        let returnToApp = NSApp.isActive
        busy = true
        Task { @MainActor in
            defer {
                // Do not steal focus if the user moved to a different app.
                if keynote.isActive {
                    closeMenu()
                    if returnToApp {
                        ignoreActivationUntil = Date().addingTimeInterval(1)
                        NSApp.activate(ignoringOtherApps: true)
                    }
                }
                busy = false
            }
            guard await openValidatedMenu(keynote) else {
                mode = nil
                message = L("Keynoteの再生メニューを確認できませんでした。")
                return
            }
            readState()
            guard let requested else { return }
            guard available, let (full, window) = items(), keynote.isActive else { return }
            let target = requested == .fullscreen ? full : window
            guard AXUIElementPerformAction(target, kAXPressAction as CFString) == .success else {
                message = L("Keynoteの再生方式の変更を確認できませんでした。")
                return
            }
            try? await Task.sleep(nanoseconds: 200_000_000)
            guard keynote.isActive, await openValidatedMenu(keynote) else {
                available = false
                mode = nil
                message = L("Keynoteの再生方式の変更を確認できませんでした。")
                return
            }
            readState()
            message = mode == requested ? L("Keynoteの再生方式を変更しました。") : L("Keynoteの再生方式の変更を確認できませんでした。")
        }
    }

}

struct KeynotePlaybackView: View {
    @StateObject private var playback = KeynotePlayback()
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(L("再生")).font(.system(size: 12, weight: .semibold)).foregroundColor(.secondary)
            Picker(L("再生"), selection: Binding<KeynotePlayback.Mode?>(get: { playback.mode }, set: { if let value = $0 { playback.select(value) } })) {
                Text(L("フルスクリーン表示")).tag(Optional(KeynotePlayback.Mode.fullscreen))
                Text(L("ウインドウ表示")).tag(Optional(KeynotePlayback.Mode.window))
            }.pickerStyle(.radioGroup).labelsHidden().disabled(!playback.available || playback.busy)
            Text(L("Keynoteの再生方式を切り替えます。スライドショーは開始しません。"))
                .font(.system(size: 11)).foregroundColor(.secondary)
            if !playback.message.isEmpty { Text(playback.message).font(.system(size: 11)).fixedSize(horizontal: false, vertical: true) }
            Button(L("状態を更新")) { playback.refresh() }.disabled(playback.busy)
            Spacer()
        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .onAppear { playback.refresh() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in playback.refreshOnActivation() }
    }
}
