import AVFoundation
import StoreKit
import StoreKitTest
import XCTest
@testable import PalmsDown

@MainActor
private final class FakeScreenTime: ScreenTime {
    var isAllowed = true, answers = true, failsToStart = false, isNew = false
    private(set) var refreshes = 0, timers = 0
    func ask() async -> Bool { isAllowed = answers; return answers }
    func refreshLocks() { refreshes += 1 }
    var isTimerRunning = true, areHoursRunning = false, refusesHours = false
    private(set) var hourStarts = 0
    func startHours() throws { if refusesHours { throw CancellationError() }; hourStarts += 1; areHoursRunning = true }
    func startTimer() throws { if failsToStart { throw CancellationError() }; timers += 1; isTimerRunning = true }
}

@MainActor
final class FlowTests: XCTestCase {
    private let phone = FakeScreenTime()
    private var store: SharedStore!

    private var isCameraNew = false, areNotificationsNew = false, allowsNotifications = true, timesAsked = 0
    private var questions: Questions {
        Questions(isCameraNew: { self.isCameraNew }, areNotificationsNew: { self.areNotificationsNew },
                  askForNotifications: { self.timesAsked += 1; return self.allowsNotifications })
    }

    private func model(_ edit: (inout Settings) -> Void = { _ in }) -> AppModel {
        let name = "test-\(UUID().uuidString)"
        store = SharedStore(UserDefaults(suiteName: name)!)
        var settings = Settings()
        settings.isSetUp = true
        settings.lockedCount = 3
        edit(&settings)
        store.settings = settings
        return AppModel(store: store, screenTime: phone, isPretend: true, questions: questions) { fatalError("no camera in these tests") }
    }

    func testASetOpensTheAppsAndIsRemembered() {
        let model = model()
        XCTAssertTrue(model.isLocked)
        model.finishSet(.earn, move: .pushUps, amount: 10)
        XCTAssertEqual(model.stage, .done)
        XCTAssertFalse(model.isLocked)
        XCTAssertEqual(store.bank.minutesLeft, 10)
        XCTAssertEqual(phone.timers, 1)
        XCTAssertEqual(store.history.week(endingOn: .now).last?.minutes, 10)
    }

    func testMinutesUsedWhileAwayAreSeenOnReturn() {
        let model = model()
        model.finishSet(.earn, move: .pushUps, amount: 10, now: .now.addingTimeInterval(-1200))
        var bank = store.bank
        _ = bank.timerReached(minute: 10, round: bank.round, now: .now)
        store.bank = bank
        model.returned()
        XCTAssertTrue(model.isLocked)
    }

    func testTheLocksButtonGoesStraightToCounting() {
        let model = model()
        store.askedForSet = .now
        model.page = .week
        model.returned()
        XCTAssertEqual(model.stage, .counting(.earn))
        XCTAssertNil(model.page)
        model.leaveSet(.earn)
        model.returned()
        XCTAssertEqual(model.stage, .home, "one tap starts one set only")
    }

    func testAnOldTapIsForgotten() {
        let model = model()
        store.askedForSet = .now.addingTimeInterval(-600)
        model.returned()
        XCTAssertEqual(model.stage, .home)
    }

    func testPausingCostsASetAndEarnsNothing() {
        let model = model()
        model.startGuarded(.pause)
        XCTAssertEqual(model.stage, .counting(.pause))
        XCTAssertFalse(model.settings.isPaused)
        model.finishSet(.pause, move: .pushUps, amount: 10)
        XCTAssertTrue(store.settings.isPaused)
        XCTAssertEqual(store.bank.minutesLeft, 0)
    }

    func testMinutesAreKeptWhenTheTimerWontStart() {
        let model = model()
        phone.failsToStart = true
        model.finishSet(.earn, move: .pushUps, amount: 10)
        XCTAssertTrue(model.timerFailed)
        XCTAssertNotNil(model.alert)
        model.change { $0.readsAloud = false }
        XCTAssertTrue(store.bank.needsTimer, "the locks must not open without a timer")
        XCTAssertFalse(store.bank.isRunning)
        XCTAssertTrue(model.isLocked)
        phone.failsToStart = false
        model.retryTimer()
        XCTAssertFalse(model.timerFailed)
        XCTAssertTrue(store.bank.isRunning)
        XCTAssertEqual(model.bank.minutesLeft, 10)
    }

