import AppKit
import SwiftUI

struct Job: Identifiable {
    enum State: Equatable { case waiting, working, done(Converted), failed(String), cancelled }
    let id = UUID()
    let source: URL
    let quality: Int
    var state = State.waiting
}

@MainActor final class AppModel: ObservableObject {
    static let sharedKeys: Set<String> = ["quality"]
    static let defaultQuality = 65
    @Published private(set) var jobs: [Job] = []
    @Published private(set) var collecting = 0
    @Published private(set) var note: String?
    @Published var selection: UUID?
    private var running = 0
    private var generation = 0

    /// 同時に変換する枚数。1枚にも複数のスレッドを使う
    private let parallel = max(1, min(4, ProcessInfo.processInfo.activeProcessorCount / 3))

    var isBusy: Bool { collecting > 0 || running > 0 || jobs.contains { $0.state == .waiting } }
    var finishedCount: Int { jobs.filter { $0.state != .waiting && $0.state != .working }.count }
    var results: [Converted] { jobs.compactMap { if case .done(let result) = $0.state { return result } else { return nil } } }
    var failedCount: Int { jobs.filter { if case .failed = $0.state { return true } else { return false } }.count }

    func add(_ urls: [URL]) {
        let files = urls.filter(\.isFileURL)
        guard !files.isEmpty else { if !urls.isEmpty { note = L("note.notFile") }; return }
        note = nil
        collecting += 1
        let quality = min(95, max(30, UserDefaults.standard.integer(forKey: "quality"))), started = generation
        Task {
            let found = await Task.detached(priority: .userInitiated) { ImageFinder.collect(files) }.value
            collecting -= 1
            guard started == generation else { return }
            if found.images.isEmpty { note = L("note.noImages") } else if found.skipped > 0 { note = LF("note.skipped", found.skipped) }
            jobs += found.images.map { Job(source: $0, quality: quality) }
            pump()
        }
    }

    private func pump() {
        while running < parallel, let index = jobs.firstIndex(where: { $0.state == .waiting }) {
            jobs[index].state = .working
            running += 1
            let job = jobs[index], threads = max(2, ProcessInfo.processInfo.activeProcessorCount / parallel)
            Task {
                let state: Job.State = await Task.detached(priority: .userInitiated) {
                    autoreleasepool {
                        do { return .done(try AvifEncoder.convert(job.source, quality: job.quality, threads: threads)) }
                        catch { return .failed(error.localizedDescription) }
                    }
                }.value
                running -= 1
                if let index = jobs.firstIndex(where: { $0.id == job.id }) { jobs[index].state = state }
                pump()
            }
        }
    }

    /// 待っている分をやめる。変換中の画像は最後まで書き出す
    func cancel() {
        generation += 1
        for index in jobs.indices where jobs[index].state == .waiting { jobs[index].state = .cancelled }
    }
    func clear() { guard !isBusy else { return }; jobs = []; note = nil; selection = nil }

    func chooseFiles() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true; panel.allowsMultipleSelection = true
        panel.prompt = L("button.convert"); panel.message = L("panel.message")
        if panel.runModal() == .OK { add(panel.urls) }
    }

    /// 選んだ行、なければ変換したものすべて
    func reveal(_ id: UUID? = nil) {
        let target = id ?? selection
        if let job = jobs.first(where: { $0.id == target }) {
            if case .done(let result) = job.state { NSWorkspace.shared.activateFileViewerSelecting([result.output]) }
            else { NSWorkspace.shared.activateFileViewerSelecting([job.source]) }
        } else if !results.isEmpty { NSWorkspace.shared.activateFileViewerSelecting(results.map(\.output)) }
    }
}

func byteText(_ bytes: Int64) -> String { ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file) }
func changeText(_ before: Int64, _ after: Int64) -> String {
    guard before > 0 else { return "" }
    let percent = Int((Double(after - before) / Double(before) * 100).rounded())
    return percent > 0 ? "+\(percent)%" : percent == 0 ? "±0%" : "−\(-percent)%"
}
