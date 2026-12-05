import Foundation

/// A registration delta is safe only if every changed path belongs to known files.
/// Unknown external fonts or a notification with unchanged URLs require a full reconciliation.
struct FontStateSnapshot: Sendable {
    var paths = Set<String>()
    var files: [UUID: FontFile] = [:]
    var states: [UUID: FontState] = [:]

    static func refresh(files: [FontFile], paths: Set<String>, previous: Self?,
                        exists: (String) -> Bool, isSystem: (String) -> Bool,
                        resolve: (FontFile) -> FontState) throws -> Self {
        let changed = previous.map { $0.paths.symmetricDifference(paths) } ?? []
        let known = Set(files.map(\.path)).union(previous.map { Set($0.files.values.map(\.path)) } ?? [])
        let full = previous == nil || changed.isEmpty || !changed.isSubset(of: known)
        var names = Set<String>()
        if !full {
            for file in files where changed.contains(file.path) { names.formUnion(file.faces.map(\.postScriptName)) }
            if let previous {
                for file in previous.files.values where changed.contains(file.path) { names.formUnion(file.faces.map(\.postScriptName)) }
            }
        }
        var next = Self(paths: paths)
        for file in files {
            try Task.checkCancellation()
            next.files[file.id] = file
            if isSystem(file.path) { next.states[file.id] = .active; continue }
            if !exists(file.path) { next.states[file.id] = .missing; continue }
            let old = previous?.states[file.id]
            let sameFile = previous?.files[file.id] == file
            let affectedName = file.faces.contains { names.contains($0.postScriptName) }
            let affectedConflict: Bool
            if case .conflict(let path) = old { affectedConflict = changed.contains(path) } else { affectedConflict = false }
            if !full, sameFile, let old, old != .missing, !affectedName, !affectedConflict {
                next.states[file.id] = old
            } else {
                next.states[file.id] = resolve(file)
            }
        }
        return next
    }
}