    /// Hours that are, or are not, going on right now.
    private func hours(_ isNow: Bool) -> LockHours {
        let hour = Calendar.current.component(.hour, from: .now)
        return LockHours(isOn: true, days: Set(1...7), start: (hour + (isNow ? 23 : 2)) % 24 * 60, end: (hour + (isNow ? 2 : 4)) % 24 * 60)
    }

    func testNewHoursCostASetAndAlwaysIsFree() {
        let model = model()
        model.page = .hours
        model.chooseHours(hours(false))
        XCTAssertEqual(model.stage, .counting(.changeHours))
        XCTAssertFalse(store.settings.hours.isOn, "nothing changes before the set is done")
        model.leaveSet(.changeHours)
        XCTAssertTrue(model.isLocked)
        model.chooseHours(hours(false))
        model.finishSet(.changeHours, move: .pushUps, amount: 10)
        XCTAssertEqual(store.settings.hours, hours(false))
        XCTAssertEqual(store.bank.minutesLeft, 0)
        XCTAssertEqual(phone.hourStarts, 1)
        XCTAssertFalse(model.isLocked)
        XCTAssertTrue(model.isOffHours)
        XCTAssertNotNil(model.nextChange)
        model.chooseHours(LockHours())
        XCTAssertEqual(model.stage, .home)
        XCTAssertTrue(model.isLocked)
        XCTAssertNil(model.nextChange)
    }

    func testMinutesEarnedOutsideTheHoursWait() {
        let model = model { $0.hours = self.hours(false) }
        model.finishSet(.earn, move: .pushUps, amount: 10)
        XCTAssertEqual(store.bank.minutesLeft, 10)
        XCTAssertFalse(model.timerFailed)
        XCTAssertFalse(model.isLocked)
        model.chooseHours(LockHours())
        XCTAssertFalse(model.isLocked, "the ten minutes start now")
        XCTAssertEqual(model.bank.minutesLeft, 10)
    }

    func testHoursThatStartedWhileThePhoneForgotUsStillLock() {
        let model = model { $0.hours = self.hours(true) }
        XCTAssertTrue(model.isLocked)
        phone.isTimerRunning = false
        model.finishSet(.earn, move: .pushUps, amount: 10)
        XCTAssertFalse(model.isLocked)
        phone.isTimerRunning = false
        phone.areHoursRunning = false
        model.returned()
        XCTAssertTrue(phone.isTimerRunning, "or the apps would stay open for good")
        XCTAssertTrue(phone.areHoursRunning)
        XCTAssertEqual(store.bank.minutesLeft, 10)
    }

