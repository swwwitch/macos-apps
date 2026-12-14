import AppKit
import Darwin
import SwiftUI

@main
enum NotMyTypeLauncher {
    @MainActor static func main() {
        // Check before SwiftUI constructs scenes or touches the font library.
        SingleInstanceLaunch.enforce()
        NotMyTypeApp.main()
    }
}

struct NotMyTypeApp: App {
    init() {
        // 設定やライブラリを読む前に、旧 FontSwitcher の設定とライブラリを写す（初回だけ）
        LegacyMigration.run()
    }
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup(id: MainWindow.sceneID) {
            ContentView()
                .background(StartupWindowGate())
                .background(UtilityWindowChrome(title: "", isMain: true))
                .background(MainWindowOpenerCapture())
                .frame(minWidth: 820, minHeight: 480)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .defaultSize(width: 1040, height: 640)
        .commands {
            CommandGroup(replacing: .help) {
                Button(L("NotMyTypeヘルプ")) { LocalHelp.shared.show() }
                    .keyboardShortcut("?", modifiers: .command)
                Divider()
                Button(HelpLinks.noteTitle) { HelpLinks.openNote() }
            }
            CommandGroup(replacing: .appSettings) {
                Button(L("設定…")) { SettingsWindow.shared.show() }
                    .keyboardShortcut(",", modifiers: .command)
                #if DIRECT_UPDATES && !APP_STORE
                Divider()
                UpdateMenuItems()
                #endif
            }
            // Keep the All Fonts command in the View menu.
            CommandGroup(replacing: .toolbar) {
                AllFontsCommand()
            }
            // Replaces SwiftUI's "New Window" ⌘N so only one main window can exist.
            CommandGroup(replacing: .newItem) {
                Button(L("メインウインドウを開く")) { appDelegate.showWindow() }
                    .keyboardShortcut("0", modifiers: .command)
                Divider()
                LibraryMenuItems()
            }
            // SwiftUI's "Close" lives in the save group; the shared menu names it "Close Window".
            CommandGroup(replacing: .saveItem) {
                Divider()
                Button(L("ウインドウを閉じる")) { NSApp.keyWindow?.performClose(nil) }
                    .keyboardShortcut("w", modifiers: .command)
            }
            // ツール：Adobe アプリのドキュメントのフォントを書き換える（InDesign は今後）
            // ツール：ライブラリの手入れ → 重複フォント（サブメニュー）・衝突 → フォントキャッシュ（サブメニュー）→ フォントを統一（サブメニュー）→ 読み込み（ユーザー指定の並び）
            CommandMenu(L("ツール")) {
                Button(L("ライブラリを再構築…")) { LibraryStore.shared.rebuildLibrary() }
                Button(L("フォントを点検…")) { FontCheckWindow.shared.show() }
                Divider()
                // 重複まわりはサブメニューにまとめる（ユーザー指定）。衝突は重複とは別なので外に置く
                Menu(L("重複フォント")) {
                    Button(L("重複フォントを解決…")) { DuplicateResolverWindow.shared.show() }
                    Button(L("選んだフォントを優先にする")) { LibraryStore.shared.preferSelected(LibraryStore.shared.selectedFiles) }
                    Divider()
                    Button(L("優先外を解除")) { LibraryStore.shared.deactivateNonPreferredDuplicates() }
                    Button(L("優先外をライブラリから取り除く…")) { LibraryStore.shared.removeNonPreferredDuplicates() }
                }
                Button(L("衝突しているフォントの登録を外す")) { LibraryStore.shared.releaseConflicts(LibraryStore.shared.selectedFiles) }
                Divider()
                Menu(L("フォントキャッシュを消去")) {
                    Button(L("システム…")) { FontCacheCleaner.cleanSystemCaches() }
                    Button(L("アプリ…")) { FontCacheCleaner.cleanApplicationCaches() }
                }
                Divider()
                Menu(L("フォントを統一")) {
                    Button(L("Illustrator…")) { FontConverterWindow.illustrator.show() }
                    Button(L("InDesign…")) { FontConverterWindow.indesign.show() }
                }
                Divider()
                Button(L("FontExplorer X Proのセットを読み込む…")) { FontExplorerImportWindow.shared.show() }
                Divider()
                // フォントの契約・管理のページ（単純なリンク。設定で足せる、ユーザー指定）
                Menu(L("リンク集")) { FontServicesMenu() }
            }
            // SwiftUI's standard Minimize carries ⌘M; the shared menu gives しまう no key equivalent.
            CommandGroup(replacing: .windowSize) {
                Button(L("しまう")) { NSApp.keyWindow?.performMiniaturize(nil) }
                Button(L("拡大／縮小")) { NSApp.keyWindow?.performZoom(nil) }
            }
        }

        // The settings window is SettingsWindow (AppKit), so 設定… and the update items share one group.
    }
}

