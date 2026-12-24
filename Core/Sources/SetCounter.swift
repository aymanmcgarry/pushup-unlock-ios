import Foundation

/// Counts one set. Feed it poses in order; it says how far along the person is.
struct SetCounter {
    let move: Move
    let goal: Int
    /// Repetitions done, or whole seconds held.
    private(set) var count = 0
    /// True once the body has been out of sight for a while. The count is kept.
    private(set) var isLost = false
    private(set) var hasSeenSomeone = false

    private var reader: MoveReader
    private var isDown = false
    private var downSince: TimeInterval = 0
    private var lastCount: TimeInterval = -.infinity
    private var lastSeen: TimeInterval?
    private var lastTime: TimeInterval?
    private var held: TimeInterval = 0
    private var recent: [Double] = []

    static let lostAfter: TimeInterval = 2.5
    /// Nobody does a real repetition faster than this, so anything quicker is a camera wobble.
    static let shortestRepetition: TimeInterval = 0.45

    init(move: Move, goal: Int, startingAt count: Int = 0) {
        self.move = move
        self.goal = goal
        self.count = count
        held = TimeInterval(count)
        reader = MoveReader(move)
    }

    var isDone: Bool { count >= goal }

    /// Returns true when the count went up.
    @discardableResult
    mutating func see(_ pose: Pose) -> Bool {
        guard !isDone else { return false }
        defer { lastTime = pose.time }
        let reading = reader.read(pose)
        guard reading != .hidden else {
            isLost = pose.time - (lastSeen ?? firstLook(pose.time)) > Self.lostAfter
            return false
        }
        lastSeen = pose.time
        isLost = false
        hasSeenSomeone = true
        guard case .at(let position) = reading else {
            isDown = false
            recent = []
            return false
        }
        return move.isHeld ? hold(position, at: pose.time) : repetition(position, at: pose.time)
    }

    /// One touch of the screen, for counting without the camera.
    @discardableResult
    mutating func touch(at time: TimeInterval) -> Bool {
        guard !isDone, time - lastCount >= Self.shortestRepetition else { return false }
        lastCount = time
        count += 1
        return true
    }

    private mutating func firstLook(_ time: TimeInterval) -> TimeInterval {
        lastSeen = time
        return time
    }

    /// Time comes from the clock on each picture, so a slow or warm phone that sends fewer of them still counts right.
    private mutating func hold(_ position: Double, at time: TimeInterval) -> Bool {
        if position > 0.5, let lastTime, time - lastTime < 1 { held += time - lastTime }
        guard Int(held) > count else { return false }
        count = min(goal, Int(held))
        return true
    }

    /// Down past the working end, then back up near the resting end. The gap between the two stops double counts.
    private mutating func repetition(_ raw: Double, at time: TimeInterval) -> Bool {
        recent = (recent + [raw]).suffix(3)
        let position = recent.sorted()[recent.count / 2]
        if !isDown, position > 0.8 {
            isDown = true
            downSince = time
        } else if isDown, position < 0.25 {
            isDown = false
            guard time - lastCount >= Self.shortestRepetition, time - downSince >= 0.1 else { return false }
            lastCount = time
            count += 1
            return true
        }
        return false
    }
}