    func testTheHoursAreWrittenWithTheRightDays() {
        for (number, name) in ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"].enumerated() {
            let words = LockHours(isOn: true, days: [number + 1]).summary
            XCTAssertTrue(words.hasPrefix("\(name), 9:00"), words)
            let day = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 3 + number, hour: 9))!
            XCTAssertTrue(LockHours.moment(day).hasPrefix(name), LockHours.moment(day))
        }
        XCTAssertTrue(LockHours(isOn: true).summary.hasPrefix("Mon – Fri, 9:00"), LockHours(isOn: true).summary)
        XCTAssertTrue(LockHours(isOn: true, days: Set(1...7)).summary.hasPrefix("Every day, 9:00"))
        XCTAssertFalse(LockHours(isOn: true, days: [2, 3, 5]).summary.contains("Mon – "), "Wednesday is missing")
    }

    func testRefusedHoursChangeNothing() {
        let model = model()
        phone.refusesHours = true
        model.chooseHours(hours(false))
        model.finishSet(.changeHours, move: .pushUps, amount: 10)
        XCTAssertNotNil(model.alert)
        XCTAssertFalse(store.settings.hours.isOn)
        XCTAssertTrue(model.isLocked)
    }

    func testOurWordsComeBeforeEveryQuestionFromApple() async {
        phone.isNew = true
        phone.isAllowed = false
        let new = model { $0.isSetUp = false; $0.lockedCount = 0 }
        await new.chooseApps()
        XCTAssertEqual(new.stage, .explaining(.screenTime))
        XCTAssertFalse(new.isAllowed, "Apple hasn't been asked yet")
        await new.goOn(to: .screenTime)
        XCTAssertEqual(new.stage, .setSize)

        isCameraNew = true
        let model = model()
        model.startSet(.earn)
        XCTAssertEqual(model.stage, .explaining(.camera(.earn)))
        await model.goOn(to: .camera(.earn))
        XCTAssertEqual(model.stage, .counting(.earn))
        model.change { $0.countsWithoutCamera = true }
        model.startSet(.earn)
        XCTAssertEqual(model.stage, .counting(.earn), "counting by touch needs no camera")

        areNotificationsNew = true
        model.stage = .home
        model.page = .settings
        await model.setWarning(true)
        XCTAssertEqual(model.stage, .explaining(.notifications))
        XCTAssertNil(model.page)
        XCTAssertEqual(timesAsked, 0)
        XCTAssertFalse(model.settings.warnsAtOneMinute)
        await model.goOn(to: .notifications)
        XCTAssertEqual(timesAsked, 1)
        XCTAssertTrue(model.settings.warnsAtOneMinute)
        XCTAssertEqual(model.stage, .home)
        XCTAssertEqual(model.page, .settings)
    }

    func testAKnownAnswerIsNotExplainedAgain() async {
        allowsNotifications = false
        let model = model()
        model.page = .settings
        await model.setWarning(true)
        XCTAssertEqual(model.stage, .home)
        XCTAssertFalse(model.settings.warnsAtOneMinute)
        XCTAssertNotNil(model.alert, "says where to turn it on")
        model.startSet(.earn)
        XCTAssertEqual(model.stage, .counting(.earn))
    }

    func testScreenTimeRefusedStillCounts() async {
        phone.answers = false
        let model = model { $0.isSetUp = false; $0.lockedCount = 0 }
        await model.chooseApps()
        XCTAssertEqual(model.stage, .refused)
        model.useWithoutLocks()
        model.finishSet(.earn, move: .pushUps, amount: 10)
        XCTAssertEqual(store.bank.minutesLeft, 0)
        XCTAssertEqual(store.history.week(endingOn: .now).last?.minutes, 10)
    }

    func testRefundPutsPeopleBackOnPushUps() {
        let model = model { $0.move = .squats }
        model.ownershipChanged(isPaid: true)
        XCTAssertEqual(model.settings.move, .squats)
        model.ownershipChanged(isPaid: false)
        XCTAssertEqual(model.settings.move, .pushUps)
    }

    func testFollowingAProgramChoosesTheMoveAndEverySetCounts() {
        let model = model { _ in }, program = Program.all[0], now = Date.now, tomorrow = now.addingTimeInterval(86_400)
        model.follow(program)
        XCTAssertEqual(model.settings.moveInUse, program.sessions[0].move)
        model.finishSet(.earn, move: program.sessions[0].move, amount: 10, now: now)
        XCTAssertEqual(model.lastSession, "Day 1 of 28 is done.")
        XCTAssertEqual(model.settings.move(on: Day.key(tomorrow)), program.sessions[1].move)
        model.choose(.pushUps)
        XCTAssertNil(model.settings.program)
        model.follow(program)
        XCTAssertEqual(model.settings.run(of: program).finished(in: program), 1, "stopping must not lose progress")
    }

    func testPriceShowsItselfOnceAfterTheFirstMinutesAreUsed() {
        let model = model(), start = Date.now.addingTimeInterval(-1200)
        model.showPriceOnce(canBuy: true)
        XCTAssertNil(model.page, "nothing was earned yet")
        model.finishSet(.earn, move: .pushUps, amount: 10, now: start)
        model.showPriceOnce(canBuy: true)
        XCTAssertNil(model.page, "never between a set and the opened apps")
        var bank = store.bank
        _ = bank.timerReached(minute: 10, round: bank.round, now: .now)
        store.bank = bank

        store.askedForSet = .now
        model.returned()
        model.showPriceOnce(canBuy: true)
        XCTAssertNil(model.page, "never on the way from a lock to a set")
        model.leaveSet(.earn)

        model.showPriceOnce(canBuy: false)
        XCTAssertNil(model.page, "not for people who pay, or without a price")
        model.showPriceOnce(canBuy: true)
        XCTAssertEqual(model.page, .price)
        model.sawPrice()
        model.page = nil
        model.showPriceOnce(canBuy: true)
        XCTAssertNil(model.page, "once ever")
        XCTAssertTrue(store.settings.hasSeenPrice)
    }

    func testRatingIsAskedOnceAndNotEarly() {
        let model = model { _ in }
        for back in 0..<4 { model.finishSet(.earn, move: .pushUps, amount: 10, now: .now.addingTimeInterval(Double(-back) * 86_400)) }
        XCTAssertFalse(model.shouldAskToRate())
        XCTAssertFalse(model.settings.wasAskedToRate)
        model.finishSet(.earn, move: .pushUps, amount: 10, now: .now.addingTimeInterval(-4 * 86_400))
        _ = model.shouldAskToRate()
        XCTAssertTrue(model.settings.wasAskedToRate)
        XCTAssertFalse(model.shouldAskToRate())
    }

    func testWhenThePlanEndsPushUpsStillOpenTheApps() {
        let model = model { $0.lockedCount = 3 }, program = Program.all[0]
        model.follow(program)
        model.finishSet(.earn, move: program.sessions[0].move, amount: 10)
        let minutes = model.bank.minutesLeft
        model.ownershipChanged(isPaid: false)
        XCTAssertEqual(model.settings.moveInUse, .pushUps)
        XCTAssertEqual(model.bank.minutesLeft, minutes)
        XCTAssertEqual(model.settings.run(of: program).finished(in: program), 1)
        model.finishSet(.earn, move: .pushUps, amount: 10)
        XCTAssertGreaterThan(model.bank.minutesLeft, minutes)
        XCTAssertFalse(model.isLocked)
    }

    func testClosingTheAppKeepsMinutesSettingsAndHistory() {
        let model = model { $0.setSize = 15; $0.warnsAtOneMinute = true }
        model.finishSet(.earn, move: .pushUps, amount: 15)
        let reopened = AppModel(store: store, screenTime: phone, isPretend: true, questions: questions) { fatalError("no camera in these tests") }
        XCTAssertEqual(reopened.stage, .home)
        XCTAssertEqual(reopened.bank.minutesLeft, 15)
        XCTAssertEqual(reopened.settings, model.settings)
        XCTAssertEqual(reopened.history, model.history)
        XCTAssertFalse(reopened.isLocked)
    }

    func testLeavingSetupHalfwayGoesOnFromThere() {
        let model = model { $0.isSetUp = false; $0.lockedCount = 4 }
        XCTAssertEqual(model.stage, .setSize)
        model.lockApps()
        XCTAssertTrue(model.isLocked)
    }

    func testDamagedSaveDoesNotCrashAndKeepsTheRest() {
        let name = "damaged", defaults = UserDefaults(suiteName: "damaged-\(UUID().uuidString)")!
        store = SharedStore(defaults)
        var settings = Settings()
        settings.isSetUp = true
        settings.lockedCount = 2
        store.settings = settings
        defaults.set(Data(name.utf8), forKey: "bank")
        defaults.set(Data("{\"days\":".utf8), forKey: "history")
        let model = AppModel(store: store, screenTime: phone, isPretend: true, questions: questions) { fatalError("no camera in these tests") }
        XCTAssertTrue(model.isLocked)
        XCTAssertEqual(model.settings.lockedCount, 2)
        model.finishSet(.earn, move: .pushUps, amount: 10)
        XCTAssertEqual(defaults.data(forKey: "history.unread"), Data("{\"days\":".utf8), "what couldn't be read is put aside, not written over")
    }

    func testAccessTakenAwayAndGivenBack() {
        let model = model()
        phone.isAllowed = false
        model.returned()
        XCTAssertFalse(model.hasLocks)
        phone.isAllowed = true
        model.permissionChanged()
        XCTAssertTrue(model.isLocked)
    }

    func testAccessTakenAwayKeepsMinutesAndStartsTheTimerAgain() async {
        let model = model()
        model.finishSet(.earn, move: .pushUps, amount: 10)
        phone.isAllowed = false
        phone.isTimerRunning = false
        model.returned()
        XCTAssertTrue(model.lostAccess)
        XCTAssertEqual(phone.timers, 1, "no timer without access")
        phone.answers = false
        await model.askAgain()
        XCTAssertEqual(model.stage, .refused)
        phone.answers = true
        await model.askAgain()
        XCTAssertEqual(model.stage, .home)
        XCTAssertFalse(model.lostAccess)
        XCTAssertEqual(phone.timers, 2, "or the apps would stay open for good")
        XCTAssertEqual(store.bank.minutesLeft, 10)
        model.returned()
        XCTAssertEqual(phone.timers, 2, "a running timer is left alone")
    }

    func testASetLeftHalfwayGoesOnFromThere() {
        let model = model(), now = Date.now
        model.startSet(.earn)
        model.counted(.earn, move: .pushUps, count: 7, now: now)
        let reopened = AppModel(store: store, screenTime: phone, isPretend: true, questions: questions) { fatalError("no camera in these tests") }
        XCTAssertEqual(reopened.start(for: .earn, move: .pushUps, goal: 10, now: now.addingTimeInterval(120)), 7)
        XCTAssertEqual(reopened.start(for: .test, move: .pushUps, goal: 3, now: now), 0)
        XCTAssertEqual(reopened.start(for: .earn, move: .pushUps, goal: 10, now: now.addingTimeInterval(700)), 0, "ten minutes later it's a new set")
        let session = SetSession(move: .pushUps, goal: 10, pushUpGoal: 10, eyes: nil, readsAloud: false, startingAt: 7) { _, _ in }
        XCTAssertEqual(session.left, 3)
        reopened.finishSet(.earn, move: .pushUps, amount: 10)
        XCTAssertEqual(reopened.start(for: .earn, move: .pushUps, goal: 10), 0, "a finished set can't be used twice")
    }

    func testHistoryCanBeDeletedAndMinutesStay() {
        let model = model(), program = Program.all[0]
        model.follow(program)
        model.finishSet(.earn, move: program.sessions[0].move, amount: 10)
        model.deleteHistory()
        XCTAssertTrue(store.history.isEmpty)
        XCTAssertTrue(store.settings.runs.isEmpty)
        XCTAssertEqual(store.settings.lockedCount, 3)
        XCTAssertEqual(store.bank.minutesLeft, 10)
    }

    func testFeedbackGoesToUsWithTheVersion() {
        let mail = AppInfo.feedbackURL.absoluteString
        XCTAssertTrue(mail.hasPrefix("mailto:inquiries@jobcatcherapp.com?subject=Palms%20Down%20"), mail)
    }

    func testRefusedCameraFallsBackToTouchAndPushUps() async {
        let session = SetSession(move: .squats, goal: 20, pushUpGoal: 10, eyes: RefusedCamera(), readsAloud: false) { _, _ in }
        await session.start()
        XCTAssertEqual(session.mode, .touch)
        XCTAssertEqual(session.move, .pushUps)
        XCTAssertEqual(session.goal, 10)
        session.touch()
        session.touch()
        XCTAssertEqual(session.counter.count, 1, "a double tap counts once")
        session.end()
    }

    func testWebPagesAreOurOwn() {
        for page in [AppInfo.privacyURL, AppInfo.helpURL, AppInfo.termsURL] { XCTAssertEqual([page.scheme, page.host()], ["https", "jobcatcherapp.com"]) }
    }
}

