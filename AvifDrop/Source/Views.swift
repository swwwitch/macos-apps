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

struct MainView: View {
    @ObservedObject var model: AppModel
    @AppStorage("quality") private var quality = AppModel.defaultQuality
    @State private var targeted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            qualityRow
            content
            footer
        }
        .padding(24)
        .frame(minWidth: 520, maxWidth: .infinity, minHeight: 460, maxHeight: .infinity)
        .background(Color(nsColor: AppSurface.color))
        .dropDestination(for: URL.self) { urls, _ in model.add(urls); return !urls.isEmpty } isTargeted: { targeted = $0 }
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

    private var qualityRow: some View {
        HStack(spacing: 10) {
            Text(L("quality.title"))
            Text(L("quality.small")).font(.system(size: 11)).foregroundStyle(.secondary).accessibilityHidden(true)
            Slider(value: Binding(get: { Double(quality) }, set: { quality = Int(($0 / 5).rounded()) * 5 }), in: 30...95)
                .accessibilityLabel(L("quality.title")).accessibilityValue("\(quality)")
            Text(L("quality.fine")).font(.system(size: 11)).foregroundStyle(.secondary).accessibilityHidden(true)
            Text("\(quality)").monospacedDigit().frame(width: 28, alignment: .trailing)
        }
        .help(L("quality.tip"))
    }

    private var content: some View {
        Group {
            if model.jobs.isEmpty { emptyDrop } else { list }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .textBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(targeted ? appTint : Color(nsColor: .separatorColor),
                                                                  style: StrokeStyle(lineWidth: targeted ? 3 : 1.5, dash: model.jobs.isEmpty && !targeted ? [7, 5] : [])))
    }

    private var emptyDrop: some View {
        VStack(spacing: 14) {
            Image(systemName: "photo.on.rectangle.angled").font(.system(size: 44, weight: .light)).foregroundStyle(targeted ? appTint : Color.secondary).accessibilityHidden(true)
            Text(L("drop.title")).font(.system(size: 15, weight: .medium))
            Text(L("drop.detail")).font(.system(size: 12)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if model.collecting > 0 { ProgressView().controlSize(.small) } else { Button(L("button.choose")) { model.chooseFiles() }.padding(.top, 4) }
        }
        .padding(24)
        .accessibilityElement(children: .contain).accessibilityLabel(L("drop.title"))
    }

    private var list: some View {
        ScrollViewReader { proxy in
            List(selection: $model.selection) {
                ForEach(model.jobs) { job in
                    JobRow(job: job).tag(job.id).contextMenu { Button(L("menu.reveal")) { model.reveal(job.id) } }
                }
            }
            .listStyle(.inset).scrollContentBackground(.hidden)
            .onChange(of: model.jobs.count) { _ in if let last = model.jobs.last { proxy.scrollTo(last.id) } }
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                if model.isBusy, !model.jobs.isEmpty {
                    ProgressView(value: Double(model.finishedCount), total: Double(model.jobs.count)).frame(maxWidth: 200)
                    Text(LF("status.progress", model.finishedCount, model.jobs.count)).font(.system(size: 12)).monospacedDigit()
                } else if !model.jobs.isEmpty {
                    let before = model.results.reduce(0) { $0 + $1.before }, after = model.results.reduce(0) { $0 + $1.after }
                    if !model.results.isEmpty { Text(LF("status.done", model.results.count, byteText(before), byteText(after), changeText(before, after))).font(.system(size: 12)) }
                    if model.failedCount > 0 { warning(LF("status.failed", model.failedCount)) }
                }
                if let note = model.note { warning(note) }
            }
            Spacer(minLength: 0)
            if model.isBusy {
                Button(L("button.stop")) { model.cancel() }
            } else if !model.jobs.isEmpty {
                Button(L("button.clear")) { model.clear() }
                Button(L("menu.reveal")) { model.reveal() }.disabled(model.results.isEmpty && model.selection == nil)
            }
        }
        .frame(minHeight: 34)
    }

    private func warning(_ text: String) -> some View {
        Label { Text(text) } icon: { Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange) }
            .font(.system(size: 12)).fixedSize(horizontal: false, vertical: true)
    }
}

struct JobRow: View {
    let job: Job

    var body: some View {
        HStack(spacing: 10) {
            icon.frame(width: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13)).lineLimit(1).truncationMode(.middle)
                if let detail { Text(detail).font(.system(size: 11)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
            }
            Spacer(minLength: 8)
            if case .done(let result) = job.state {
                Text(byteText(result.before) + " → " + byteText(result.after)).font(.system(size: 12)).foregroundStyle(.secondary).monospacedDigit().fixedSize()
                Text(changeText(result.before, result.after)).font(.system(size: 12, weight: .semibold)).monospacedDigit().frame(width: 52, alignment: .trailing)
            }
        }
        .padding(.vertical, 4)
        .help(job.source.path)
        .accessibilityElement(children: .combine)
    }

    private var title: String {
        if case .done(let result) = job.state { return result.output.lastPathComponent }
        return job.source.lastPathComponent
    }
    private var detail: String? {
        switch job.state {
        case .failed(let message): return message
        case .cancelled: return L("state.cancelled")
        case .done(let result):
            var notes: [String] = []
            if result.firstFrameOnly { notes.append(L("state.firstFrame")) }
            if result.after > result.before { notes.append(L("state.larger")) }
            return notes.isEmpty ? nil : notes.joined(separator: " ")
        default: return nil
        }
    }
    @ViewBuilder private var icon: some View {
        switch job.state {
        case .waiting: Image(systemName: "clock").foregroundStyle(.secondary).accessibilityLabel(L("state.waiting"))
        case .working: ProgressView().controlSize(.small).accessibilityLabel(L("state.working"))
        case .done: Image(systemName: "checkmark.circle.fill").foregroundStyle(.green).accessibilityLabel(L("state.done"))
        case .failed: Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange).accessibilityLabel(L("state.failed"))
        case .cancelled: Image(systemName: "minus.circle").foregroundStyle(.secondary).accessibilityLabel(L("state.cancelled"))
        }
    }
}

// MARK: - 設定

struct SettingsView: View {
    @ObservedObject var model: AppModel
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
            (SettingsSync.shared.tabTitle, AnyView(SettingsSharingView())),
            (AboutSection.title, AnyView(AboutView())),
        ])
        .frame(minWidth: 600, maxWidth: .infinity, minHeight: 460, maxHeight: .infinity)
    }
}
