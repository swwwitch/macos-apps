@preconcurrency import AVFoundation
import SwiftUI
import UIKit

/// 長い辺を1600ピクセルにそろえた JPEG。描き直すので、撮影場所などの情報は残らない
enum PhotoFile {
    static func jpeg(_ data: Data) -> Data? {
        OutfitPhoto.load(data, 1600).flatMap { UIImage(cgImage: $0).jpegData(compressionQuality: 0.8) }
    }
}

@MainActor final class CameraModel: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    enum State { case starting, ready, denied, unavailable }
    @Published private(set) var state = State.starting
    @Published private(set) var count: Int?
    @Published var shot: Data?
    @Published private(set) var failed = false
    @Published private(set) var usesFront = UserDefaults.standard.object(forKey: "cameraFront") as? Bool ?? true
    /// 秒。0 はすぐに撮る
    @Published var delay = { [0, 3, 10].contains($0) ? $0 : 10 }(UserDefaults.standard.object(forKey: "cameraDelay") as? Int ?? 10) { didSet { UserDefaults.standard.set(delay, forKey: "cameraDelay") } }
    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "camera")
    private var counting: Task<Void, Never>?
    private var isTaking = false

    func start() async {
        guard !OutfitStore.demo else { state = .ready; return }
        guard await AVCaptureDevice.requestAccess(for: .video) else { state = .denied; return }
        configure()
    }
    private func configure() {
        let front = usesFront, session = session, output = output
        queue.async {
            session.beginConfiguration()
            session.sessionPreset = .photo
            session.inputs.forEach(session.removeInput)
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: front ? .front : .back)
            let input = device.flatMap { try? AVCaptureDeviceInput(device: $0) }
            if let input, session.canAddInput(input) { session.addInput(input) }
            if session.outputs.isEmpty, session.canAddOutput(output) { session.addOutput(output) }
            if let connection = output.connection(with: .video), connection.isVideoRotationAngleSupported(90) { connection.videoRotationAngle = 90 }
            session.commitConfiguration()
            let works = input != nil && !session.outputs.isEmpty
            if works, !session.isRunning { session.startRunning() }
            DispatchQueue.main.async { self.state = works ? .ready : .unavailable }
        }
    }
    func stop() { cancel(); let session = session; queue.async { if session.isRunning { session.stopRunning() } } }
    func flip() { cancel(); usesFront.toggle(); UserDefaults.standard.set(usesFront, forKey: "cameraFront"); state = .starting; configure() }

    func shutter() {
        if counting != nil { cancel(); return }
        guard state == .ready, !isTaking else { return }
        failed = false
        counting = Task {
            for left in stride(from: delay, to: 0, by: -1) {
                count = left
                // 離れていてもわかるように、1秒ごとに音を出す。残り3秒は高い音
                AudioServicesPlaySystemSound(left <= 3 ? 1113 : 1103)
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
            }
            count = nil; counting = nil; take()
        }
    }
    func cancel() { counting?.cancel(); counting = nil; count = nil }
    private func take() {
        guard output.connection(with: .video)?.isActive == true else { failed = true; return }
        isTaking = true
        output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
    }
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let jpeg = error == nil ? photo.fileDataRepresentation().flatMap(PhotoFile.jpeg) : nil
        DispatchQueue.main.async { self.isTaking = false; self.shot = jpeg; self.failed = jpeg == nil }
    }
}

