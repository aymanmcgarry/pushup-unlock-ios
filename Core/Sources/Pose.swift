import Foundation

enum Joint: String, Codable, CaseIterable {
    case nose, neck
    case leftShoulder, rightShoulder, leftElbow, rightElbow, leftWrist, rightWrist
    case leftHip, rightHip, leftKnee, rightKnee, leftAnkle, rightAnkle
}

/// A point in units of the picture's height, with y pointing up, so distances mean the same in every direction.
struct Point: Codable, Equatable {
    var x: Double, y: Double

    func distance(to other: Point) -> Double { hypot(x - other.x, y - other.y) }
    static func middle(_ a: Point, _ b: Point) -> Point { Point(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2) }
}

/// Where the camera saw the body at one moment. Joints it was unsure about are left out.
struct Pose: Codable {
    var time: TimeInterval
    var joints: [Joint: Point]

    subscript(joint: Joint) -> Point? { joints[joint] }

    /// The middle of a left and right joint, or the one side that can be seen.
    func center(_ left: Joint, _ right: Joint) -> Point? {
        switch (self[left], self[right]) {
        case let (a?, b?): .middle(a, b)
        case let (a?, nil): a
        case let (nil, b?): b
        default: nil
        }
    }

    /// The angle in degrees at `middle`, 180 when the limb is straight.
    func angle(_ from: Joint, _ middle: Joint, _ to: Joint) -> Double? {
        guard let a = self[from], let b = self[middle], let c = self[to] else { return nil }
        let first = Point(x: a.x - b.x, y: a.y - b.y), second = Point(x: c.x - b.x, y: c.y - b.y)
        let lengths = hypot(first.x, first.y) * hypot(second.x, second.y)
        guard lengths > 0.000_1 else { return nil }
        return acos(max(-1, min(1, (first.x * second.x + first.y * second.y) / lengths))) * 180 / .pi
    }
}
