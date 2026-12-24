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
    /// Why the newest repetition didn't count, and when. A repetition that counts clears it.
    private(set) var miss: Miss?
    private(set) var missedAt: TimeInterval = -.infinity

    enum Miss: Equatable { case tooShallow, notBackUp }

    private var reader: MoveReader
    private var isDown = false
    private var downSince: TimeInterval = 0
    private var lastCount: TimeInterval = -.infinity
    private var lastSeen: TimeInterval?
    private var lastTime: TimeInterval?
    private var held: TimeInterval = 0
    private var recent: [Double] = []
    /// The farthest point of a repetition that hasn't counted yet, and the nearest to rest since the bottom.
    private var deepest = 0.0
    private var highest = 1.0
    private var restingSince: TimeInterval?
    private var isReady = false

    static let lostAfter: TimeInterval = 2.5
    /// Nobody does a real repetition faster than this, so anything quicker is a camera wobble.
    static let shortestRepetition: TimeInterval = 0.45
    /// How long someone must hold still at the start before a miss is called, so getting into place isn't one.
    static let settling: TimeInterval = 0.5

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
            deepest = 0
            restingSince = nil
            isReady = false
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
            highest = 1
            deepest = 0
            restingSince = nil
        } else if isDown, position < 0.25 {
            isDown = false
            guard time - lastCount >= Self.shortestRepetition, time - downSince >= 0.1 else { return false }
            lastCount = time
            count += 1
            miss = nil
            deepest = 0
            return true
        }
        lookForAMiss(position, at: time)
        return false
    }

    /// Turned around well before the working end, or went down again well before the resting end.
    private mutating func lookForAMiss(_ position: Double, at time: TimeInterval) {
        if isDown {
            highest = position > 0.8 && highest > 0.6 ? 1 : min(highest, position)
            if position > 0.8, highest <= 0.6 {
                highest = 1
                report(.notBackUp, at: time)
            }
        } else if position < 0.25 {
            let since = restingSince ?? time
            restingSince = since
            if time - since >= Self.settling { isReady = true }
            if deepest > 0.35 { report(.tooShallow, at: time) }
            deepest = 0
        } else {
            restingSince = nil
            deepest = max(deepest, position)
        }
    }

    private mutating func report(_ reason: Miss, at time: TimeInterval) {
        guard isReady, time - max(lastCount, missedAt) >= Self.shortestRepetition else { return }
        miss = reason
        missedAt = time
    }
}
