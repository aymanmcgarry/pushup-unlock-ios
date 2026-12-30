#if DEBUG
import AVFoundation
import SwiftUI

/// Stand-ins for the camera and Screen Time, which don't work in a simulator. Test builds only.
/// `-pretend` starts fresh, `-pretend -demo 13` opens one of the 33 designed screens with sample numbers.
/// 34 is for a test: a finished program without the plan.
@MainActor
enum Pretend {
    static func model() -> AppModel? {
        let words = ProcessInfo.processInfo.arguments
        guard words.contains("-pretend") else { return nil }
        let name = "pretend"
        UserDefaults().removePersistentDomain(forName: name)
        let store = SharedStore(UserDefaults(suiteName: name)!)
        let demo = words.firstIndex(of: "-demo").flatMap { words.indices.contains($0 + 1) ? Int(words[$0 + 1]) : nil }
        if let demo { fill(store, for: demo) }
        var questions = Questions.phone
        questions.isCameraNew = { false } // the stand-in camera needs no permission
        let model = AppModel(store: store, screenTime: PretendScreenTime(isAllowed: ![nil, 23, 27, 31].contains(demo)), isPretend: true, questions: questions) {
            PretendCamera(stopsAt: [4: 2, 11: 7, 22: 4, 28: 2][demo ?? 0], getsLost: demo == 22, goesHalfway: demo == 28)
        }
        if let demo { open(demo, in: model) }
        return model
    }

    /// For the tests: Apple's plan page never comes, or iOS says that it can't show it.
    static func planPage() async throws {
        let words = ProcessInfo.processInfo.arguments
        if words.contains("-planPageNeverComes") { try await Task.sleep(for: .seconds(600)) }
        if words.contains("-planPageFails") { throw CancellationError() }
    }

    private static func fill(_ store: SharedStore, for demo: Int) {
        guard demo > 7 else { return }
        store.settings = {
            var settings = Settings()
            settings.isSetUp = demo > 8
            settings.lockedCount = 6
            settings.hasSeenPrice = demo != 26
            settings.countsWithoutCamera = demo == 21
            if demo == 29 { settings.hours.isOn = true }
            if demo == 30 {
                let hour = Calendar.current.component(.hour, from: .now)
                settings.hours = LockHours(isOn: true, days: Set(1...7), start: (hour + 2) % 24 * 60, end: (hour + 10) % 24 * 60)
            }
            if demo == 18 { settings.move = .squats }
            if demo == 34, let program = Program.all.first {
                var run = ProgramRun()
                for (day, session) in program.sessions.enumerated() { for _ in 0..<session.sets { run.addSet(on: "day \(day)", in: program) } }
                settings.runs[program.id] = run
            }
            if demo == 24 || demo == 25, let program = Program.all.first {
                var run = ProgramRun()
                for back in (1...9).reversed() { for _ in 0..<2 { run.addSet(on: Day.key(.now.addingTimeInterval(Double(-back) * 86_400)), in: program) } }
                settings.runs[program.id] = run
                settings.programID = program.id
            }
            return settings
        }()
        var bank = TimeBank()
        let now = Date.now
        if demo == 15 { bank.skip(on: Day.key(now), now: now) }
        if [12, 13, 26, 30].contains(demo) {
            bank.add(minutes: 10, now: now.addingTimeInterval(-600))
            if demo != 12 { _ = bank.timerReached(minute: 2, round: bank.round, now: now) }
        }
        store.bank = bank
        var history = History()
        for (back, minutes) in [10, 55, 30, 40, 10, 35, 20].enumerated() {
            history.add(.pushUps, amount: minutes, minutes: minutes, on: Day.key(now.addingTimeInterval(Double(-back) * 86_400)))
        }
        store.history = history
    }

