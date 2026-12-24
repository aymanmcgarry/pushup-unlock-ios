import XCTest
@testable import PalmsDownCore

final class RulesTests: XCTestCase {
    private let noon = Date(timeIntervalSince1970: 1_798_113_600)
    private var utc: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "UTC")!; c.locale = Locale(identifier: "en_US"); return c }()
    private func later(_ minutes: Double) -> Date { noon.addingTimeInterval(minutes * 60) }

    func testMinutesRunDownAndLock() {
        var bank = TimeBank()
        bank.add(minutes: 10, now: noon)
        XCTAssertEqual(bank.timerReached(minute: 2, round: 1, now: later(9)), .running(minutesLeft: 8))
        XCTAssertEqual(bank.minutesLeft, 8)
        XCTAssertEqual(bank.timerReached(minute: 10, round: 1, now: later(60)), .timeUp)
        XCTAssertFalse(bank.isOpen)
        XCTAssertEqual(bank.ranOutAt, later(60))
    }

    func testAnotherSetAddsToWhatIsLeft() {
        var bank = TimeBank()
        bank.add(minutes: 10, now: noon)
        _ = bank.timerReached(minute: 7, round: 1, now: later(7))
        bank.add(minutes: 10, now: later(8))
        XCTAssertEqual(bank.minutesLeft, 13)
        XCTAssertEqual(bank.timerReached(minute: 8, round: 1, now: later(9)), .ignore, "a message from the old timer")
        XCTAssertEqual(bank.minutesLeft, 13)
    }

    func testMessagesOutOfOrderNeverGiveTimeBack() {
        var bank = TimeBank()
        bank.add(minutes: 10, now: noon)
        _ = bank.timerReached(minute: 5, round: 1, now: later(30))
        XCTAssertEqual(bank.timerReached(minute: 4, round: 1, now: later(30)), .ignore)
        XCTAssertEqual(bank.minutesLeft, 5)
    }

    func testTimerThatFiresTooEarlyIsRestartedNotBelieved() {
        var bank = TimeBank()
        bank.add(minutes: 10, now: noon)
        XCTAssertEqual(bank.timerReached(minute: 10, round: 1, now: later(1)), .restartTimer)
        XCTAssertEqual(bank.minutesLeft, 9)
        XCTAssertEqual(bank.round, 2)
        XCTAssertEqual(bank.timerReached(minute: 9, round: 2, now: later(11)), .timeUp)
    }

    func testOneSkipADay() {
        var bank = TimeBank()
        XCTAssertTrue(bank.skip(on: "2026-12-24", now: noon))
        XCTAssertEqual(bank.minutesLeft, 5)
        XCTAssertTrue(bank.isSkip)
        XCTAssertEqual(bank.timerReached(minute: 5, round: 1, now: later(5)), .timeUp)
        XCTAssertFalse(bank.skip(on: "2026-12-24", now: later(10)))
        XCTAssertTrue(bank.skip(on: "2026-12-25", now: later(24 * 60)))
    }

    func testTimerReportsEveryMinuteButNeverTooOften() {
        var bank = TimeBank()
        XCTAssertEqual(bank.reportingMinutes, [])
        bank.add(minutes: 5, now: noon)
        XCTAssertEqual(bank.reportingMinutes, [1, 2, 3, 4, 5])
        bank.add(minutes: 240, now: noon)
        XCTAssertLessThanOrEqual(bank.reportingMinutes.count, 62)
        XCTAssertEqual(bank.reportingMinutes.suffix(2), [244, 245])
    }

    func testTimerMessagesKeepTheirMeaning() {
        XCTAssertEqual(TimerMessage(name: TimerMessage(round: 3, minute: 17).name), TimerMessage(round: 3, minute: 17))
        XCTAssertNil(TimerMessage(name: "something else"))
    }

    func testWordsOnTheLock() {
        var settings = Settings(), bank = TimeBank()
        var face = LockFace(settings: settings, bank: bank, now: noon, calendar: utc)
        XCTAssertEqual(face.title, "This app is locked")
        XCTAssertEqual(face.button, "Do 10 push-ups")
        XCTAssertEqual(face.secondButton, "Skip once today")

        bank.skip(on: Day.key(noon, calendar: utc), now: noon)
        _ = bank.timerReached(minute: 5, round: 1, now: later(5))
        face = LockFace(settings: settings, bank: bank, now: later(6), calendar: utc)
        XCTAssertEqual([face.title, face.secondButton], ["Time’s up", "Close"])
        face = LockFace(settings: settings, bank: bank, now: later(20), calendar: utc)
        XCTAssertEqual([face.title, face.secondButton], ["This app is locked", "Close"])

        settings.move = .plank
        XCTAssertEqual(LockFace(settings: settings, bank: bank, now: later(20), calendar: utc).button, "Hold a 40-second plank")
        settings.countsWithoutCamera = true
        XCTAssertEqual(LockFace(settings: settings, bank: bank, now: later(20), calendar: utc).button, "Do 10 push-ups")
    }

    func testEachMoveEarnsTheSameTime() {
        XCTAssertEqual(Move.allCases.map { $0.amount(forMinutes: 10) }, [10, 10, 10, 20, 10, 40])
        XCTAssertEqual(Move.allCases.filter(\.isFree), [.pushUps])
        XCTAssertEqual(Move.lunges.phrase(1), "1 lunge")
    }

    func testWeekEndsToday() {
        var history = History()
        history.add(.pushUps, amount: 10, minutes: 10, on: Day.key(noon, calendar: utc))
        history.add(.jumpingJacks, amount: 40, minutes: 20, on: Day.key(later(-24 * 60), calendar: utc))
        history.add(.pushUps, amount: 99, minutes: 99, on: Day.key(later(-8 * 24 * 60), calendar: utc))
        let week = history.week(endingOn: noon, calendar: utc)
        XCTAssertEqual(week.map(\.minutes), [0, 0, 0, 0, 0, 20, 10])
        XCTAssertEqual(week.last?.label, "Today")
        XCTAssertEqual(history.weekTotals(endingOn: noon, calendar: utc).map(\.amount), [40, 10])
    }

    func testEverythingSurvivesBeingSaved() throws {
        var bank = TimeBank(), history = History()
        bank.add(minutes: 10, now: noon)
        history.add(.plank, amount: 40, minutes: 10, on: "2026-12-24")
        let coder = JSONEncoder(), reader = JSONDecoder()
        XCTAssertEqual(try reader.decode(TimeBank.self, from: coder.encode(bank)), bank)
        XCTAssertEqual(try reader.decode(History.self, from: coder.encode(history)), history)
        XCTAssertEqual(try reader.decode(Settings.self, from: coder.encode(Settings())), Settings())
    }
}
