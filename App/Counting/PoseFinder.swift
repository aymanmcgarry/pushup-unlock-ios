import Foundation
import Vision

/// Turns what Apple's body finder reports into the app's own points.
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
