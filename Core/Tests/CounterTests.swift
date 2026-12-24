import XCTest
@testable import PalmsDownCore

/// Bodies drawn from numbers, so the counting rules can be checked without a camera.
private enum Body {
    /// Seen from the front, hands on the floor. `depth` 0 is straight arms, 1 is the bottom.
    static func pushUp(_ depth: Double, at time: TimeInterval, noise: () -> Double = { 0 }, scale: Double = 1, handsMove: Double = 0) -> Pose {
        let shoulder = (0.30 - 0.15 * depth) * scale, out = 0.10 * scale
        let elbow = Point(x: out + 0.11 * depth * scale, y: shoulder * 0.5 + 0.02 * depth * scale)
        func put(_ side: Double, _ x: Double, _ y: Double) -> Point { Point(x: 0.3 + side * x + noise(), y: 0.1 + y + noise()) }
        let lift = handsMove * depth
        return Pose(time: time, joints: [
            .leftShoulder: put(-1, out, shoulder), .rightShoulder: put(1, out, shoulder),
            .leftElbow: put(-1, elbow.x, elbow.y), .rightElbow: put(1, elbow.x, elbow.y),
            .leftWrist: put(-1, out, lift), .rightWrist: put(1, out, lift),
        ])
    }

    static func standing(hip: Double, kneeSplit: Double = 0, at time: TimeInterval) -> Pose {
        Pose(time: time, joints: [
            .leftHip: Point(x: 0.27, y: 0.1 + hip), .rightHip: Point(x: 0.33, y: 0.1 + hip),
            .leftKnee: Point(x: 0.27, y: 0.1 + hip * 0.5 + kneeSplit), .rightKnee: Point(x: 0.33, y: 0.1 + hip * 0.5 - kneeSplit),
            .leftAnkle: Point(x: 0.27, y: 0.1), .rightAnkle: Point(x: 0.33, y: 0.1),
        ])
    }
}

final class CounterTests: XCTestCase {
    private let fps = 15.0

    /// Runs smooth repetitions through a counter.
    private func run(_ counter: inout SetCounter, times: Int, seconds: Double = 1.6, from start: Double = 0, depth: Double = 1, pose: (Double, Double) -> Pose) -> Double {
        var time = start
        for _ in 0..<8 { counter.see(pose(0, time)); time += 1 / fps }
        for _ in 0..<times {
            for step in 0..<Int(seconds * fps) {
                counter.see(pose(depth * (1 - cos(2 * .pi * Double(step) / (seconds * fps))) / 2, time))
                time += 1 / fps
            }
        }
        for _ in 0..<8 { counter.see(pose(0, time)); time += 1 / fps }
        return time
    }

    func testTenPushUpsCountTen() {
        for seconds in [0.8, 1.6, 4.0] {
            var counter = SetCounter(move: .pushUps, goal: 20)
            _ = run(&counter, times: 10, seconds: seconds) { Body.pushUp($0, at: $1) }
            XCTAssertEqual(counter.count, 10, "at \(seconds) seconds each")
        }
    }

