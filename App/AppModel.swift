import AVFoundation
import FamilyControls
import Observation
import SwiftUI
import UserNotifications

/// Why a set is being done, which decides what happens when it is finished.
enum SetPurpose { case test, earn, changeApps, changeHours, pause }

/// What Apple asks permission for. Our own words come first, once, and lead straight to Apple's question.
enum Permission: Equatable { case screenTime, camera(SetPurpose), notifications }

/// Apple's camera and notification questions. Tests use stand-ins.
@MainActor
struct Questions {
    var isCameraNew: @MainActor () -> Bool
    var areNotificationsNew: @MainActor () async -> Bool
    var askForNotifications: @MainActor () async -> Bool

    static let phone = Questions(
        isCameraNew: { AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined },
        areNotificationsNew: { await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .notDetermined },
        askForNotifications: { (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false })
}

/// What is happening in the app, and the only place that changes it.
@MainActor
@Observable
final class AppModel {
    enum Stage: Equatable { case opening, placing, counting(SetPurpose), counterWorks, setSize, home, done, refused, explaining(Permission) }
    enum Page: String, Identifiable { case moves, programs, week, settings, hours, price; var id: String { rawValue } }

    var stage: Stage
    var page: Page?
    var isPicking = false
    var picked: FamilyActivitySelection
    var alert: String?

    private(set) var settings: Settings
    private(set) var bank: TimeBank
    private(set) var history: History
    private(set) var isAllowed: Bool
    /// False outside the chosen lock hours, when every app is open anyway.
    private(set) var isLockTime: Bool
    /// When the clock next locks or opens the apps. Nothing when they lock around the clock.
    private(set) var nextChange: Date?
    /// The new lock hours, while the set that pays for them is being done.
    @ObservationIgnored private var wantedHours: LockHours?
    /// What the last set finished in a program, for the screen after it.
    private(set) var lastSession: String?
    /// The phone refused to start the timer, so the apps stay locked until it works.
    var timerFailed: Bool { isLockTime && bank.isOpen && bank.needsTimer }

    @ObservationIgnored let screenTime: ScreenTime
    @ObservationIgnored let makeEyes: () -> PoseSource
    @ObservationIgnored private let questions: Questions
    @ObservationIgnored private let store: SharedStore
    /// True while the phone's Screen Time is a stand-in, so sample apps are shown.
    @ObservationIgnored let isPretend: Bool

    init(store: SharedStore, screenTime: ScreenTime, isPretend: Bool = false, questions: Questions = .phone, makeEyes: @escaping () -> PoseSource) {
        self.store = store
        self.screenTime = screenTime
        self.isPretend = isPretend
        self.makeEyes = makeEyes
        self.questions = questions
        settings = store.settings
        bank = store.bank
        history = store.history
        isLockTime = store.settings.hours.isLocking(at: .now)
        nextChange = store.settings.hours.nextChange(after: .now)
        picked = store.selection
        isAllowed = screenTime.isAllowed
        // Someone who left after choosing apps goes on from there.
        stage = store.settings.isSetUp ? .home : store.settings.lockedCount > 0 ? .setSize : .opening
    }

    static func start() -> AppModel {
        #if DEBUG
        if let pretend = Pretend.model() { return pretend }
        #endif
        return AppModel(store: .main, screenTime: PhoneScreenTime()) { PoseCamera() }
    }

    var hasLocks: Bool { isAllowed && settings.lockedCount > 0 }
    /// Apps were chosen, but Screen Time access was taken away in iPhone Settings, so nothing locks.
    var lostAccess: Bool { !isAllowed && settings.isSetUp && settings.lockedCount > 0 }
    var isLocked: Bool { hasLocks && !settings.isPaused && isLockTime && !bank.isRunning }
    /// Locks are on, but not at this time of day.
    var isOffHours: Bool { hasLocks && !settings.isPaused && !isLockTime }

    func change(_ edit: (inout Settings) -> Void) {
        edit(&settings)
        store.settings = settings
        screenTime.refreshLocks()
    }

    // MARK: Coming back to the app

    /// The add-ons may have used minutes, or the lock's button may have been tapped, while the app was away.
    func returned(now: Date = .now) {
        bank = store.bank
        isAllowed = screenTime.isAllowed
        if stage == .refused, isAllowed {
            settings.lockedCount == 0 ? openPicker() : (stage = .home)
        }
        checkHours(now: now)
        guard let asked = store.askedForSet else { return }
        store.askedForSet = nil
        guard now.timeIntervalSince(asked) < 120, settings.isSetUp, stage == .home || stage == .done else { return }
        page = nil
        startSet(.earn)
    }

    /// Shows the paid screen by itself once ever: on a visit after the first minutes were earned and used.
    /// Never before that, never on the way from a lock, and never between a set and the opened apps.
    func showPriceOnce(canBuy: Bool) {
        guard canBuy, !settings.hasSeenPrice, page == nil, alert == nil, !isPicking, stage == .home || stage == .done, !bank.isSkip,
              bank.used > 0 || bank.ranOutAt != nil, history.days.values.contains(where: { $0.minutes > 0 }) else { return }
        page = .price
    }

