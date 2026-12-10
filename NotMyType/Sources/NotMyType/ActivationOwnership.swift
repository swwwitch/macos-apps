import Foundation

/// Activation intent is local to this Mac/edition, never synced with library membership.
struct ActivationOwnership: Codable, Equatable {
    var groups: [String: Set<UUID>] = [:]
    var retained: Set<UUID> = []

    var owned: Set<UUID> { groups.values.reduce(into: Set<UUID>()) { $0.formUnion($1) } }
    func protectedIDs(excluding owner: String) -> Set<UUID> {
        groups.filter { $0.key != owner }.values.reduce(into: retained) { $0.formUnion($1) }
    }
    mutating func activated(_ ids: Set<UUID>, owner: String?, alreadyActive: Set<UUID>) {
        if let owner {
            // Fonts already active outside our tracked groups must remain active.
            retained.formUnion(alreadyActive.intersection(ids).subtracting(owned))
            groups[owner, default: []].formUnion(ids)
        } else { retained.formUnion(ids) }
    }
    mutating func released(_ ids: Set<UUID>, owner: String?) {
        if let owner {
            groups[owner]?.subtract(ids)
            if groups[owner]?.isEmpty == true { groups.removeValue(forKey: owner) }
        } else {
            retained.subtract(ids)
            for key in Array(groups.keys) { groups[key]?.subtract(ids) }
        }
    }
    mutating func reconcile(_ membership: [String: Set<UUID>]) {
        // Removing a group/member does not deactivate its fonts.
        for key in Array(groups.keys) {
            let removed = groups[key, default: []].subtracting(membership[key] ?? [])
            retained.formUnion(removed)
            groups[key]?.subtract(removed)
            if groups[key]?.isEmpty == true { groups.removeValue(forKey: key) }
        }
    }
    static let key = "fontActivation.ownership.v1"
    static func load() -> Self {
        guard let bytes = UserDefaults.standard.data(forKey: key),
              let value = try? JSONDecoder().decode(Self.self, from: bytes) else { return Self() }
        return value
    }
    func save() {
        if let bytes = try? JSONEncoder().encode(self) { UserDefaults.standard.set(bytes, forKey: Self.key) }
    }
}
