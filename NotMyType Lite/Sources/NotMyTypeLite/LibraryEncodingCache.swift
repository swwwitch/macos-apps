import Foundation

/// Reuse the large immutable files payload for ratings, favorites and set edits.
/// Writes remain synchronous and atomic: no pending save can be lost on quit or sharing changes.
struct LibraryEncodingCache {
    private var files: [FontFile]?
    private var encodedFiles = Data()

    mutating func encode(_ library: LibraryData) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        if files != library.files {
            let portable = library.files.map { file in
                var copy = file
                copy.path = PortablePath.encode(file.path)
                return copy
            }
            let bytes = try encoder.encode(portable)
            files = library.files
            encodedFiles = bytes
        }
        var header = library
        header.files = []
        let bytes = try encoder.encode(header.mapPaths { PortablePath.encode($0) })
        var object = try JSONSerialization.jsonObject(with: bytes) as! [String: Any]
        object.removeValue(forKey: "files")
        let remainder = try JSONSerialization.data(withJSONObject: object, options: [.sortedKeys])
        var result = Data("{\"files\":".utf8)
        result.append(encodedFiles)
        if remainder.count > 2 { result.append(Data(",".utf8)); result.append(remainder.dropFirst().dropLast()) }
        result.append(Data("}".utf8))
        return result
    }
}