    func sawPrice() { if !settings.hasSeenPrice { change { $0.hasSeenPrice = true } } }

    /// The phone may only report the permission a moment after the app opens.
    func permissionChanged() {
        let wasAllowed = isAllowed
        isAllowed = screenTime.isAllowed
        if isAllowed, !wasAllowed { screenTime.refreshLocks() }
        checkHours()
    }

    /// Brings everything in line with the time of day, also when the phone forgot to wake the add-on.
    func checkHours(now: Date = .now) {
        isLockTime = settings.hours.isLocking(at: now)
        nextChange = settings.hours.nextChange(after: now)
        guard hasLocks else { return }
        if settings.hours.isOn {
            if !screenTime.areHoursRunning { try? screenTime.startHours() }
            if !isLockTime, screenTime.isTimerRunning { try? screenTime.startTimer() } // stops it, and the minutes wait
            screenTime.refreshLocks()
        }
        reviveTimer()
    }

    /// Taking access away also stops the timer. Without this the apps would stay open for good once access is back.
    private func reviveTimer() {
        guard hasLocks, isLockTime, bank.isRunning, !screenTime.isTimerRunning else { return }
        bank.restartTimer(now: .now)
        saveBankAndStartTimer()
    }

    /// Asks for Screen Time access again. The chosen apps and the minutes are still there.
    func askAgain() async {
        isAllowed = await screenTime.ask()
        guard isAllowed else { return stage = .refused }
        stage = .home
        screenTime.refreshLocks()
        checkHours()
    }

    // MARK: Setting up

    /// `isExplained` when the screen before this one already said what Apple is about to ask.
    func chooseApps(isExplained: Bool = false) async {
        guard isExplained || !screenTime.isNew else { return stage = .explaining(.screenTime) }
        isAllowed = await screenTime.ask()
        isAllowed ? openPicker() : (stage = .refused)
    }

    /// The one button under our explanation. Apple's question comes next, whatever it was about.
    func goOn(to permission: Permission) async {
        switch permission {
        case .screenTime: await chooseApps(isExplained: true)
        case .camera(let purpose): stage = .counting(purpose)
        case .notifications:
            await askToWarn()
            stage = .home
            page = .settings
        }
    }

    func openPicker() {
        guard !isPretend else { return finishedPicking(count: 6, countsApps: true) }
        picked = store.selection
        isPicking = true
    }

    func finishedPicking() {
        let single = picked.applicationTokens.count
        guard single <= Locks.mostSingleApps else {
            alert = String(localized: "Apple lets an app lock up to \(Locks.mostSingleApps) apps picked one by one. Tick whole groups instead to lock more.")
            picked = store.selection
            return
        }
        store.selection = picked
        finishedPicking(count: single + picked.categoryTokens.count + picked.webDomainTokens.count,
                        countsApps: picked.categoryTokens.isEmpty && picked.webDomainTokens.isEmpty)
    }

    private func finishedPicking(count: Int, countsApps: Bool) {
        let isFirstTime = !settings.isSetUp || settings.lockedCount == 0
        change { $0.lockedCount = count; $0.countsApps = countsApps }
        checkHours()
        // The timer watches particular apps, so it has to learn about the new ones.
        if bank.isOpen { bank.restartTimer(now: .now); saveBankAndStartTimer() }
        guard count > 0 else { return }
        stage = isFirstTime ? .setSize : .home
    }

    func lockApps() {
        change { $0.isSetUp = true; $0.isPaused = false }
        checkHours()
        stage = .home
    }

    /// Screen Time was refused. Sets still count, but nothing is locked.
    func useWithoutLocks() {
        change { $0.isSetUp = true }
        stage = .home
    }

    // MARK: Sets

    func startSet(_ purpose: SetPurpose) {
        page = nil
        // The first test set comes from a screen that explains the camera.
        let isCameraNew = purpose != .test && !settings.countsWithoutCamera && questions.isCameraNew()
        stage = isCameraNew ? .explaining(.camera(purpose)) : .counting(purpose)
    }

    /// Changing the apps or the hours, or pausing, costs one set, so a weak moment isn't enough. It's free when nothing is locked.
    func startGuarded(_ purpose: SetPurpose) {
        if hasLocks, !settings.isPaused { startSet(purpose) } else { page = nil; finishGuarded(purpose) }
    }

    private func finishGuarded(_ purpose: SetPurpose) {
        stage = .home
        if purpose == .pause { change { $0.isPaused = true } }
        if purpose == .changeHours, let wantedHours { use(wantedHours) }
        if purpose == .changeApps {
            if isAllowed { openPicker() } else { Task { await chooseApps() } }
        }
    }

    /// Going back to locks around the clock is free, because it only makes them stronger.
    func costsASet(_ hours: LockHours) -> Bool { hasLocks && !settings.isPaused && hours.isOn }

    func chooseHours(_ hours: LockHours) {
        wantedHours = hours
        guard costsASet(hours) else {
            page = nil
            return finishGuarded(.changeHours)
        }
        startSet(.changeHours)
    }

