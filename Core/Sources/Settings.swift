import Foundation

/// The person's choices. Only the app writes these; the add-ons read them.
struct Settings: Codable, Equatable {
    static let setSizes = [5, 10, 15, 20]

    /// Minutes earned by one set, which is also the number of push-ups in it.
    var setSize = 10
    var move = Move.pushUps
    var isSetUp = false
    var isPaused = false
    var warnsAtOneMinute = false
    var countsWithoutCamera = false
    var readsAloud = true
    var wasAskedToRate = false
    /// True once the paid screen has been seen, by itself or after tapping something locked.
    var hasSeenPrice = false
    /// How many apps, categories and sites are locked.
    var lockedCount = 0
    /// False when a whole category is locked, because then the number of apps isn't known.
    var countsApps = true
    /// When the apps lock. Around the clock unless someone chooses set times.
    var hours = LockHours()

    /// The program that chooses the move, and how far each one has come. Progress is never thrown away.
    var programID: String?
    var runs: [String: ProgramRun] = [:]

    /// The program being followed, until its last session is done.
    var program: Program? {
        guard !countsWithoutCamera, let program = Program.with(id: programID), !run(of: program).isComplete(in: program) else { return nil }
        return program
    }
    func run(of program: Program) -> ProgramRun { runs[program.id] ?? ProgramRun() }

    /// Without the camera only push-ups can be counted, by touch.
    func move(on day: String) -> Move {
        if countsWithoutCamera { return .pushUps }
        guard let program else { return move }
        return run(of: program).session(on: day, in: program).move
    }
    /// The one answer to "should the apps be locked right now?", for the app and its add-ons.
    func shouldLock(bank: TimeBank, at now: Date, calendar: Calendar = .current) -> Bool {
        isSetUp && !isPaused && !bank.isRunning && hours.isLocking(at: now, calendar: calendar)
    }

    var moveInUse: Move { move(on: Day.key(.now)) }
    var amount: Int { moveInUse.amount(forMinutes: setSize) }

    func headline(isLocked: Bool) -> String {
        guard countsApps, lockedCount > 0 else { return isLocked ? String(localized: "Your apps are locked") : String(localized: "Your apps are open") }
        if lockedCount == 1 { return isLocked ? String(localized: "Your 1 app is locked") : String(localized: "Your 1 app is open") }
        return isLocked ? String(localized: "Your \(lockedCount) apps are locked") : String(localized: "Your \(lockedCount) apps are open")
    }
}

extension Settings {
    init(from decoder: Decoder) throws {
        let saved = try decoder.container(keyedBy: CodingKeys.self), start = Settings()
        setSize = saved.piece(.setSize, or: start.setSize)
        move = saved.piece(.move, or: start.move)
        isSetUp = saved.piece(.isSetUp, or: start.isSetUp)
        isPaused = saved.piece(.isPaused, or: start.isPaused)
        warnsAtOneMinute = saved.piece(.warnsAtOneMinute, or: start.warnsAtOneMinute)
        countsWithoutCamera = saved.piece(.countsWithoutCamera, or: start.countsWithoutCamera)
        readsAloud = saved.piece(.readsAloud, or: start.readsAloud)
        wasAskedToRate = saved.piece(.wasAskedToRate, or: start.wasAskedToRate)
        hasSeenPrice = saved.piece(.hasSeenPrice, or: start.hasSeenPrice)
        lockedCount = saved.piece(.lockedCount, or: start.lockedCount)
        countsApps = saved.piece(.countsApps, or: start.countsApps)
        hours = saved.piece(.hours, or: start.hours)
        programID = saved.piece(.programID, or: start.programID)
        runs = saved.piece(.runs, or: start.runs)
    }
}

/// The words on the lock, which Apple draws. Both the lock and its buttons read this, so they always agree.
struct LockFace: Equatable {
    enum Second: Equatable { case skip, close }
    var title: String, text: String, button: String, second: Second

    var secondButton: String { second == .skip ? String(localized: "Skip once today") : String(localized: "Close") }

    init(settings: Settings, bank: TimeBank, now: Date, calendar: Calendar = .current) {
        let move = settings.move(on: Day.key(now, calendar: calendar)), amount = move.amount(forMinutes: settings.setSize)
        button = move.call(amount)
        if let ranOut = bank.ranOutAt, now.timeIntervalSince(ranOut) < 120 {
            title = String(localized: "Time’s up")
            text = String(localized: "\(button) for\n\(settings.setSize) more minutes.")
            second = .close
        } else {
            title = String(localized: "This app is locked")
            text = String(localized: "\(button) to open it\nfor \(settings.setSize) minutes.")
            second = bank.canSkip(on: Day.key(now, calendar: calendar)) ? .skip : .close
        }
    }
}
