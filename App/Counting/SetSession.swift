import AVFoundation
import Observation
import UIKit

/// One set from start to finish: watches or feels each repetition, counts aloud, and says when it's done.
@MainActor
@Observable
final class SetSession {
    enum Mode { case starting, camera, touch }

    private(set) var counter: SetCounter
    private(set) var mode: Mode = .starting
    private(set) var hasSeenSomeone = false
    private(set) var isLost = false
    /// Why the newest repetition didn't count. Shown for a few seconds.
    private(set) var miss: SetCounter.Miss?
    /// These switch to push-ups if the camera can't be used, because only push-ups can be counted by touch.
    private(set) var move: Move
    private(set) var goal: Int

    var preview: AVCaptureSession? { eyes?.preview }

    @ObservationIgnored private var eyes: PoseSource?
    @ObservationIgnored private let voice: Voice?
    @ObservationIgnored private let onCount: (Move, Int) -> Void
    @ObservationIgnored private let onDone: (Move, Int) -> Void
    @ObservationIgnored private let pushUpGoal: Int
    @ObservationIgnored private var startedAt: TimeInterval?
    @ObservationIgnored private var hasEnded = false

    /// Long enough to read from the floor.
    private static let missIsShown: TimeInterval = 4
    /// Time to walk back from the phone before being told it can't see anyone.
    private static let timeToGetReady: TimeInterval = 12

    init(move: Move, goal: Int, pushUpGoal: Int, eyes: PoseSource?, readsAloud: Bool, startingAt count: Int = 0, onCount: @escaping (Move, Int) -> Void = { _, _ in }, onDone: @escaping (Move, Int) -> Void) {
        self.move = move
        self.goal = goal
        self.pushUpGoal = pushUpGoal
        self.eyes = eyes
        self.onCount = onCount
        self.onDone = onDone
        voice = readsAloud ? Voice() : nil
        counter = SetCounter(move: move, goal: goal, startingAt: count)
    }

    var left: Int { goal - counter.count }

    func start() async {
        UIApplication.shared.isIdleTimerDisabled = true
        guard let eyes else { return countByTouch() }
        eyes.onPose = { [weak self] in self?.see($0) }
        if await eyes.start() { mode = .camera } else { countByTouch() }
        if hasEnded { eyes.stop() }
    }

    private func countByTouch() {
        if move != .pushUps {
            move = .pushUps
            goal = pushUpGoal
            counter = SetCounter(move: .pushUps, goal: pushUpGoal)
        }
        mode = .touch
    }

    func end() {
        hasEnded = true
        eyes?.stop()
        eyes?.onPose = nil
        voice?.stop()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    func touch() {
        guard mode == .touch, counter.touch(at: ProcessInfo.processInfo.systemUptime) else { return }
        counted()
    }

    private func see(_ pose: Pose) {
        guard !hasEnded else { return }
        let start = startedAt ?? pose.time
        startedAt = start
        let didCount = counter.see(pose)
        if !hasSeenSomeone, counter.hasSeenSomeone {
            hasSeenSomeone = true
            voice?.say(String(localized: "Ready"))
        }
        let lost = counter.isLost && (hasSeenSomeone || pose.time - start > Self.timeToGetReady)
        if lost != isLost {
            isLost = lost
            if lost { voice?.say(move.lostTitle) }
        }
        let isNew = counter.missedAt == pose.time
        let shown = isLost || pose.time - counter.missedAt > Self.missIsShown ? nil : counter.miss
        if shown != miss { miss = shown }
        if isNew, let miss { voice?.say(move.fix(miss)) }
        if didCount { counted() }
    }

    private func counted() {
        onCount(move, counter.count)
        // Every second of a plank would be a lot of talking.
        if !move.isHeld || counter.count % 10 == 0 || left <= 5 { voice?.say("\(counter.count)") }
        guard counter.isDone else { return }
        Task {
            try? await Task.sleep(for: .seconds(0.9))
            guard !hasEnded else { return }
            end()
            onDone(move, goal)
        }
    }
}

/// Says the count out loud, over any music that is playing.
/// Works on its own thread: on a new phone the first voice can take a long time to load, and counting must not wait for it.
final class Voice: @unchecked Sendable {
    /// One for all sets, so that the end of one never silences the start of the next.
    private static let thread = DispatchQueue(label: "voice", qos: .userInitiated)
    // Only touched on that thread.
    private lazy var speaker = AVSpeechSynthesizer()
    private lazy var voice = Bundle.main.preferredLocalizations.first.flatMap(Self.voice)
    private var interruptions: NSObjectProtocol?

    init() {
        // A phone call or Siri takes the sound away. Ask for it back afterwards.
        interruptions = NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: nil) { note in
            guard note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.ended.rawValue else { return }
            Self.thread.async { try? AVAudioSession.sharedInstance().setActive(true) }
        }
        Self.thread.async { [self] in
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .voicePrompt, options: [.mixWithOthers, .duckOthers])
            try? AVAudioSession.sharedInstance().setActive(true)
            _ = (speaker, voice)
        }
    }

    /// Apple's Arabic voice is for the whole Arab world, "ar-001".
    static func voice(for language: String) -> AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice(language: language == "ar" ? "ar-001" : language)
    }

    func say(_ words: String) {
        Self.thread.async { [self] in
            speaker.stopSpeaking(at: .immediate)
            let line = AVSpeechUtterance(string: words)
            line.voice = voice
            speaker.speak(line)
        }
    }

    func stop() {
        if let interruptions { NotificationCenter.default.removeObserver(interruptions) }
        interruptions = nil
        Self.thread.async { [self] in
            speaker.stopSpeaking(at: .immediate)
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }
}