@MainActor
private final class RefusedCamera: PoseSource {
    var onPose: ((Pose) -> Void)?
    let preview: AVCaptureSession? = nil
    func start() async -> Bool { false }
    func stop() {}
}

@MainActor
final class ArabicTests: XCTestCase {
    /// Arabic has six word forms, picked by the number.
    func testNumbersPickTheRightWord() throws {
        let folder = try XCTUnwrap(Bundle.main.path(forResource: "ar", ofType: "lproj")), arabic = try XCTUnwrap(Bundle(path: folder)), region = Locale(identifier: "ar_AE@numbers=latn")
        func pushUps(_ count: Int) -> String { String(localized: "\(count) push-ups", bundle: arabic, locale: region) }
        XCTAssertEqual([0, 1, 2, 3, 11, 100].map(pushUps), ["0 تمرين ضغط", "تمرين ضغط واحد", "تمرينا ضغط", "3 تمارين ضغط", "11 تمرين ضغط", "100 تمرين ضغط"])
        // Two numbers in one sentence, and only the second decides its word.
        func offer(_ seconds: Int, _ minutes: Int) -> String { String(localized: "\(seconds) sec for \(minutes) min", bundle: arabic, locale: region) }
        XCTAssertEqual(offer(40, 10), "40 ثانية مقابل 10 دقائق")
        XCTAssertEqual(offer(4, 1), "4 ثوانٍ مقابل دقيقة واحدة")
        let saudi = String(localized: "\(10) push-ups", bundle: arabic, locale: Locale(identifier: "ar_SA@numbers=arab"))
        XCTAssertEqual(saudi, "١٠ تمارين ضغط")
    }