    func testPushUpsCountWithAShakyCamera() {
        var seed: UInt64 = 7
        func noise() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return (Double(seed >> 40) / Double(1 << 24) - 0.5) * 0.012
        }
        var counter = SetCounter(move: .pushUps, goal: 60)
        _ = run(&counter, times: 40) { Body.pushUp($0, at: $1, noise: noise) }
        XCTAssertEqual(counter.count, 40)
    }

    func testFarAwayPersonStillCounts() {
        var counter = SetCounter(move: .pushUps, goal: 20)
        _ = run(&counter, times: 10) { Body.pushUp($0, at: $1, scale: 0.45) }
        XCTAssertEqual(counter.count, 10)
    }

    func testHalfPushUpsDoNotCount() {
        var counter = SetCounter(move: .pushUps, goal: 20)
        _ = run(&counter, times: 10, depth: 0.45) { Body.pushUp($0, at: $1) }
        XCTAssertEqual(counter.count, 0)
    }

    /// The one thing people complain about most in apps like this: a push-up that wasn't counted, and no reason given.
    func testAMissSaysWhy() {
        var shallow = SetCounter(move: .pushUps, goal: 20)
        var time = run(&shallow, times: 2, depth: 0.6) { Body.pushUp($0, at: $1) }
        XCTAssertEqual(shallow.count, 0)
        XCTAssertEqual(shallow.miss, .tooShallow)
        time = run(&shallow, times: 1, from: time) { Body.pushUp($0, at: $1) }
        XCTAssertEqual(shallow.count, 1)
        XCTAssertNil(shallow.miss, "a push-up that counts clears the advice")

        var bouncing = SetCounter(move: .pushUps, goal: 20)
        time = run(&bouncing, times: 1, from: 0) { Body.pushUp($0, at: $1) }
        for step in 0..<40 { // down, then up and down again without straightening the arms
            bouncing.see(Body.pushUp(step < 8 ? Double(step) / 7 : 0.75 + 0.25 * cos(2 * .pi * Double(step - 8) / 16), at: time)); time += 1 / fps
        }
        XCTAssertEqual(bouncing.count, 1)
        XCTAssertEqual(bouncing.miss, .notBackUp)

        var squats = SetCounter(move: .squats, goal: 20)
        _ = run(&squats, times: 3, depth: 0.6) { Body.standing(hip: 0.4 - 0.18 * $0, at: $1) }
        XCTAssertEqual([squats.count, squats.miss == .tooShallow ? 1 : 0], [0, 1])
    }

    func testGoodPushUpsAreNeverCalledMisses() {
        var seed: UInt64 = 7
        func noise() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return (Double(seed >> 40) / Double(1 << 24) - 0.5) * 0.012
        }
        for seconds in [0.8, 1.6, 4.0] {
            var counter = SetCounter(move: .pushUps, goal: 60)
            _ = run(&counter, times: 40, seconds: seconds) { Body.pushUp($0, at: $1, noise: noise) }
            XCTAssertEqual(counter.missedAt, -.infinity, "at \(seconds) seconds each")
        }
    }

    func testBendingTheArmsWhileStandingDoesNotCount() {
        var counter = SetCounter(move: .pushUps, goal: 20)
        // Shoulders stay put and the hands come up.
        _ = run(&counter, times: 10) { depth, time in
            var pose = Body.pushUp(0, at: time)
            for side in [Joint.leftWrist, .rightWrist] { pose.joints[side]!.y += 0.2 * depth }
            for (elbow, way) in [(Joint.leftElbow, -1.0), (.rightElbow, 1.0)] { pose.joints[elbow]!.x += way * 0.1 * depth }
            return pose
        }
        XCTAssertEqual(counter.count, 0)
    }

    func testRestingAtTheBottomCountsOnce() {
        var counter = SetCounter(move: .pushUps, goal: 20)
        var time = 0.0
        for depth in [0.0, 0, 0, 0.5, 1] + Array(repeating: 1.0, count: 90) + [0.6, 0.3, 0, 0, 0, 0] {
            counter.see(Body.pushUp(depth, at: time)); time += 1 / fps
        }
        XCTAssertEqual(counter.count, 1)
    }

    func testLosingSightKeepsTheCount() {
        var counter = SetCounter(move: .pushUps, goal: 10)
        var time = run(&counter, times: 4) { Body.pushUp($0, at: $1) }
        for _ in 0..<60 { counter.see(Pose(time: time, joints: [:])); time += 1 / fps }
        XCTAssertTrue(counter.isLost)
        XCTAssertEqual(counter.count, 4)
        _ = run(&counter, times: 6, from: time) { Body.pushUp($0, at: $1) }
        XCTAssertFalse(counter.isLost)
        XCTAssertTrue(counter.isDone)
    }

    func testEmptyRoomIsNoticed() {
        var counter = SetCounter(move: .pushUps, goal: 10)
        for frame in 0..<60 { counter.see(Pose(time: 1000 + Double(frame) / fps, joints: [:])) }
        XCTAssertTrue(counter.isLost)
        XCTAssertFalse(counter.hasSeenSomeone)
    }

    func testCountStopsAtTheGoal() {
        var counter = SetCounter(move: .pushUps, goal: 3)
        _ = run(&counter, times: 6) { Body.pushUp($0, at: $1) }
        XCTAssertEqual(counter.count, 3)
    }

    func testSquatsAndLungesAreToldApart() {
        func squat(_ depth: Double, _ time: Double) -> Pose { Body.standing(hip: 0.4 - 0.18 * depth, at: time) }
        func lunge(_ depth: Double, _ time: Double) -> Pose { Body.standing(hip: 0.4 - 0.14 * depth, kneeSplit: 0.05 * depth, at: time) }
        var squats = SetCounter(move: .squats, goal: 20), lunges = SetCounter(move: .lunges, goal: 20), wrong = SetCounter(move: .lunges, goal: 20)
        _ = run(&squats, times: 10, pose: squat)
        _ = run(&lunges, times: 10, pose: lunge)
        _ = run(&wrong, times: 10, pose: squat)
        XCTAssertEqual([squats.count, lunges.count, wrong.count], [10, 10, 0])
    }

    func testJumpingJacksNeedArmsAndLegs() {
        func jack(_ arms: Double, _ legs: Double, _ time: Double) -> Pose {
            Pose(time: time, joints: [
                .leftShoulder: Point(x: 0.26, y: 0.7), .rightShoulder: Point(x: 0.34, y: 0.7),
                .leftHip: Point(x: 0.27, y: 0.45), .rightHip: Point(x: 0.33, y: 0.45),
                .leftWrist: Point(x: 0.24, y: 0.45 + 0.45 * arms), .rightWrist: Point(x: 0.36, y: 0.45 + 0.45 * arms),
                .leftAnkle: Point(x: 0.28 - 0.14 * legs, y: 0.05), .rightAnkle: Point(x: 0.32 + 0.14 * legs, y: 0.05),
            ])
        }
        var real = SetCounter(move: .jumpingJacks, goal: 30), armsOnly = SetCounter(move: .jumpingJacks, goal: 30)
        _ = run(&real, times: 20, seconds: 0.9) { jack($0, $0, $1) }
        _ = run(&armsOnly, times: 20, seconds: 0.9) { jack($0, 0, $1) }
        XCTAssertEqual([real.count, armsOnly.count], [20, 0])
    }

    func testSitUps() {
        var counter = SetCounter(move: .sitUps, goal: 20)
        _ = run(&counter, times: 10, seconds: 2.5) { depth, time in
            let angle = depth * 75 * .pi / 180
            let shoulder = Point(x: 0.4 - 0.25 * cos(angle), y: 0.1 + 0.25 * sin(angle)), hip = Point(x: 0.4, y: 0.1)
            return Pose(time: time, joints: [.leftShoulder: shoulder, .leftHip: hip])
        }
        XCTAssertEqual(counter.count, 10)
    }

    func testPlankCountsOnlyTheSecondsHeld() {
        func plank(hips: Double, _ time: Double) -> Pose {
            Pose(time: time, joints: [
                .leftShoulder: Point(x: 0.1, y: 0.24), .leftElbow: Point(x: 0.1, y: 0.1),
                .leftHip: Point(x: 0.35, y: hips), .leftAnkle: Point(x: 0.65, y: 0.12),
            ])
        }
        var counter = SetCounter(move: .plank, goal: 40)
        var time = 0.0
        for frame in 0..<Int(20 * fps) { counter.see(plank(hips: frame < Int(10 * fps) ? 0.19 : 0.05, time)); time += 1 / fps }
        XCTAssertEqual(counter.count, 9, accuracy: 1)
    }

    /// A warm phone or Low Power Mode sends fewer pictures, with gaps. The seconds held must still match a clock.
    func testPlankFollowsTheClockOnASlowPhone() {
        for gaps in [[0.125], [0.3], [0.1, 0.1, 0.8]] {
            var counter = SetCounter(move: .plank, goal: 60), time = 0.0, frame = 0
            while time < 30 {
                counter.see(Pose(time: time, joints: [
                    .leftShoulder: Point(x: 0.1, y: 0.24), .leftElbow: Point(x: 0.1, y: 0.1), .leftHip: Point(x: 0.35, y: 0.19), .leftAnkle: Point(x: 0.65, y: 0.12),
                ]))
                time += gaps[frame % gaps.count]; frame += 1
            }
            XCTAssertEqual(counter.count, 29, accuracy: 1, "\(gaps)")
        }
    }

    func testASetGoesOnWhereItWasLeft() {
        var counter = SetCounter(move: .pushUps, goal: 10, startingAt: 7)
        _ = run(&counter, times: 3) { Body.pushUp($0, at: $1) }
        XCTAssertTrue(counter.isDone)
        let half = HalfSet(move: .pushUps, count: 7, at: Date(timeIntervalSince1970: 1000))
        func start(_ move: Move, _ goal: Int, after seconds: Double) -> Int { half.start(for: move, goal: goal, now: half.at.addingTimeInterval(seconds)) }
        XCTAssertEqual([start(.pushUps, 10, after: 60), start(.pushUps, 5, after: 60), start(.squats, 10, after: 60), start(.pushUps, 10, after: 601), start(.pushUps, 10, after: -60)], [7, 4, 0, 0, 0])
    }

    func testTouchingTooFastCountsOnce() {
        var counter = SetCounter(move: .pushUps, goal: 10)
        XCTAssertTrue(counter.touch(at: 1))
        XCTAssertFalse(counter.touch(at: 1.1))
        XCTAssertTrue(counter.touch(at: 2))
        XCTAssertEqual(counter.count, 2)
    }

    /// Bodies as Apple's finder really saw them in tools/bodies, with its mistakes. Written by tools/replay.swift.
    func testCountsWhatAppleSawFromEveryAngle() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../tools/seen-poses.json")
        let views = try JSONDecoder().decode([String: [Pose]].self, from: Data(contentsOf: file))
        XCTAssertEqual(views.count, 8)
        for (view, poses) in views {
            for fps in [15.0, 8.0] { // a warm phone or Low Power Mode sends fewer pictures
                var counter = SetCounter(move: .pushUps, goal: 60), time = 0.0
                func see(_ index: Int) { var pose = poses[index]; pose.time = time; counter.see(pose); time += 1 / fps }
                for _ in 0..<8 { see(0) }
                for _ in 0..<10 { for index in Array(poses.indices) + poses.indices.dropFirst().dropLast().reversed() { see(index) } }
                for _ in 0..<8 { see(0) }
                XCTAssertEqual(counter.count, 10, "\(view) at \(fps) pictures a second")
                XCTAssertEqual(counter.missedAt, -.infinity, "\(view) at \(fps) called a good push-up a miss")
            }
        }
    }

    func testLiftingOneHandCountsNothing() {
        var counter = SetCounter(move: .pushUps, goal: 20)
        _ = run(&counter, times: 10) { depth, time in
            var pose = Body.pushUp(0, at: time)
            pose.joints[.leftWrist]!.y += 0.25 * depth
            pose.joints[.leftElbow]!.x -= 0.1 * depth
            return pose
        }
        XCTAssertEqual(counter.count, 0)
    }
}
