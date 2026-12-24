import AVFoundation
import Vision

/// Watches through the front camera and finds the body in each picture. Pictures are thrown away at once.
@MainActor
final class PoseCamera: NSObject, PoseSource {
    var onPose: ((Pose) -> Void)?
    var preview: AVCaptureSession? { session }

    private let session = AVCaptureSession()
    private var errors: NSObjectProtocol?
    private let queue = DispatchQueue(label: "camera")
    private lazy var watcher = BodyWatcher { [weak self] pose in
        DispatchQueue.main.async { MainActor.assumeIsolated { self?.onPose?(pose) } }
    }

    static var isRefused: Bool { [.denied, .restricted].contains(AVCaptureDevice.authorizationStatus(for: .video)) }

    func start() async -> Bool {
        guard await AVCaptureDevice.requestAccess(for: .video) else { return false }
        let session = session, watcher = watcher, queue = queue
        // After a phone call the camera comes back by itself. After an error it has to be started again.
        errors = NotificationCenter.default.addObserver(forName: AVCaptureSession.runtimeErrorNotification, object: session, queue: nil) { _ in
            queue.asyncAfter(deadline: .now() + 1) { [weak session] in if let session, !session.isRunning { session.startRunning() } }
        }
        return await withCheckedContinuation { done in
            queue.async {
                let isReady = !session.inputs.isEmpty || Self.connect(session, to: watcher, on: queue)
                if isReady { session.startRunning() }
                done.resume(returning: isReady)
            }
        }
    }

    func stop() {
        if let errors { NotificationCenter.default.removeObserver(errors) }
        errors = nil
        let session = session
        queue.async { session.stopRunning() }
    }

    nonisolated private static func connect(_ session: AVCaptureSession, to watcher: BodyWatcher, on queue: DispatchQueue) -> Bool {
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: camera) else { return false }
        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(watcher, queue: queue)
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.sessionPreset = .hd1280x720
        guard session.canAddInput(input), session.canAddOutput(output) else { return false }
        session.addInput(input)
        session.addOutput(output)
        if let connection = output.connection(with: .video), connection.isVideoRotationAngleSupported(90) { connection.videoRotationAngle = 90 }
        return true
    }
}

/// Runs Apple's on-device body finder on the camera's own queue.
private final class BodyWatcher: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    private let request = VNDetectHumanBodyPoseRequest()
    private let report: @Sendable (Pose) -> Void

    /// Fifteen pictures a second are plenty to count with, and keep the phone cooler. The counter is also tested with eight.
    private static let pause = 1 / 16.0
    private var last = -Double.infinity

    init(report: @escaping @Sendable (Pose) -> Void) { self.report = report }

    func captureOutput(_ output: AVCaptureOutput, didOutput buffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let picture = CMSampleBufferGetImageBuffer(buffer) else { return }
        let time = CMSampleBufferGetPresentationTimeStamp(buffer).seconds
        guard time - last >= Self.pause || time < last else { return }
        last = time
        try? VNImageRequestHandler(cvPixelBuffer: picture, orientation: .up).perform([request])
        let shape = Double(CVPixelBufferGetWidth(picture)) / Double(CVPixelBufferGetHeight(picture))
        report(PoseFinder.pose(in: request.results ?? [], shape: shape, time: time))
    }
}