    @MainActor
    func testAnArabicVoiceIsFound() throws {
        let start = Date.now, voice = try XCTUnwrap(Voice.voice(for: "ar"), "no Arabic voice on this phone")
        print("ARABIC VOICE \(voice.name) \(voice.language), found in \(Date.now.timeIntervalSince(start)) seconds")
        XCTAssertTrue(voice.language.hasPrefix("ar"))
    }

    /// A slow voice must not hold up the counting.
    @MainActor
    func testSpeakingNeverHoldsUpTheScreen() {
        let start = Date.now, voice = Voice()
        for count in 1...10 { voice.say("\(count)") }
        voice.stop()
        XCTAssertLessThan(Date.now.timeIntervalSince(start), 0.5)
    }
}

/// Every way a purchase can go, with Apple's test store.
@MainActor
final class PurchaseTests: XCTestCase {
    private var store: SKTestSession!

    override func setUp() async throws {
        store = try SKTestSession(configurationFileNamed: "PalmsDown")
        store.resetToDefaultState()
        store.clearTransactions()
        store.disableDialogs = true
    }

    override func tearDown() async throws { store.clearTransactions() }

    private func openShop() async -> Purchases {
        let shop = Purchases()
        await shop.load()
        // On iOS 27 the first question can come before the test store has started.
        for _ in 0..<20 where shop.shelf == .failed {
            try? await Task.sleep(for: .milliseconds(500))
            await shop.load()
        }
        XCTAssertEqual(shop.shelf, .ready)
        XCTAssertFalse(shop.isPaid)
        return shop
    }