    /// If the phone won't watch the clock, the old hours stay, so the apps are never left open by mistake.
    private func use(_ hours: LockHours) {
        let before = settings.hours
        wantedHours = nil
        change { $0.hours = hours }
        do { if hasLocks { try screenTime.startHours() } } catch {
            change { $0.hours = before }
            try? screenTime.startHours()
            alert = String(localized: "Your iPhone couldn’t set the new hours, so nothing changed. Try again in a moment.")
        }
        checkHours()
    }

    /// Where the set begins: at 0, or where it was left a few minutes ago.
    func start(for purpose: SetPurpose, move: Move, goal: Int, now: Date = .now) -> Int {
        purpose == .test ? 0 : store.halfSet?.start(for: move, goal: goal, now: now) ?? 0
    }

    /// Saved after every repetition, so a phone call or a closed app loses nothing.
    func counted(_ purpose: SetPurpose, move: Move, count: Int, now: Date = .now) {
        if purpose != .test { store.halfSet = HalfSet(move: move, count: count, at: now) }
    }

    func leaveSet(_ purpose: SetPurpose) { stage = purpose == .test ? .placing : .home }

    func finishSet(_ purpose: SetPurpose, move: Move, amount: Int, now: Date = .now) {
        guard purpose != .test else { return stage = .counterWorks }
        store.halfSet = nil
        let earned = purpose == .earn ? settings.setSize : 0
        let today = Day.key(now)
        history.add(move, amount: amount, minutes: earned, on: today)
        store.history = history
        lastSession = nil
        guard purpose == .earn else { return finishGuarded(purpose) }
        if let program = settings.program, settings.move(on: today) == move {
            change { $0.runs[program.id, default: ProgramRun()].addSet(on: today, in: program) }
            let run = settings.run(of: program), (index, sets) = run.position(on: today, in: program)
            if run.isComplete(in: program) { lastSession = String(localized: "\(program.name) is finished.") }
            else if sets == program.sessions[index].sets { lastSession = String(localized: "Day \(index + 1) of \(program.sessions.count) is done.") }
        }
        if hasLocks, !settings.isPaused {
            bank = store.bank
            bank.add(minutes: earned, now: now)
            saveBankAndStartTimer()
        }
        stage = .done
    }

    private func saveBankAndStartTimer() {
        store.bank = bank
        do {
            try screenTime.startTimer()
            bank.needsTimer = false
        } catch {
            bank.needsTimer = true
            alert = String(localized: "Your iPhone couldn’t start the timer, so the apps are still locked. Your minutes are saved. Tap “Open my apps” to try again.")
        }
        store.bank = bank
        screenTime.refreshLocks()
    }

    /// For when the timer didn't start the first time.
    func retryTimer() { saveBankAndStartTimer() }

    /// Apple's own rating question, once, after a set on the fifth day of use. Apple decides whether it really shows.
    func shouldAskToRate() -> Bool {
        guard !settings.wasAskedToRate, history.days.count >= 5 else { return false }
        change { $0.wasAskedToRate = true }
        return !isPretend
    }

    // MARK: Paid moves

    /// Choosing a move by hand stops the program. Its progress stays.
    func choose(_ move: Move) { change { $0.move = move; $0.programID = nil } }

    func follow(_ program: Program) {
        change {
            $0.programID = program.id
            if $0.run(of: program).isComplete(in: program) { $0.runs[program.id] = nil }
        }
    }

    /// When the plan ends, push-ups open the apps again, so nobody gets stuck. Program progress waits.
    func ownershipChanged(isPaid: Bool) { if !isPaid, !settings.move.isFree || settings.programID != nil { choose(.pushUps) } }

    /// "Day 5 of 28: squats, 1 of 2 sets"
    func programLine(now: Date = .now) -> String? {
        guard let program = settings.program else { return nil }
        let (index, sets) = settings.run(of: program).position(on: Day.key(now), in: program), session = program.sessions[index]
        let day = index + 1, days = program.sessions.count, move = session.move.titleInside, done = min(sets, session.sets)
        return session.sets == 1 ? String(localized: "Day \(day) of \(days): \(move), \(done) of 1 set") : String(localized: "Day \(day) of \(days): \(move), \(done) of \(session.sets) sets")
    }

    // MARK: Settings

    /// Minutes that are ready to use, the locked apps and the plan all stay.
    func deleteHistory() {
        history = History()
        store.history = history
        store.halfSet = nil
        change { $0.runs = [:]; $0.programID = nil }
    }

    func setWarning(_ isOn: Bool) async {
        guard isOn else { return change { $0.warnsAtOneMinute = false } }
        guard await !questions.areNotificationsNew() else {
            page = nil
            return stage = .explaining(.notifications)
        }
        await askToWarn()
    }

    private func askToWarn() async {
        let isAllowed = await questions.askForNotifications()
        change { $0.warnsAtOneMinute = isAllowed }
        if !isAllowed { alert = String(localized: "Notifications are turned off for \(AppInfo.name). You can turn them on in iPhone Settings.") }
    }
}