    private static func open(_ demo: Int, in model: AppModel) {
        switch demo {
        case 1: model.stage = .opening
        case 2: model.stage = .placing
        case 4: model.stage = .counting(.test)
        case 5: model.stage = .counterWorks
        case 8: model.stage = .setSize
        case 11, 21, 22, 28: model.stage = .counting(.earn)
        case 12: model.stage = .done
        case 16, 17, 18: model.page = .moves
        case 24, 25, 34: model.page = .programs
        case 19: model.page = .week
        case 20: model.page = .settings
        case 29: model.page = .hours
        case 23: model.stage = .refused
        case 31: model.stage = .explaining(.screenTime)
        case 32: model.stage = .explaining(.camera(.earn))
        case 33: model.stage = .explaining(.notifications)
        default: break
        }
    }
}

private final class PretendScreenTime: ScreenTime {
    private(set) var isAllowed: Bool
    var isNew: Bool { !isAllowed }
    init(isAllowed: Bool) { self.isAllowed = isAllowed }
    func ask() async -> Bool { isAllowed = true; return true }
    func refreshLocks() {}
    func startTimer() throws {}
    let isTimerRunning = true
    func startHours() throws {}
    let areHoursRunning = true
}

/// Plays a body doing push-ups, one every 0.9 seconds.
@MainActor
private final class PretendCamera: PoseSource {
    var onPose: ((Pose) -> Void)?
    let preview: AVCaptureSession? = nil
    private let stopsAt: Int?, getsLost: Bool, goesHalfway: Bool
    private var playing: Task<Void, Never>?

    init(stopsAt: Int?, getsLost: Bool, goesHalfway: Bool) { self.stopsAt = stopsAt; self.getsLost = getsLost; self.goesHalfway = goesHalfway }

    func start() async -> Bool {
        playing = Task { [weak self] in
            var frame = 0
            while !Task.isCancelled, let self {
                self.onPose?(self.pose(at: Double(frame) / 20))
                frame += 1
                try? await Task.sleep(for: .milliseconds(50))
            }
        }
        return true
    }

    func stop() { playing?.cancel() }

    private func pose(at time: Double) -> Pose {
        let moving = time - 0.5, length = 0.9
        let isOver = stopsAt.map { moving > Double($0) * length } ?? false
        if isOver, getsLost { return Pose(time: time, joints: [:]) }
        let depth = moving < 0 || isOver && !goesHalfway ? 0 : (isOver ? 0.6 : 1) * (1 - cos(2 * .pi * moving / length)) / 2
        let shoulder = 0.30 - 0.15 * depth, elbow = 0.10 + 0.11 * depth
        func put(_ x: Double, _ y: Double) -> Point { Point(x: 0.3 + x, y: 0.1 + y) }
        return Pose(time: time, joints: [
            .leftShoulder: put(-0.1, shoulder), .rightShoulder: put(0.1, shoulder),
            .leftElbow: put(-elbow, shoulder * 0.5), .rightElbow: put(elbow, shoulder * 0.5),
            .leftWrist: put(-0.1, 0), .rightWrist: put(0.1, 0),
        ])
    }
}

/// Six made-up app icons for pictures of the app.
struct SampleIcons: View {
    private let icons: [(String, Color)] = [
        ("play.fill", Color(white: 0.07)), ("heart.fill", Color(red: 0.88, green: 0.19, blue: 0.42)), ("bubble.left.fill", Color(red: 0.10, green: 0.71, blue: 0.35)),
        ("gamecontroller.fill", Color(red: 0.36, green: 0.29, blue: 1)), ("newspaper.fill", Color(red: 0.84, green: 0.09, blue: 0.16)), ("bag.fill", Color(red: 1, green: 0.58, blue: 0)),
    ]

    var body: some View {
        ForEach(icons, id: \.0) { icon, color in
            Image(systemName: icon).font(.system(size: 20)).foregroundStyle(.white).frame(width: 44, height: 44)
                .background(color, in: .rect(cornerRadius: 11)).overlay { RoundedRectangle(cornerRadius: 11).stroke(Style.edge.opacity(0.6)) }
        }
    }
}
#endif