    /// Apple's news arrives a moment later, without anyone asking for it.
    private func wait(until isRight: () -> Bool) async {
        for _ in 0..<40 where !isRight() { try? await Task.sleep(for: .milliseconds(250)) }
    }

    func testPriceLoadsPurchaseOpensMovesAndRefundTakesThemBack() async throws {
        let shop = await openShop()
        XCTAssertEqual(shop.product?.price, Decimal(string: "4.99"))
        XCTAssertEqual(shop.product?.subscription?.subscriptionPeriod, .monthly)
        XCTAssertNil(shop.product?.subscription?.introductoryOffer)
        let result = await shop.buy()
        XCTAssertEqual(result, .bought)
        XCTAssertTrue(shop.isPaid)
        try store.refundTransaction(identifier: try XCTUnwrap(store.allTransactions().first).identifier)
        for _ in 0..<40 where shop.isPaid {
            try? await Task.sleep(for: .milliseconds(250))
            await shop.refresh()
        }
        XCTAssertFalse(shop.isPaid)
    }

    func testAskToBuyWaitsAndOpensWhenApproved() async throws {
        store.askToBuyEnabled = true
        let shop = await openShop()
        let result = await shop.buy()
        XCTAssertEqual(result, .waiting)
        XCTAssertFalse(shop.isPaid)
        try store.approveAskToBuyTransaction(identifier: try XCTUnwrap(store.allTransactions().first).identifier)
        await wait { shop.isPaid }
        XCTAssertTrue(shop.isPaid, "approval must open the moves by itself")
    }

