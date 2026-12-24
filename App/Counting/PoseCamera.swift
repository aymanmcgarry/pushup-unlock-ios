import AVFoundation
import Vision

/// Watches through the front camera and finds the body in each picture. Pictures are thrown away at once.
@MainActor
final class PoseCamera: NSObject, PoseSource {
    var onPose: ((Pose) -> Void)?
    var preview: AVCaptureSession? { session }

    private let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "camera")
    private lazy var watcher = BodyWatcher { [weak self] pose in
        DispatchQueue.main.async { MainActor.assumeIsolated { self?.onPose?(pose) } }
    }

    static var isRefused: Bool { [.denied, .restricted].contains(AVCaptureDevice.authorizationStatus(for: .video)) }

    func start() async -> Bool {
        guard await AVCaptureDevice.requestAccess(for: .video) else { return false }
        let session = session, watcher = watcher, queue = queue
        return await withCheckedContinuation { done in
            queue.async {
                let isReady = !session.inputs.isEmpty || Self.connect(session, to: watcher, on: queue)
                if isReady { session.startRunning() }
                done.resume(returning: isReady)
            }
        }
    }

    func stop() {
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

    init(report: @escaping @Sendable (Pose) -> Void) { self.report = report }

    func captureOutput(_ output: AVCaptureOutput, didOutput buffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let picture = CMSampleBufferGetImageBuffer(buffer) else { return }
        try? VNImageRequestHandler(cvPixelBuffer: picture, orientation: .up).perform([request])
        let shape = Double(CVPixelBufferGetWidth(picture)) / Double(CVPixelBufferGetHeight(picture))
        let time = CMSampleBufferGetPresentationTimeStamp(buffer).seconds
        report(PoseFinder.pose(in: request.results ?? [], shape: shape, time: time))
    }
}

enum PoseFinder {
    private static let names: [(VNHumanBodyPoseObservation.JointName, Joint)] = [
        (.nose, .nose), (.neck, .neck), (.leftShoulder, .leftShoulder), (.rightShoulder, .rightShoulder),
        (.leftElbow, .leftElbow), (.rightElbow, .rightElbow), (.leftWrist, .leftWrist), (.rightWrist, .rightWrist),
        (.leftHip, .leftHip), (.rightHip, .rightHip), (.leftKnee, .leftKnee), (.rightKnee, .rightKnee),
        (.leftAnkle, .leftAnkle), (.rightAnkle, .rightAnkle),
    ]

    /// Uses the largest person in view. `shape` is the picture's width divided by its height.
    static func pose(in people: [VNHumanBodyPoseObservation], shape: Double, time: TimeInterval) -> Pose {
        let poses = people.map { person -> Pose in
            let points = (try? person.recognizedPoints(.all)) ?? [:]
            var joints: [Joint: Point] = [:]
            for (name, joint) in names {
                if let point = points[name], point.confidence > 0.25 { joints[joint] = Point(x: point.location.x * shape, y: point.location.y) }
            }
            return Pose(time: time, joints: joints)
        }
        return poses.max { size($0) < size($1) } ?? Pose(time: time, joints: [:])
    }

    private static func size(_ pose: Pose) -> Double {
        let xs = pose.joints.values.map(\.x), ys = pose.joints.values.map(\.y)
        guard let left = xs.min(), let right = xs.max(), let low = ys.min(), let high = ys.max() else { return 0 }
        return (right - left) + (high - low)
    }
}