/// ファイルメニューの追加・アクティブ・セット。選択の有無で有効・無効を切り替える
private struct LibraryMenuItems: View {
    @ObservedObject private var store = LibraryStore.shared
    @ObservedObject private var shortcuts = MenuShortcuts.shared
    var body: some View {
        Button(L("フォントを追加…")) { store.showAddPanel() }
            .keyboardShortcut(shortcuts.shortcut(.addFonts))
            .disabled(store.isBusy)
        Button(L("新規セット…")) { store.newSet(with: store.selectedFiles) }
            .keyboardShortcut(shortcuts.shortcut(.newSet))
        Button(L("新規プロジェクト…")) { store.newProject() }
            .keyboardShortcut(shortcuts.shortcut(.newProject))
        Button(L("新規スマートセット…")) { store.newSmartSet() }
        Divider()
        Button(L("アクティブにする")) { store.setActive(store.selectedFiles, true) }
            .keyboardShortcut(shortcuts.shortcut(.activate))
            .disabled(store.selection.isEmpty)
        Button(L("非アクティブにする")) { store.setActive(store.selectedFiles, false) }
            .keyboardShortcut(shortcuts.shortcut(.deactivate))
            .disabled(store.selection.isEmpty)
        Divider()
        Button(L("Finderで表示")) { store.revealInFinder(store.selectedFiles) }
            .keyboardShortcut(shortcuts.shortcut(.reveal))
            .disabled(store.selection.isEmpty)
        Button(L("ライブラリから取り除く…")) { store.remove(store.selectedFiles) }
            .keyboardShortcut(shortcuts.shortcut(.remove))
            .disabled(store.selection.isEmpty)
    }
}

#if DIRECT_UPDATES && !APP_STORE
/// アップデートを確認… / アップデートを自動確認 (same items as the shared UpdateCommands).
private struct UpdateMenuItems: View {
    @ObservedObject private var updates = AppUpdates.shared
    var body: some View {
        Button(updates.text("アップデートを確認…", "Check for Updates…", "检查更新…", "업데이트 확인…")) { updates.checkForUpdates() }
            .disabled(!updates.canCheck)
        Toggle(updates.text("アップデートを自動確認", "Automatically Check for Updates", "自动检查更新", "자동으로 업데이트 확인"), isOn: Binding(
            get: { updates.automaticChecks }, set: { _ in updates.toggleAutomaticChecks() }))
            .disabled(!updates.isConfigured)
    }
}
#endif

/// The settings window. Reused while the app runs; ⌘W closes it (File > ウインドウを閉じる).
@MainActor
final class SettingsWindow {
    static let shared = SettingsWindow()
    private var window: NSWindow?
    func show() {
        if window == nil {
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 420),
                                  styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
            window.title = L("設定")
            window.isReleasedWhenClosed = false
            // Resizable from the designed size upward; the hosting view reports only its minimum.
            let hosting = NSHostingView(rootView: SettingsView().frame(minWidth: 480, maxWidth: .infinity, minHeight: 360, maxHeight: .infinity))
            hosting.sizingOptions = [.minSize]
            window.contentView = hosting
            window.contentMinSize = NSSize(width: 480, height: 420)
            window.center()
            self.window = window
        }
        NSApp.activate(ignoringOtherApps: true)
        if window?.isMiniaturized == true { window?.deminiaturize(nil) }
        window?.level = MainWindow.current?.level ?? .normal
        window?.makeKeyAndOrderFront(nil)
    }
}

/// Tracks the main window so "Show Window" never picks Settings, Help or other utility windows.
@MainActor
enum MainWindow {
    static let sceneID = "main"
    static weak var current: NSWindow?
    /// Captured SwiftUI openWindow action, used when the main window was closed.
    static var open: (() -> Void)?
    /// Re-centers the window when its restored frame lies on no current screen (e.g. a display was disconnected).
    static func keepOnScreen(_ window: NSWindow) {
        guard !NSScreen.screens.contains(where: { $0.visibleFrame.intersects(window.frame) }) else { return }
        window.center()
    }
}

private struct MainWindowOpenerCapture: View {
    @Environment(\.openWindow) private var openWindow
    var body: some View {
        Color.clear.frame(width: 0, height: 0)
            .onAppear { MainWindow.open = { openWindow(id: MainWindow.sceneID) } }
    }
}