    func testAskToBuyRefusedChangesNothing() async throws {
        store.askToBuyEnabled = true
        let shop = await openShop()
        _ = await shop.buy()
        try store.declineAskToBuyTransaction(identifier: try XCTUnwrap(store.allTransactions().first).identifier)
        try await Task.sleep(for: .seconds(1))
        await shop.refresh()
        XCTAssertFalse(shop.isPaid)
        let reopened = Purchases()
        await reopened.load()
        XCTAssertFalse(reopened.isPaid, "also after opening the app again")
    }

    /// Nobody asks the app to look: it must notice by itself.
    func testAPlanThatRunsOutWhileTheAppIsOpenCloses() async throws {
        store.timeRate = .oneRenewalEveryThirtySeconds
        let (shop, id) = try await buy()
        try store.disableAutoRenewForTransaction(identifier: id)
        for _ in 0..<90 where shop.isPaid { try await Task.sleep(for: .seconds(1)) }
        XCTAssertFalse(shop.isPaid)
    }

    func testInterruptedPurchaseFinishesLaterAndIsPaidOnce() async throws {
        store.interruptedPurchasesEnabled = true
        let shop = await openShop()
        let result = await shop.buy()
        XCTAssertNotEqual(result, .bought)
        XCTAssertFalse(shop.isPaid)
        store.interruptedPurchasesEnabled = false
        try store.resolveIssueForTransaction(identifier: try XCTUnwrap(store.allTransactions().first).identifier)
        await wait { shop.isPaid }
        XCTAssertTrue(shop.isPaid)
        XCTAssertEqual(store.allTransactions().filter { $0.state == .purchased }.count, 1)
    }

    func testCancelledAndFailedPaymentsChangeNothing() async throws {
        let shop = await openShop()
        try await store.setSimulatedError(.generic(.userCancelled), forAPI: .purchase)
        let cancelled = await shop.buy()
        XCTAssertEqual(cancelled, .cancelled)
        try await store.setSimulatedError(.generic(.networkError(URLError(.notConnectedToInternet))), forAPI: .purchase)
        guard case .failed = await shop.buy() else { return XCTFail("a failed payment must say so") }
        XCTAssertFalse(shop.isPaid)
        // Taking the pretend failure away isn't enough: Apple's test store goes on refusing until it is started afresh.
        try await store.setSimulatedError(nil, forAPI: .purchase)
        store = try SKTestSession(configurationFileNamed: "PalmsDown")
        store.resetToDefaultState()
        store.disableDialogs = true
        let result = await shop.buy()
        XCTAssertEqual(result, .bought, "trying again must work")
    }

    func testStoreOutOfReachKeepsPaidPeoplePaid() async throws {
        let first = await openShop()
        _ = await first.buy()
        try await store.setSimulatedError(.generic(.networkError(URLError(.notConnectedToInternet))), forAPI: .loadProducts)
        let shop = Purchases()
        await shop.load()
        XCTAssertEqual(shop.shelf, .failed)
        XCTAssertTrue(shop.isPaid)
    }

    private func buy() async throws -> (Purchases, UInt) {
        let shop = await openShop()
        let result = await shop.buy()
        XCTAssertEqual(result, .bought)
        return (shop, try XCTUnwrap(store.allTransactions().first).identifier)
    }

    /// The test store takes a moment too, so ask again until it is right.
    private func refresh(_ shop: Purchases, until isRight: () -> Bool) async {
        for _ in 0..<60 where !isRight() {
            try? await Task.sleep(for: .milliseconds(250))
            await shop.refresh()
        }
    }

    func testRenewingKeepsTheMovesOpen() async throws {
        let (shop, _) = try await buy()
        guard case .renews(let first) = shop.plan else { return XCTFail("\(shop.plan)") }
        try store.forceRenewalOfSubscription(productIdentifier: Purchases.monthlyID)
        await refresh(shop) { if case .renews(let next) = shop.plan { next > first } else { false } }
        guard case .renews(let next) = shop.plan else { return XCTFail("\(shop.plan)") }
        XCTAssertGreaterThan(next, first)
        XCTAssertTrue(shop.isPaid)
    }