/// 立てかけて1人で撮れる撮影画面
struct CameraView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @StateObject private var camera = CameraModel()
    let use: (Data) -> Void

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let shot = camera.shot, let image = UIImage(data: shot) { review(image, shot) } else { live }
        }
        .preferredColorScheme(.dark).statusBarHidden()
        .task { await camera.start() }
        // 立てかけて待つ間に、画面が消えないようにする
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false; camera.stop() }
        .onChange(of: phase) { _, phase in if phase != .active { camera.cancel() } }
    }
    private var live: some View {
        VStack(spacing: 0) {
            HStack {
                Button(L("new.cancel")) { dismiss() }
                Spacer()
                Picker(L("phone.timer"), selection: $camera.delay) { Text(L("phone.timerOff")).tag(0); Text(LF("phone.seconds", 3)).tag(3); Text(LF("phone.seconds", 10)).tag(10) }.pickerStyle(.segmented).frame(width: 190).disabled(camera.count != nil)
            }.padding(16)
            ZStack {
                switch camera.state {
                case .ready, .starting:
                    CameraPreview(session: camera.session)
                    BodyGuide()
                    if let count = camera.count { Text("\(count)").font(.system(size: 180, weight: .bold, design: .rounded)).monospacedDigit().foregroundStyle(.white).shadow(color: .black.opacity(0.6), radius: 12).accessibilityAddTraits(.updatesFrequently) }
                case .denied: notice("phone.cameraDenied")
                case .unavailable: notice("phone.cameraUnavailable")
                }
            }.aspectRatio(3 / 4, contentMode: .fit).clipped()
            Text(L(camera.failed ? "phone.captureFailed" : "phone.guide")).font(.subheadline).foregroundStyle(camera.failed ? .orange : .white.opacity(0.85)).multilineTextAlignment(.center).padding(16)
            Spacer(minLength: 0)
            ZStack {
                Button { camera.shutter() } label: {
                    ZStack {
                        Circle().strokeBorder(.white, lineWidth: 4).frame(width: 76, height: 76)
                        if camera.count == nil { Circle().fill(Color.mustard).frame(width: 62, height: 62) } else { RoundedRectangle(cornerRadius: 6).fill(.red).frame(width: 30, height: 30) }
                    }
                }.disabled(camera.state != .ready).accessibilityLabel(L(camera.count == nil ? "phone.shutter" : "phone.stopTimer"))
                HStack { Spacer(); Button { camera.flip() } label: { Image(systemName: "arrow.triangle.2.circlepath.camera").font(.title2).frame(width: 52, height: 52).background(.white.opacity(0.15), in: Circle()) }.disabled(camera.state == .denied).accessibilityLabel(L("phone.flip")) }.padding(.trailing, 32)
            }.padding(.bottom, 24)
        }.foregroundStyle(.white)
    }
    private func notice(_ key: String) -> some View {
        VStack(spacing: 16) { Text(L(key)).multilineTextAlignment(.center); if camera.state == .denied { Button(L("phone.openSettings")) { openAppSettings() }.buttonStyle(.borderedProminent) } }.padding(32).frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    private func review(_ image: UIImage, _ data: Data) -> some View {
        VStack(spacing: 24) {
            Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: .infinity).accessibilityLabel(L("phone.shotPreview"))
            HStack(spacing: 16) {
                Button { camera.shot = nil } label: { Text(L("phone.retake")).frame(maxWidth: .infinity) }.buttonStyle(.bordered).tint(.white)
                Button { use(data); dismiss() } label: { Text(L("phone.use")).bold().frame(maxWidth: .infinity) }.buttonStyle(.borderedProminent).tint(.mustard).foregroundStyle(.black)
            }.controlSize(.large).padding(.horizontal, 24).padding(.bottom, 24)
        }
    }
}

/// 頭から足までが収まる枠
struct BodyGuide: View {
    var body: some View {
        GeometryReader { area in
            let height = area.size.height * 0.9, width = min(area.size.width * 0.62, height * 0.5)
            ZStack {
                RoundedRectangle(cornerRadius: 24).strokeBorder(.white.opacity(0.9), style: StrokeStyle(lineWidth: 2, dash: [10, 8])).frame(width: width, height: height)
                Image(systemName: "figure.stand").resizable().scaledToFit().foregroundStyle(.white.opacity(0.18)).frame(height: height * 0.94)
            }.shadow(color: .black.opacity(0.5), radius: 2).frame(width: area.size.width, height: area.size.height)
        }.allowsHitTesting(false).accessibilityHidden(true)
    }
}

private struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    final class Preview: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var preview: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
        override func layoutSubviews() {
            super.layoutSubviews()
            if let connection = preview.connection, connection.isVideoRotationAngleSupported(90) { connection.videoRotationAngle = 90 }
        }
    }
    func makeUIView(context: Context) -> Preview { let view = Preview(); view.preview.session = session; view.preview.videoGravity = .resizeAspectFill; return view }
    func updateUIView(_ view: Preview, context: Context) { view.setNeedsLayout() }
}