// Configure the actual SwiftUI window once it joins the view hierarchy.
private struct UtilityWindowChrome: NSViewRepresentable {
    let title: String
    var isMain = false
    func makeNSView(context: Context) -> ChromeView { ChromeView(title: title, isMain: isMain) }
    func updateNSView(_ view: ChromeView, context: Context) { view.windowTitle = title; view.apply() }
    final class ChromeView: NSView {
        var windowTitle: String
        let isMain: Bool
        init(title: String, isMain: Bool) { windowTitle = title; self.isMain = isMain; super.init(frame: .zero) }
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            apply()
            // After SwiftUI restores the saved frame.
            if isMain, let window { DispatchQueue.main.async { MainWindow.keepOnScreen(window) } }
        }
        func apply() {
            guard let window else { return }
            if isMain { MainWindow.current = window }
            window.title = windowTitle
            if isMain {
                // The main window can be minimized (yellow button, Window > しまう, no key equivalent).
                window.styleMask.insert(.miniaturizable)
                window.standardWindowButton(.miniaturizeButton)?.isHidden = false
            } else {
                window.styleMask.remove(.miniaturizable)
                window.standardWindowButton(.miniaturizeButton)?.isHidden = true
            }
            window.standardWindowButton(.zoomButton)?.isHidden = true
            window.collectionBehavior.insert(.fullScreenNone)
        }
    }
}

// Bundle identity, rather than the bundle path or build number, defines one app.
@MainActor
private enum SingleInstanceLaunch {
    // Keep the descriptor open for the process lifetime. Never unlink a live lock file.
    private static var lockDescriptor: Int32 = -1

    static func enforce() {
        let current = NSRunningApplication.current
        guard let identifier = Bundle.main.bundleIdentifier else { return }
        let directory = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support", isDirectory: true)
            .appendingPathComponent(identifier, isDirectory: true)
        do { try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true) }
        catch { NSLog("Single-instance lock directory unavailable: %@", error.localizedDescription); exit(1) }
        lockDescriptor = open(directory.appendingPathComponent("instance.lock").path, O_CREAT | O_RDWR | O_CLOEXEC, S_IRUSR | S_IWUSR)
        guard lockDescriptor >= 0 else { NSLog("Single-instance lock could not be opened"); exit(1) }
        let ownsLock = flock(lockDescriptor, LOCK_EX | LOCK_NB) == 0
        if !ownsLock {
            guard errno == EWOULDBLOCK else { NSLog("Single-instance lock failed"); exit(1) }
            // Wait for the lock owner to finish launching before requesting its window.
            for _ in 0..<40 {
                if NSRunningApplication.runningApplications(withBundleIdentifier: identifier).contains(where: {
                    !$0.isTerminated && $0.isFinishedLaunching && $0.processIdentifier != current.processIdentifier
                }) { break }
                usleep(50_000)
            }
        }
        // A contender still inside App.init must never displace the lock owner.
        // Finished legacy instances (without a lock) still receive reopen requests.
        var candidates = NSRunningApplication.runningApplications(withBundleIdentifier: identifier)
            .filter { !$0.isTerminated && $0.isFinishedLaunching && $0.processIdentifier != current.processIdentifier }
        candidates.sort {
            let left = $0.launchDate ?? .distantPast
            let right = $1.launchDate ?? .distantPast
            return left == right ? $0.processIdentifier < $1.processIdentifier : left < right
        }
        guard let existing = candidates.first else {
            if !ownsLock { exit(0) }
            return
        }
        existing.activate(options: [.activateAllWindows, .activateIgnoringOtherApps])
        if let url = existing.bundleURL {
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true
            configuration.createsNewApplicationInstance = false
            NSWorkspace.shared.openApplication(at: url, configuration: configuration) { _, _ in
                exit(0)
            }
            // Allow the reopen Apple event to reach hidden/menu-bar applications.
            RunLoop.main.run(until: Date().addingTimeInterval(2))
        }
        exit(0)
    }
}

private struct AllFontsCommand: View {
    @ObservedObject private var shortcuts = MenuShortcuts.shared
    var body: some View {
        Button(L("すべてのフォント")) {
            let store = LibraryStore.shared
            FontCardPresentation.shared.card = nil
            store.showingComparison = false
            store.selectSidebar(.all, keepingSearch: false)
        }
        .keyboardShortcut(shortcuts.shortcut(.allFonts))
    }
}
