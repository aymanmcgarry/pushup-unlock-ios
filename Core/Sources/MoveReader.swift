import Foundation

/// Reads one pose as a position in the move.
struct MoveReader {
    enum Reading: Equatable {
        /// The camera can't see enough of the body to tell.
        case hidden
        /// The body is doing something else, so a repetition that has begun no longer counts.
        case otherMove
        /// 0 is the resting end, 1 is the working end.
        case at(Double)
    }

    let move: Move
    /// The largest standing or straight-armed height seen lately, used as this person's own measure.
    private var tallest = 0.0
    private var restingHands: [Point] = []

    init(_ move: Move) { self.move = move }

    mutating func read(_ pose: Pose) -> Reading {
        let position: Double? = switch move {
        case .pushUps: pushUp(pose)
        case .squats: squat(pose)
        case .lunges: lunge(pose)
        case .jumpingJacks: jack(pose)
        case .sitUps: sitUp(pose)
        case .plank: plank(pose)
        }
        guard let position else { return .hidden }
        return position < 0 ? .otherMove : .at(position)
    }

    private func scale(_ value: Double, from start: Double, to end: Double) -> Double {
        max(0, min(1, (value - start) / (end - start)))
    }

    /// Elbows must bend, the shoulders must sink toward the hands, and the hands must stay where they are.
    /// The last two are what tell a push-up from someone waving or bending their arms, which reads as -1.
    private mutating func pushUp(_ pose: Pose) -> Double? {
        let elbows = [pose.angle(.leftShoulder, .leftElbow, .leftWrist), pose.angle(.rightShoulder, .rightElbow, .rightWrist)].compactMap { $0 }
        // Seen at an angle, the far arm looks straight, so the more bent one decides.
        guard let bend = elbows.min(), let shoulders = pose.center(.leftShoulder, .rightShoulder),
              let hands = pose.center(.leftWrist, .rightWrist) else { return nil }
        let height = shoulders.y - hands.y
        guard height > 0 else { return -1 }
        // A slow fade lets the measure follow someone who moves farther from the phone.
        tallest = max(height, tallest * 0.998)
        let seen = [pose[.leftWrist], pose[.rightWrist]].compactMap { $0 }
        if bend > 135, height > tallest * 0.85, seen.count >= restingHands.count { restingHands = seen }
        guard !restingHands.isEmpty, tallest > 0.03 else { return 0 }
        // Every hand in sight must be near a resting place. Apple's finder sometimes swaps left and right, or loses one.
        let moved = seen.compactMap { hand in restingHands.map(hand.distance(to:)).min() }.max() ?? 0
        guard moved < (tallest - height) * 0.5 + tallest * 0.12 else { return -1 }
        return min(scale(bend, from: 160, to: 100), scale(height / tallest, from: 0.95, to: 0.68))
    }

    private mutating func hipHeight(_ pose: Pose) -> Double? {
        guard let hips = pose.center(.leftHip, .rightHip), let feet = pose.center(.leftAnkle, .rightAnkle) else { return nil }
        let height = hips.y - feet.y
        tallest = max(height, tallest * 0.999)
        return tallest > 0.05 ? height / tallest : nil
    }

    private mutating func squat(_ pose: Pose) -> Double? {
        hipHeight(pose).map { scale($0, from: 0.95, to: 0.62) }
    }

    /// Like a squat, but one knee must end up clearly lower than the other.
    private mutating func lunge(_ pose: Pose) -> Double? {
        guard let height = hipHeight(pose), let left = pose[.leftKnee], let right = pose[.rightKnee] else { return nil }
        let split = abs(left.y - right.y) / tallest
        return min(scale(height, from: 0.95, to: 0.72), scale(split, from: 0.04, to: 0.16))
    }

    /// Hands over the head and feet apart, together.
    private func jack(_ pose: Pose) -> Double? {
        guard let shoulders = pose.center(.leftShoulder, .rightShoulder), let hands = pose.center(.leftWrist, .rightWrist),
              let hips = pose.center(.leftHip, .rightHip),
              let left = pose[.leftAnkle], let right = pose[.rightAnkle] else { return nil }
        let torso = shoulders.y - hips.y
        guard torso > 0.02 else { return nil }
        return min(scale((hands.y - shoulders.y) / torso, from: -0.6, to: 0.5), scale(abs(left.x - right.x) / torso, from: 0.45, to: 1.0))
    }

    /// The back's angle from the floor, seen from the side.
    private func sitUp(_ pose: Pose) -> Double? {
        guard let shoulders = pose.center(.leftShoulder, .rightShoulder), let hips = pose.center(.leftHip, .rightHip) else { return nil }
        let angle = atan2(shoulders.y - hips.y, abs(shoulders.x - hips.x)) * 180 / .pi
        return scale(angle, from: 15, to: 60)
    }

    /// 1 while the body is a straight line held up off the floor, seen from the side.
    private func plank(_ pose: Pose) -> Double? {
        guard let shoulders = pose.center(.leftShoulder, .rightShoulder), let hips = pose.center(.leftHip, .rightHip),
              let arms = pose.center(.leftElbow, .rightElbow) ?? pose.center(.leftWrist, .rightWrist),
              let legs = pose.center(.leftAnkle, .rightAnkle) ?? pose.center(.leftKnee, .rightKnee) else { return nil }
        let length = shoulders.distance(to: legs)
        guard length > 0.05 else { return nil }
        let isFlat = abs(shoulders.y - legs.y) < length * 0.5
        // How far the hips are from the straight line between shoulders and legs.
        let sag = abs((legs.x - shoulders.x) * (shoulders.y - hips.y) - (shoulders.x - hips.x) * (legs.y - shoulders.y)) / length
        let isHeldUp = shoulders.y - arms.y > length * 0.1
        return isFlat && isHeldUp && sag < length * 0.14 ? 1 : 0
    }
}
