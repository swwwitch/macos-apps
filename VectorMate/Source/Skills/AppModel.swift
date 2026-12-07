import AppKit
import SwiftUI

@MainActor
final class SkillsModel: ObservableObject {
    @Published var skills: [Skill] = []
    @Published var location: SkillsLocation = .missing
    @Published var selection: Skill.ID?

    let mover = SkillsFolderMover()
    private var observers: [NSObjectProtocol] = []
    private var watcher: DispatchSourceFileSystemObject?
    private var watchedPath: String?

    /// 中身を読めるフォルダーがあるか（実フォルダー、またはリンク先がある）
    var folderExists: Bool { location.folder != nil }

    init() {
        refresh()
        // アプリに戻ったときに読み直す（Illustrator でスキルを足したあと、Finder でリンクを変えたあとなど）
        observers.append(NotificationCenter.default.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        })
    }

    func refresh() {
        location = mover.location
        skills = location.folder.map { SkillStore.load(from: $0) } ?? []
        if let selection, !skills.contains(where: { $0.id == selection }) { self.selection = nil }
        watchFolder()
    }

    /// フォルダーの中身が変わったら読み直す（前面になくても一覧を新しくする）
    private func watchFolder() {
        let path = location.folder?.path
        if path == watchedPath, watcher != nil { return }
        watcher?.cancel(); watcher = nil; watchedPath = path
        guard let path else { return }
        let fd = open(path, O_EVTONLY)
        guard fd >= 0 else { return }
        let source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: [.write, .rename, .delete], queue: .main)
        source.setEventHandler { [weak self] in
            let events = self?.watcher?.data ?? []
            Task { @MainActor in
                guard let self else { return }
                // フォルダー自体が消えた・移ったときは見張り直す
                if events.contains(.delete) || events.contains(.rename) { self.watcher?.cancel(); self.watcher = nil }
                self.refresh()
            }
        }
        source.setCancelHandler { close(fd) }
        source.resume()
        watcher = source
    }

    // MARK: 開く

    func openFolder() {
        guard let folder = location.folder else { NSSound.beep(); return }
        NSWorkspace.shared.open(folder)
    }

    func reveal(_ skill: Skill) {
        NSWorkspace.shared.activateFileViewerSelecting([skill.hasSkillFile ? skill.skillFileURL : skill.folderURL])
    }

    func openSkillFile(_ skill: Skill) {
        guard skill.hasSkillFile else { NSSound.beep(); return }
        NSWorkspace.shared.open(skill.skillFileURL)
    }

    // MARK: 保存場所

    /// 今の状態で使える保存場所の操作
    enum LocationAction { case move, change, link }
    var locationAction: LocationAction {
        switch location {
        case .real: return .move
        case .linked: return .change
        case .broken, .missing: return .link
        }
    }

    func performLocationAction() {
        switch locationAction {
        case .move, .change: relocate()
        case .link: createLink()
        }
    }

    /// skills を選んだ場所へ移す（実フォルダーなら移動、リンクならリンク先を移して向き先を変える）。選んだ場所に skills があればマージ
    func relocate() {
        refresh()
        guard let current = location.folder else { NSSound.beep(); return }
        let isChange = location.isLinked
        guard let chosen = chooseFolder(message: SL(isChange ? "panel.change" : "panel.move"), prompt: SL(isChange ? "panel.prompt.change" : "panel.prompt.move")) else { return }
        let target = SkillsFolderMover.skillsTarget(for: chosen)
        var isDirectory: ObjCBool = false
        if FileManager.default.fileExists(atPath: target.path, isDirectory: &isDirectory), isDirectory.boolValue {
            let detail = SLF("confirm.merge.detail", displayPath(current), skillCountText(current), displayPath(target), skillCountText(target))
            guard confirm(SL("confirm.merge"), detail, button: SL("button.merge")) else { return }
            run {
                let result = try self.mover.merge(into: target)
                return SLF("done.merge.detail", self.displayPath(result.target), result.added, result.replaced, result.kept, result.same, self.displayPath(result.backup))
            }
        } else {
            let detail = SLF(isChange ? "confirm.change.detail" : "confirm.move.detail", displayPath(current), displayPath(target))
            guard confirm(SL(isChange ? "confirm.change" : "confirm.move"), detail, button: SL(isChange ? "button.changeDo" : "button.moveDo")) else { return }
            run { SLF("done.move.detail", self.displayPath(try self.mover.move(to: target))) }
        }
    }

    /// skills が無い・リンク切れのときに、選んだ場所を指すリンクだけを作る（何も移さない）
    func createLink() {
        refresh()
        guard location.needsLink, let chosen = chooseFolder(message: SL("panel.link"), prompt: SL("panel.prompt.link")) else { return }
        let target = SkillsFolderMover.skillsTarget(for: chosen)
        let exists = FileManager.default.fileExists(atPath: target.path)
        let detail = SLF(exists ? "confirm.link.detail" : "confirm.linkNew.detail", displayPath(target), displayPath(SkillStore.folder))
        guard confirm(SL("confirm.link"), detail, button: SL("button.linkDo")) else { return }
        run { SLF("done.link.detail", self.displayPath(try self.mover.link(to: target))) }
    }

    private func run(_ operation: () throws -> String) {
        do {
            let message = try operation()
            refresh()
            let alert = NSAlert()
            alert.messageText = SL("done.title")
            alert.informativeText = message
            alert.runModal()
        } catch {
            refresh()
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = SL("error.title")
            alert.informativeText = error.localizedDescription
            alert.runModal()
        }
    }

    private func chooseFolder(message: String, prompt: String) -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.message = message
        panel.prompt = prompt
        return panel.runModal() == .OK ? panel.url : nil
    }

    /// 確かめる（実行のボタンを既定にしない。Esc でキャンセル）
    private func confirm(_ title: String, _ detail: String, button: String) -> Bool {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = detail
        alert.addButton(withTitle: SL("button.cancel"))
        alert.addButton(withTitle: button)
        alert.buttons[0].keyEquivalent = "\u{1b}"
        alert.buttons[1].keyEquivalent = ""
        return alert.runModal() == .alertSecondButtonReturn
    }

    func displayPath(_ url: URL) -> String {
        let home = NSHomeDirectory()
        return url.path.hasPrefix(home + "/") ? "~" + url.path.dropFirst(home.count) : url.path
    }

    private func skillCountText(_ folder: URL) -> String {
        SLF("count.skills", SkillStore.load(from: folder).count)
    }
}
