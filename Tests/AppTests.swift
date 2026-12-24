import StoreKit
import StoreKitTest
import XCTest
@testable import PalmsDown

@MainActor
private final class FakeScreenTime: ScreenTime {
    var isAllowed = true, answers = true, failsToStart = false
    private(set) var refreshes = 0, timers = 0
    func ask() async -> Bool { isAllowed = answers; return answers }
    func refreshLocks() { refreshes += 1 }
    func startTimer() throws { if failsToStart { throw CancellationError() }; timers += 1 }
}

@MainActor
final class FlowTests: XCTestCase {
    private let phone = FakeScreenTime()
    private var store: SharedStore!

    private func model(_ edit: (inout Settings) -> Void = { _ in }) -> AppModel {
        let name = "test-\(UUID().uuidString)"
        store = SharedStore(UserDefaults(suiteName: name)!)
        var settings = Settings()
        settings.isSetUp = true
        settings.lockedCount = 3
        edit(&settings)
        store.settings = settings
        return AppModel(store: store, screenTime: phone, isPretend: true) { fatalError("no camera in these tests") }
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
}

@MainActor
final class PurchaseTests: XCTestCase {
    func testPriceLoadsPurchaseOpensMovesAndRefundTakesThemBack() async throws {
        let store = try SKTestSession(configurationFileNamed: "PalmsDown")
        store.resetToDefaultState()
        store.clearTransactions()
        store.disableDialogs = true
        let shop = Purchases()
        await shop.load()
        XCTAssertEqual(shop.shelf, .ready)
        XCTAssertEqual(shop.moves?.price, 14.99)
        XCTAssertFalse(shop.isPaid)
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
}
