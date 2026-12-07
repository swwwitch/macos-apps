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

// MARK: - 主画面

struct MainView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            header
            listBox
            bottomBar
        }
        .padding(24)
        .frame(minWidth: 520, maxWidth: .infinity, minHeight: 460, maxHeight: .infinity)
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

    @ViewBuilder private var listBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(model.folderExists ? LF("list.count", model.skills.count) : L("list.title"))
                .font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary)
            Group {
                if case .broken = model.location {
                    placeholder(L("empty.broken"))
                } else if !model.folderExists {
                    placeholder(L("empty.noFolder"))
                } else if model.skills.isEmpty {
                    placeholder(L("empty.noSkills"))
                } else {
                    List(model.skills, selection: $model.selection) { skill in
                        SkillRow(skill: skill)
                            .contextMenu {
                                Button(L("menu.openSkillFile")) { model.openSkillFile(skill) }.disabled(!skill.hasSkillFile)
                                Button(L("menu.reveal")) { model.reveal(skill) }
                            }
                    }
                    .listStyle(.inset)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(nsColor: .textBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(nsColor: .separatorColor)))
        }
    }

    private func placeholder(_ text: String) -> some View {
        Text(text).foregroundStyle(.secondary).multilineTextAlignment(.center)
            .padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// 場所の行（状態と、状態に合った操作のボタン）と、フォルダーを開くボタン
    private var bottomBar: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L("location.label")).font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary)
                    locationText
                }
                Spacer(minLength: 12)
                Button(L(actionTitleKey)) { model.performLocationAction() }
                    .help(L(actionTipKey))
            }
            HStack {
                Spacer()
                Button(L("button.openFolder")) { model.openFolder() }
                    .disabled(!model.folderExists)
                    .help(L("tip.openFolder"))
            }
        }
    }

    @ViewBuilder private var locationText: some View {
        switch model.location {
        case .real(let url):
            pathText(model.displayPath(url), note: nil, full: url.path)
        case .linked(let target):
            pathText(model.displayPath(target), note: L("location.linked"), full: target.path)
        case .broken(let target):
            Label(LF("location.broken", target), systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 12)).foregroundStyle(.orange).lineLimit(1).truncationMode(.middle).help(target)
        case .missing:
            Text(L("location.missing")).font(.system(size: 12)).foregroundStyle(.secondary)
        }
    }

    private func pathText(_ path: String, note: String?, full: String) -> some View {
        HStack(spacing: 6) {
            Text(path).font(.system(size: 12)).lineLimit(1).truncationMode(.middle).textSelection(.enabled)
            if let note {
                Label(note, systemImage: "arrow.turn.up.right").font(.system(size: 11)).foregroundStyle(.secondary).fixedSize()
            }
        }
        .help(full)
    }

    private var actionTitleKey: String {
        switch model.locationAction {
        case .move: return "button.move"
        case .change: return "button.change"
        case .link: return "button.link"
        }
    }

    private var actionTipKey: String {
        switch model.locationAction {
        case .move: return "tip.move"
        case .change: return "tip.change"
        case .link: return "tip.link"
        }
    }
}

struct SkillRow: View {
    let skill: Skill

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(skill.folderName).font(.system(size: 13, weight: .semibold))
                if !skill.version.isEmpty {
                    Text(LF("row.version", skill.version)).font(.system(size: 11)).foregroundStyle(.secondary)
                }
            }
            if !skill.hasSkillFile {
                Label(L("row.noSkillFile"), systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 11)).foregroundStyle(.orange)
            } else if !skill.description.isEmpty {
                Text(skill.description).font(.system(size: 12)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - 設定

struct SettingsView: View {
    @ObservedObject var launcher: AppLauncherHotkey
    @AppStorage("resident") var resident = false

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
            (AboutSection.title, AnyView(AboutView())),
        ])
        .frame(minWidth: 560, maxWidth: .infinity, minHeight: 440, maxHeight: .infinity)
    }
}
