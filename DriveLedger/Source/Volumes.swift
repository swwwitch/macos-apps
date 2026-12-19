import DiskArbitration
import Foundation

/// いま Mac につないでいる外付けのドライブ（ボリューム）
struct Volume: Equatable {
    /// カタログと結びつける ID（ボリュームの UUID。無い形式では名前と容量から作る）
    let id: String
    let name: String
    let url: URL
    let capacity: Int64
    let free: Int64
    let format: String
    /// つないでいる装置（1台に複数のボリュームがあるときは同じ値）。わからなければ nil
    let device: String?

    var catalogInfo: CatalogInfo { CatalogInfo(driveID: id, name: name, format: format, capacity: capacity, free: free) }
}

enum Volumes {
    /// 試すときは起動の引数 -IncludeDiskImages YES でディスクイメージも対象にする
    static let includesDiskImages = UserDefaults.standard.bool(forKey: "IncludeDiskImages")

    static func external() -> [Volume] {
        let keys: [URLResourceKey] = [.volumeNameKey, .volumeUUIDStringKey, .volumeTotalCapacityKey, .volumeAvailableCapacityKey, .volumeLocalizedFormatDescriptionKey,
                                      .volumeIsInternalKey, .volumeIsLocalKey, .volumeIsEjectableKey, .volumeIsRemovableKey, .volumeIsRootFileSystemKey]
        let session = DASessionCreate(nil)
        return (FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: keys, options: .skipHiddenVolumes) ?? []).compactMap { url in
            guard let values = try? url.resourceValues(forKeys: Set(keys)), values.volumeIsLocal == true, values.volumeIsRootFileSystem != true else { return nil }
            // SDカードスロットのように、内蔵の装置でも取り外せるものは含める
            guard values.volumeIsInternal != true || values.volumeIsEjectable == true || values.volumeIsRemovable == true else { return nil }
            let disk = description(url, session)
            guard includesDiskImages || disk[kDADiskDescriptionDeviceProtocolKey as String] as? String != "Virtual Interface" else { return nil }
            let name = values.volumeName ?? url.lastPathComponent
            let capacity = Int64(values.volumeTotalCapacity ?? 0)
            return Volume(id: values.volumeUUIDString ?? fallbackID(name: name, capacity: capacity), name: name, url: url, capacity: capacity,
                          free: Int64(values.volumeAvailableCapacity ?? 0), format: values.volumeLocalizedFormatDescription ?? "",
                          device: disk[kDADiskDescriptionDevicePathKey as String] as? String)
        }
    }

    static func fallbackID(name: String, capacity: Int64) -> String {
        "NAME-" + name.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) && $0.isASCII ? String($0) : String(format: "_%X", $0.value) }.joined().prefix(150) + "-\(capacity)"
    }

    private static func description(_ url: URL, _ session: DASession?) -> [String: Any] {
        guard let session, let disk = DADiskCreateFromVolumePath(nil, session, url as CFURL) else { return [:] }
        return DADiskCopyDescription(disk) as? [String: Any] ?? [:]
    }

    /// ドライブを取り出す。同じ装置のほかのボリュームが使われているときは、このボリュームだけを外す
    static func eject(_ volume: Volume, completion: @escaping @Sendable (_ remaining: [String], Error?) -> Void) {
        let siblings = external().filter { $0.id != volume.id && $0.device == volume.device }
        let whole = volume.device != nil && siblings.isEmpty
        FileManager.default.unmountVolume(at: volume.url, options: whole ? [.allPartitionsAndEjectDisk, .withoutUI] : [.withoutUI]) { completion(siblings.map(\.name), $0) }
    }
}
