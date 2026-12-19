import AppKit
import SwiftUI

/// Mustard accent. Dark Mode uses a lighter mustard so tinted controls keep contrast on the dark surface.
let appTint = Color(nsColor: NSColor(name: nil) { appearance in
    appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        ? NSColor(srgbRed: 0.78, green: 0.56, blue: 0.14, alpha: 1)
        : NSColor(srgbRed: 0.55, green: 0.38, blue: 0.04, alpha: 1)
})

struct Explanation: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View { Text(text).font(.caption).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true) }
}

private struct WhiteBox: ViewModifier {
    func body(content: Content) -> some View {
        content.background(Color(nsColor: .textBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(nsColor: .separatorColor)))
    }
}

// MARK: - 主画面

struct MainView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            SearchBar(model: model)
            HStack(alignment: .top, spacing: 16) {
                DriveColumn(model: model).frame(width: 250)
                ResultColumn(model: model)
            }
        }
        .padding(24)
        .frame(minWidth: 900, maxWidth: .infinity, minHeight: 580, maxHeight: .infinity)
        .background(Color(nsColor: AppSurface.color))
        .tint(appTint)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(spacing: 4) {
                Image(nsImage: currentAppIcon()).resizable().frame(width: 44, height: 44).accessibilityHidden(true)
                AppVersionLabel()
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(L("heading")).font(.system(size: 20, weight: .semibold))
                Text(L("subtitle")).font(.system(size: 12)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct SearchBar: View {
    @ObservedObject var model: AppModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary).accessibilityHidden(true)
                TextField(placeholder, text: $model.query).textFieldStyle(.plain).font(.system(size: 15)).focused($focused)
                    .onExitCommand { model.query = "" }
                    .accessibilityLabel(placeholder)
                if !model.query.isEmpty {
                    Button { model.query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }
                        .buttonStyle(.plain).help(L("search.clear")).accessibilityLabel(L("search.clear"))
                }
            }
            .padding(.horizontal, 10).padding(.vertical, 8)
            .modifier(WhiteBox())
            HStack(spacing: 6) {
                ForEach(KindFilter.allCases, id: \.self) { kind in KindTag(kind: kind, isOn: model.kind == kind) { model.kind = kind } }
            }
            .disabled(model.catalogedCount == 0)
        }
        .onAppear { focused = true }
        .onChange(of: model.focusRequests) { _ in focused = true }
    }

    private var placeholder: String {
        model.selectedDrive.map { LF("search.drive", $0.name) } ?? L("search.all")
    }
}

/// 種類の絞り込みのタグ
struct KindTag: View {
    let kind: KindFilter
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(L("kind." + kind.rawValue)).font(.system(size: 12, weight: isOn ? .semibold : .regular)).fixedSize()
                .padding(.horizontal, 11).padding(.vertical, 4)
                .foregroundStyle(isOn ? Color.white : Color.primary)
                .background(Capsule().fill(isOn ? Color(nsColor: NSColor(srgbRed: 0.55, green: 0.38, blue: 0.04, alpha: 1)) : Color(nsColor: .controlBackgroundColor)))
                .overlay(Capsule().stroke(Color(nsColor: .separatorColor)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

// MARK: - 左：ドライブ

struct DriveColumn: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L("drives.title")).font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary)
            List(selection: Binding(get: { model.selection }, set: { if let id = $0 { model.selection = id } })) {
                HStack(spacing: 8) {
                    Image(systemName: "square.stack.3d.up").font(.system(size: 15)).frame(width: 22).foregroundStyle(.secondary).accessibilityHidden(true)
                    Text(LF("drives.all", model.catalogedCount)).font(.system(size: 13))
                }
                .padding(.vertical, 5).tag(AppModel.allDrives)
                ForEach(model.drives) { drive in
                    DriveRow(model: model, drive: drive).tag(drive.id)
                        .contextMenu {
                            Button(L(drive.catalog == nil ? "button.create" : "button.update")) { model.build(drive.id) }.disabled(!drive.isConnected || model.scans[drive.id] != nil)
                            Button(L("button.eject")) { model.eject(drive.id) }.disabled(!model.canEject(drive.id))
                            Divider()
                            Button(L("button.deleteCatalog")) { model.deleteCatalog(drive.id) }.disabled(drive.catalog == nil || model.scans[drive.id] != nil)
                        }
                }
            }
            .listStyle(.inset).scrollContentBackground(.hidden)
            .modifier(WhiteBox())
            if let drive = model.selectedDrive { DriveDetail(model: model, drive: drive) }
        }
    }
}

