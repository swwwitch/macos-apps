import Foundation

/// RFC 4180 with a UTF-8 BOM for spreadsheet applications. Neutralize formula cells.
enum FontReport {
    static func cell(_ value: String) -> String {
        let first = value.trimmingCharacters(in: .whitespacesAndNewlines).first
        let safe = first.map { "=+-@".contains($0) } == true ? "'" + value : value
        return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
    static func csv(files: [FontFile], notes: [String: FontUsageNote] = [:], missing: [String] = []) -> String {
        var rows = [["Family", "Style", "PostScript", "Font revision", "File path", "Source", "Purchase", "Source URL", "License URL", "Terms version", "Checked date", "Usage notes", "Review status"]]
        let date = DateFormatter()
        date.locale = Locale(identifier: "en_US_POSIX")
        date.dateFormat = "yyyy-MM-dd"
        for file in files {
            let note = notes[file.id.uuidString] ?? FontUsageNote()
            let faces = file.faces.isEmpty
                ? [FontFace(postScriptName: "", family: file.fileName, style: "", fullName: file.fileName)] : file.faces
            for face in faces {
                rows.append([face.displayFamily, face.displayStyle, face.postScriptName,
                             file.fontRevision.map { String($0) } ?? "", file.path,
                             note.source, note.purchase, note.sourceURL, note.licenseURL, note.termsVersion,
                             note.checkedAt.map { date.string(from: $0) } ?? "", note.usage,
                             note.checkedAt == nil ? "Unverified" : "User recorded; permission not guaranteed"])
            }
        }
        for name in missing { rows.append([name] + Array(repeating: "", count: 11) + ["Missing from library; unverified"]) }
        return "\u{feff}" + rows.map { $0.map(cell).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }
}
