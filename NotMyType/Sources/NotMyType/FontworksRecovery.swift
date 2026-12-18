import Foundation
import CoreText

/// LETS can replace a file (and its library ID) while the Mac is logged out.
/// Keep the last successful action by PostScript name independent of the scan.
enum FontworksRecovery {
    struct Choice: Codable, Equatable, Sendable {
        let date: Date
        let enabled: Bool
    }
    typealias Choices = [String: Choice]
    private static let key = "fontworks.lastChoice.v1"

    static func remember(_ files: [FontFile], defaults: UserDefaults = .standard) {
        let previous = saved(defaults)
        var choices = previous
        for file in files where file.fileName.hasPrefix("FOT-") || file.vendor == "FWKS"
            || file.faces.contains(where: { previous[$0.postScriptName] != nil }) {
            update(file, in: &choices)
        }
        if choices != previous, let bytes = try? JSONEncoder().encode(choices) {
            defaults.set(bytes, forKey: key)
        }
    }

    static func saved(_ defaults: UserDefaults = .standard) -> Choices {
        guard let bytes = defaults.data(forKey: key) else { return [:] }
        return (try? JSONDecoder().decode(Choices.self, from: bytes)) ?? [:]
    }

    private static func update(_ file: FontFile, in choices: inout Choices) {
        guard file.activatedAt != nil || file.deactivatedAt != nil else { return }
        let on = file.activatedAt ?? .distantPast
        let off = file.deactivatedAt ?? .distantPast
        // Only Fontworks files may supply an OFF instruction. A newer ON
        // for another copy with the same name must still cancel that intent.
        guard file.fileName.hasPrefix("FOT-") || file.vendor == "FWKS" || on >= off else { return }
        let choice = Choice(date: max(on, off), enabled: on >= off)
        for face in file.faces where !face.postScriptName.isEmpty {
            let name = face.postScriptName
            if let old = choices[name], old.date > choice.date || (old.date == choice.date && old.enabled) { continue }
            choices[name] = choice
        }
    }

    static func disabled(in data: LibraryData, saved: Choices) -> Set<String> {
        var choices = saved
        var protected = Set<String>()
        for file in data.files {
            update(file, in: &choices)
            if data.active.contains(file.id) { protected.formUnion(file.faces.map(\.postScriptName)) }
        }
        return Set(choices.compactMap { $0.value.enabled ? nil : $0.key }).subtracting(protected)
    }

    static func matches(_ url: URL, names: Set<String>, disabled: Set<String>) -> Bool {
        let root = URL(fileURLWithPath: SystemFolder.user.path).standardizedFileURL.path
        return url.deletingLastPathComponent().standardizedFileURL.path == root
            && url.lastPathComponent.hasPrefix("FOT-")
            && ["otf", "ttf"].contains(url.pathExtension.lowercased())
            && !names.isEmpty && names.isSubset(of: disabled)
    }

    static func targets(_ disabled: Set<String>) -> [URL] {
        guard !disabled.isEmpty else { return [] }
        let collection = CTFontCollectionCreateFromAvailableFonts(nil)
        let descriptors = CTFontCollectionCreateMatchingFontDescriptors(collection) as? [CTFontDescriptor] ?? []
        var byURL = [URL: Set<String>]()
        for descriptor in descriptors {
            guard let url = CTFontDescriptorCopyAttribute(descriptor, kCTFontURLAttribute) as? URL,
                  url.lastPathComponent.hasPrefix("FOT-"),
                  let name = CTFontDescriptorCopyAttribute(descriptor, kCTFontNameAttribute) as? String else { continue }
            byURL[url, default: []].insert(name)
        }
        return byURL.compactMap { url, names in
            guard matches(url, names: names, disabled: disabled),
                  (try? url.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == false else { return nil }
            return url
        }
    }
}

extension LibraryData {
    /// Resolve activation independently of the direction of a shared-library merge.
    mutating func reconcileActivation(with other: LibraryData) {
        var indices = [String: Int]()
        for i in files.indices { indices[files[i].path] = i }
        for file in other.files {
            guard let i = indices[file.path] else { continue }
            if let on = file.activatedAt, on > (files[i].activatedAt ?? .distantPast) {
                files[i].activatedAt = on
                if other.active.contains(file.id) { active.insert(files[i].id) }
            }
            if let off = file.deactivatedAt, off > (files[i].deactivatedAt ?? .distantPast) { files[i].deactivatedAt = off }
            if let off = files[i].deactivatedAt, off > (files[i].activatedAt ?? .distantPast) {
                active.remove(files[i].id)
            }
        }
    }
}
