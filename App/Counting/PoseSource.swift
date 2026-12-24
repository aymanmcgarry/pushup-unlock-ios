import AVFoundation

/// Something that watches a person and reports their pose many times a second.
@MainActor
protocol PoseSource: AnyObject {
    var onPose: ((Pose) -> Void)? { get set }
    /// The picture to show behind the count, if there is one.
    var preview: AVCaptureSession? { get }
    /// Returns false when the camera can't be used.
    func start() async -> Bool
    func stop()
}