struct DriveRow: View {
    @ObservedObject var model: AppModel
    let drive: Drive
    private var scan: AppModel.Scan? { model.scans[drive.id] }

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: drive.isConnected ? "externaldrive.fill" : "externaldrive").font(.system(size: 16)).frame(width: 22)
                .foregroundStyle(drive.isConnected ? .primary : .secondary).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(drive.name).font(.system(size: 13)).lineLimit(1).truncationMode(.middle)
                Text(detail).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1)
                if !note.isEmpty { Text(note).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(2) }
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
            if scan != nil || model.ejecting.contains(drive.id) {
                ProgressView().controlSize(.small)
            } else if drive.isConnected {
                Button { model.eject(drive.id) } label: { Image(systemName: "eject.fill").font(.system(size: 11)).frame(width: 22, height: 22).contentShape(Rectangle()) }
                    .buttonStyle(.borderless).foregroundStyle(.secondary).help(LF("tip.eject", drive.name)).accessibilityLabel(LF("tip.eject", drive.name))
            }
        }
        .padding(.vertical, 3)
        .help(drive.memo)
    }

    private var detail: String {
        if let scan { return LF("drive.scanning", number(scan.count)) }
        if model.ejecting.contains(drive.id) { return L("drive.ejecting") }
        let state = L(drive.isConnected ? "drive.connected" : "drive.disconnected")
        return drive.capacity > 0 ? state + L("drive.separator") + byteText(drive.capacity) : state
    }

    /// 同じ名前のドライブを見分けられるよう、メモを常に出す（カタログがなければそのこと）
    private var note: String { drive.catalog == nil ? L("drive.noCatalog") : drive.memo }
}