    func testCancelledStaysOpenUntilThePaidMonthEnds() async throws {
        let (shop, id) = try await buy()
        try store.disableAutoRenewForTransaction(identifier: id)
        await refresh(shop) { if case .ends = shop.plan { true } else { false } }
        guard case .ends(let end) = shop.plan else { return XCTFail("\(shop.plan)") }
        XCTAssertGreaterThan(end, .now)
        XCTAssertTrue(shop.isPaid)
        try store.expireSubscription(productIdentifier: Purchases.monthlyID)
        await refresh(shop) { !shop.isPaid }
        XCTAssertFalse(shop.isPaid)
        XCTAssertEqual(shop.plan, .none)
    }

    /// The month ends by itself here: on iOS 27 the test store's forced end leaves the old month in the list.
    func testEndedPlanCanBeStartedAgain() async throws {
        store.timeRate = .oneRenewalEveryThirtySeconds
        let (shop, id) = try await buy()
        try store.disableAutoRenewForTransaction(identifier: id)
        for _ in 0..<90 where shop.isPaid { try await Task.sleep(for: .seconds(1)) }
        XCTAssertFalse(shop.isPaid)
        let again = await shop.buy()
        XCTAssertEqual(again, .bought)
        // On iOS 27.2 the test store says "bought" but makes no second purchase, so there is nothing for the app to open.
        if #available(iOS 27, *), store.allTransactions().count == 1 { throw XCTSkip("The test store made no second purchase. Proven on iOS 26, and row 24 of docs/iphone-test.md.") }
        await wait { shop.isPaid }
        let facts = shop.isPaid ? "" : await whatAppleSays(shop)
        XCTAssertTrue(shop.isPaid, facts)
    }

    /// For a failure that could be Apple's test store or our own fault: everything Apple knows about the plan.
    private func whatAppleSays(_ shop: Purchases) async -> String {
        func line(_ result: VerificationResult<Transaction>) -> String {
            guard case .verified(let one) = result else { return "unverified" }
            return "\(one.id) bought \(one.purchaseDate) ends \(one.expirationDate?.description ?? "never") revoked \(one.revocationDate?.description ?? "no")"
        }
        var facts = ["now \(Date.now)"]
        for await one in Transaction.currentEntitlements { facts.append("owned: " + line(one)) }
        for await one in Transaction.all { facts.append("ever: " + line(one)) }
        for one in (try? await shop.product?.subscription?.status) ?? [] { facts.append("state \(one.state.rawValue): " + line(one.transaction)) }
        facts += store.allTransactions().map { "test store: \($0.identifier) bought \($0.purchaseDate) ends \($0.expirationDate?.description ?? "never")" }
        let reopened = Purchases()
        await reopened.load()
        facts.append("after reopening paid: \(reopened.isPaid)")
        return facts.joined(separator: " | ")
    }

    func testFailedCardClosesTheMovesAndSaysWhy() async throws {
        let (shop, _) = try await buy()
        store.shouldEnterBillingRetryOnRenewal = true
        try store.forceRenewalOfSubscription(productIdentifier: Purchases.monthlyID)
        await refresh(shop) { shop.plan == .paymentProblem }
        XCTAssertEqual(shop.plan, .paymentProblem)
        XCTAssertFalse(shop.isPaid)
        XCTAssertTrue(shop.nothingFound.contains("payment"))
    }

    func testFailedCardKeepsTheMovesOpenInApplesGracePeriod() async throws {
        let (shop, _) = try await buy()
        store.billingGracePeriodIsEnabled = true
        store.shouldEnterBillingRetryOnRenewal = true
        try store.forceRenewalOfSubscription(productIdentifier: Purchases.monthlyID)
        await refresh(shop) { shop.plan == .paymentProblem }
        XCTAssertEqual(shop.plan, .paymentProblem)
        XCTAssertTrue(shop.isPaid)
    }

    func testRestoreFindsAnOldPurchaseAndSaysWhenThereIsNone() async {
        let shop = await openShop()
        let nothing = await shop.restore()
        XCTAssertFalse(nothing)
        _ = await shop.buy()
        let reinstalled = Purchases()
        let found = await reinstalled.restore()
        XCTAssertTrue(found)
    }
}
