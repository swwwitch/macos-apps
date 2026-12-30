import Foundation

/// 画面の録画・共有が始まった／終わったことを受け取る。
/// ScreenFlow などの CGDisplayStream は NSWindow.sharingType = .none を無視するので、録画中は表示そのものを消すために使う。
/// 公開 API がないため SkyLight を実行時に探す。見つからなければ何もしない（sharingType だけが効く）
@MainActor enum CaptureWatch {
    private static let library = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_LAZY)
    private typealias Present = @convention(c) () -> Bool
    private typealias Callback = @convention(c) (UInt32, UnsafeMutableRawPointer?, UInt32, UnsafeMutableRawPointer?) -> Void
    private typealias Register = @convention(c) (Callback, UInt32, UnsafeMutableRawPointer?) -> Int32
    private static let present = dlsym(library, "SLSIsScreenWatcherPresent").map { unsafeBitCast($0, to: Present.self) }
    private static var onChange: [() -> Void] = []

    static var isRecording: Bool { present?() ?? false }

    static func start(_ change: @escaping () -> Void) {
        let isFirst = onChange.isEmpty
        onChange.append(change)
        guard isFirst, present != nil, let symbol = dlsym(library, "SLSRegisterNotifyProc") else { return }
        let register = unsafeBitCast(symbol, to: Register.self)
        for event: UInt32 in [1502, 1503] {   // 録画の開始・終了
            _ = register({ _, _, _, _ in DispatchQueue.main.async { MainActor.assumeIsolated { for change in CaptureWatch.onChange { change() } } } }, event, nil)
        }
    }
}