/// 選んだドライブの概要・メモ・カタログの操作
struct DriveDetail: View {
    @ObservedObject var model: AppModel
    let drive: Drive

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                if drive.capacity > 0 { line(LF("drive.capacity", byteText(drive.capacity), byteText(drive.volume?.free ?? drive.catalog?.info.free ?? 0))) }
                if let format = drive.volume?.format ?? drive.catalog?.info.format, !format.isEmpty { line(format) }
                if let info = drive.catalog?.info {
                    line(LF("drive.counts", number(info.files), number(info.folders)))
                    line(LF("drive.scannedAt", DateFormatter.localizedString(from: info.scannedAt, dateStyle: .medium, timeStyle: .short)))
                    if info.unreadable > 0 {
                        Label(LF("status.unreadable", number(info.unreadable)), systemImage: "exclamationmark.triangle.fill").font(.system(size: 11)).foregroundStyle(.orange)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            if drive.catalog != nil {
                TextField(L("memo.placeholder"), text: Binding(get: { drive.memo }, set: { model.setMemo($0, for: drive.id) }))
                    .textFieldStyle(.roundedBorder).font(.system(size: 12)).help(L("memo.tip")).accessibilityLabel(L("memo.label"))
            }
            if model.scans[drive.id] != nil {
                Button(L("button.stop")) { model.cancelBuild(drive.id) }
            } else {
                Button(L(drive.catalog == nil ? "button.create" : "button.update")) { model.build(drive.id) }
                    .disabled(!drive.isConnected).help(L(drive.isConnected ? "tip.build" : "tip.connect"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }

    private func line(_ text: String) -> some View {
        Text(text).font(.system(size: 11)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - 右：検索結果・フォルダーの中身

struct ResultColumn: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            title.frame(height: 16)
            Group {
                switch model.mode {
                case .noCatalogs: placeholder(L(model.drives.isEmpty ? "empty.noDrives" : "empty.noCatalogs"), build: model.drives.filter(\.isConnected))
                case .prompt: placeholder(L("empty.prompt"))
                case .notCataloged: placeholder(L("empty.notCataloged"), build: [model.selectedDrive].compactMap { $0 })
                case .browse where model.rows.isEmpty: placeholder(L("empty.folder"))
                case .results where model.rows.isEmpty: placeholder(L("empty.results"))
                case .browse, .results: FileTable(model: model)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .modifier(WhiteBox())
            footer
        }
    }

    @ViewBuilder private var title: some View {
        switch model.mode {
        case .results:
            Text(model.total > model.rows.count ? LF("results.limited", number(model.total), number(model.rows.count)) : LF("results.count", number(model.total)))
                .font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary)
        case .browse: breadcrumb
        default: Text(" ")
        }
    }

    /// 開いている場所。上のフォルダーを押すと戻る
    private var breadcrumb: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                crumb(model.selectedDrive?.name ?? "", CatalogWriter.rootID, isLast: model.crumbs.isEmpty)
                ForEach(model.crumbs, id: \.id) { item in
                    Image(systemName: "chevron.right").font(.system(size: 9)).foregroundStyle(.secondary).accessibilityHidden(true)
                    crumb(item.displayName, item.id, isLast: item.id == model.crumbs.last?.id)
                }
            }
        }
    }

    private func crumb(_ name: String, _ id: Int64, isLast: Bool) -> some View {
        Button(name) { model.openFolder(id) }.buttonStyle(.plain).disabled(isLast)
            .font(.system(size: 12, weight: isLast ? .semibold : .regular)).foregroundStyle(isLast ? Color.primary : appTint)
    }

    private func placeholder(_ text: String, build drives: [Drive] = []) -> some View {
        VStack(spacing: 16) {
            Text(text).foregroundStyle(.secondary).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            ForEach(drives) { drive in
                if let scan = model.scans[drive.id] {
                    HStack(spacing: 8) { ProgressView().controlSize(.small); Text(drive.name + "  " + LF("drive.scanning", number(scan.count))).monospacedDigit() }
                } else {
                    Button(LF("button.createFor", drive.name)) { model.build(drive.id) }.controlSize(.large)
                }
            }
        }
        .padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var footer: some View {
        HStack(alignment: .center, spacing: 12) {
            if let status = model.status {
                Label(status.text, systemImage: status.isWarning ? "exclamationmark.triangle.fill" : "checkmark.circle")
                    .font(.system(size: 12)).foregroundStyle(status.isWarning ? Color.orange : Color.secondary)
                    .lineLimit(2).textSelection(.enabled).help(status.text)
            } else if let row = model.currentRow {
                Text(row.catalog.info.name + "/" + SearchText.display(row.relativePath)).font(.system(size: 12)).foregroundStyle(.secondary)
                    .lineLimit(1).truncationMode(.middle).textSelection(.enabled).help(SearchText.display(row.relativePath))
            }
            Spacer(minLength: 0)
            Button(L("menu.reveal")) { if let row = model.currentRow { model.reveal(row) } }.disabled(model.currentRow == nil)
        }
        .frame(minHeight: 24)
    }
}

// MARK: - 設定

struct SettingsView: View {
    @ObservedObject var model: AppModel
    @ObservedObject var launcher: AppLauncherHotkey
    @AppStorage("resident") var resident = false
    @AppStorage("autoUpdate") var autoUpdate = false
    @AppStorage("includePackageContents") var includePackageContents = false
    @AppStorage("notifyCompletion") var notifyCompletion = false

    var body: some View {
        SettingsTabs(sections: [
            (SettingsUI.launchTitle, AnyView(VStack(spacing: 16) {
                SettingsSection(SettingsUI.launchTitle) {
                    LaunchPresenceSection(title: SettingsUI.launchTitle, loginControl: LoginAtLaunchView(), residentTitle: L("resident"), residentDetail: L("residentDetail"), resident: $resident,
                                          presenceExtra: MenuBarPresenceView(), shortcutTitle: L("launchShortcut"), shortcutButton: L("openShortcuts"), shortcutDetail: L("shortcutDetail")) {
                        NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/Shortcuts.app"))
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(SettingsUI.shortcutTitle).padding(.top, 4)
                        Toggle(HotkeyText.enable, isOn: $launcher.enabled)
                        HotkeyField(id: AppLauncherHotkey.fieldID, combo: $launcher.combo, allowsClear: true, registered: launcher.registered, isEnabled: launcher.enabled)
                        Explanation(L("appHotkeyHint"))
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }
            })),
            (L("settings.catalog"), AnyView(VStack(spacing: 16) {
                SettingsSection(L("settings.catalog")) {
                    VStack(alignment: .leading, spacing: 6) {
                        Toggle(L("settings.autoUpdate"), isOn: $autoUpdate)
                        Explanation(L("settings.autoUpdateDetail"))
                        Toggle(L("settings.packages"), isOn: $includePackageContents).padding(.top, 6)
                        Explanation(L("settings.packagesDetail"))
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }
                SettingsSection(L("settings.storage")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Explanation(L("settings.storageDetail"))
                        Button(L("settings.showStorage")) { model.showStoreFolder() }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }
            })),
            (NotificationPreferences.title, AnyView(SettingsSection(NotificationPreferences.title) {
                NotificationPermissionView(enabled: $notifyCompletion, toggleTitle: L("settings.notify"))
            })),
            (SettingsSync.shared.tabTitle, AnyView(SettingsSharingView())),
            (AboutSection.title, AnyView(AboutView())),
        ])
        .frame(minWidth: 600, maxWidth: .infinity, minHeight: 460, maxHeight: .infinity)
    }
}
