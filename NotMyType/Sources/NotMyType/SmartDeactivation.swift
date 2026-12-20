import SwiftUI

enum FontNameCopy {
    static func text(_ files: [FontFile], postScript: Bool) -> String {
        var seen = Set<String>()
        return files.flatMap(\.faces).compactMap { face -> String? in
            let name: String
            if postScript {
                name = face.postScriptName
            } else if face.localizedFamily?.isEmpty == false {
                let style = face.localizedStyle?.isEmpty == false ? face.displayStyle : face.style
                name = style.isEmpty ? face.displayFamily : face.displayFamily + " " + style
            } else {
                name = face.fullName.isEmpty ? face.family : face.fullName
            }
            let id = face.postScriptName.isEmpty ? name : face.postScriptName
            guard !name.isEmpty, seen.insert(id).inserted else { return nil }
            return name
        }.joined(separator: "\n")
    }

    @MainActor static func copy(_ files: [FontFile], postScript: Bool) {
        let value = text(files, postScript: postScript)
        guard !value.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)
    }
}

enum SmartDeactivation {
    static let enabledKey = "smartDeactivation.enabled"
    static let rulesKey = "smartDeactivation.rules"
    static let initial = "^FOTK\n^HG\n^SD\n^セイビ\n^セプテンバー\n^タカ"

    static func matches(_ files: [FontFile], rules: String) -> [FontFile] {
        let queries = rules.split(whereSeparator: \.isNewline).compactMap { line -> FontSearchQuery? in
            var prefix = line.trimmingCharacters(in: .whitespaces)
            if prefix.hasPrefix("^") { prefix.removeFirst() }
            prefix = prefix.trimmingCharacters(in: .whitespaces)
            return prefix.isEmpty ? nil : FontSearchQuery("^" + prefix)
        }
        guard !queries.isEmpty else { return [] }
        return files.filter { file in
            var names = [file.fileName]
            for face in file.faces {
                names += [face.family, face.localizedFamily ?? "", face.postScriptName, face.fullName]
            }
            if let record = FontDB.record(for: file) { names += [record.name, record.menuName] }
            return queries.contains { query in names.contains(where: query.matches) }
        }
    }
}

extension LibraryStore {
    func smartCandidates(since launch: Date? = nil) -> [FontFile] {
        let protected = activationOwnership.owned
        return data.files.filter { file in
            isActive(file) && !Self.isLocked(file) && !protected.contains(file.id)
                && (launch.map { (file.activatedAt ?? .distantPast) < $0 } ?? true)
        }
    }

    func startSmartDeactivation() {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: SmartDeactivation.enabledKey) else { return }
        let launch = Date()
        Task { @MainActor in
            // Check after the initial scan and again for late registrations.
            for delay in [4, 10, 25, 90] {
                do { try await Task.sleep(for: .seconds(delay)) } catch { return }
                guard defaults.bool(forKey: SmartDeactivation.enabledKey) else { return }
                guard !isBusy else { continue }
                let rules = defaults.string(forKey: SmartDeactivation.rulesKey) ?? SmartDeactivation.initial
                let files = smartCandidates(since: launch)
                let matches = await Task.detached(priority: .utility) {
                    SmartDeactivation.matches(files, rules: rules)
                }.value
                guard !isBusy, !matches.isEmpty, defaults.bool(forKey: SmartDeactivation.enabledKey),
                      (defaults.string(forKey: SmartDeactivation.rulesKey) ?? SmartDeactivation.initial) == rules else { continue }
                let ids = Set(matches.map(\.id))
                let targets = smartCandidates(since: launch).filter { ids.contains($0.id) }
                if !targets.isEmpty { setActive(targets, false) }
            }
        }
    }
}

struct SmartDeactivationSettings: View {
    @AppStorage(SmartDeactivation.enabledKey) private var enabled = false
    @AppStorage(SmartDeactivation.rulesKey) private var rules = SmartDeactivation.initial
    @ObservedObject private var store = LibraryStore.shared
    @State private var preview: [FontFile] = []
    @State private var showing = false
    @State private var checking = false

    var body: some View {
        SettingsSection(L("スマート非アクティブ")) {
            Toggle(L("起動時に一致するフォントを非アクティブにする"), isOn: $enabled)
            Text(L("先頭一致の条件を1行に1つ入力します。対象はファイル単位です。"))
                .font(.caption).foregroundStyle(.secondary)
            TextEditor(text: $rules).font(.system(.body, design: .monospaced))
                .frame(height: 108).border(Color.secondary.opacity(0.3))
                .accessibilityLabel(L("スマート非アクティブ"))
            HStack {
                Button(L("対象を確認…")) {
                    checking = true
                    let input = rules
                    let files = store.smartCandidates()
                    Task {
                        let result = await Task.detached(priority: .userInitiated) {
                            SmartDeactivation.matches(files, rules: input)
                        }.value
                        checking = false
                        guard rules == input else { return }
                        preview = result
                        showing = true
                    }
                }.disabled(checking || store.isBusy)
                Button(L("条件を初期値に戻す")) { rules = SmartDeactivation.initial }
            }
        }
        .sheet(isPresented: $showing) {
            VStack(alignment: .leading, spacing: 12) {
                Text(L("対象ファイル（%d件）", preview.count)).font(.headline)
                List(preview) { file in
                    VStack(alignment: .leading) {
                        Text(file.fileName)
                        Text(file.path).font(.caption).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
                    }
                }
                HStack {
                    Spacer()
                    Button(L("キャンセル")) { showing = false }.keyboardShortcut(.cancelAction)
                    Button(L("非アクティブにする")) {
                        let ids = Set(preview.map(\.id))
                        let targets = store.smartCandidates().filter { ids.contains($0.id) }
                        showing = false
                        if !targets.isEmpty { store.setActive(targets, false) }
                    }.disabled(preview.isEmpty || store.isBusy)
                }
            }.padding().frame(width: 520, height: 380)
        }
    }
}
