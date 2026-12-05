import Foundation

/// Search names remain separate, so ^ matches a name boundary rather than a joined string.
actor FontSearchIndex {
    struct Entry: Sendable {
        let names: [String]
        let metadata: String
        func matches(_ query: FontSearchQuery) -> Bool {
            names.contains(where: query.matches) || (!query.isPrefix && query.matches(metadata))
        }
    }
    private var revision = -1
    private var entries: [(UUID, Entry)] = []

    func search(_ text: String, files: [FontFile], revision: Int) throws -> Set<UUID> {
        if revision != self.revision {
            var next: [(UUID, Entry)] = []
            next.reserveCapacity(files.count)
            for file in files {
                try Task.checkCancellation()
                var names = [file.fileName]
                for face in file.faces {
                    names += [face.family, face.localizedFamily ?? "", face.postScriptName, face.fullName]
                }
                var metadata = ""
                if let record = FontDB.record(for: file) {
                    names += [record.name, record.menuName]
                    metadata = record.searchText
                }
                next.append((file.id, Entry(names: names, metadata: metadata)))
            }
            // A canceled build never replaces the last complete index.
            entries = next
            self.revision = revision
        }
        let query = FontSearchQuery(text)
        var found = Set<UUID>()
        for (id, entry) in entries {
            try Task.checkCancellation()
            if entry.matches(query) { found.insert(id) }
        }
        return found
    }
}
