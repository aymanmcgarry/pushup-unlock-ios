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

    func testDaysInARow() {
        func history(_ back: [Int]) -> History {
            var history = History()
            for day in back { history.add(.pushUps, amount: 10, minutes: 10, on: Day.key(noon.addingTimeInterval(Double(-day) * 86_400), calendar: utc)) }
            return history
        }
        func count(_ back: [Int]) -> Int { history(back).daysInARow(endingOn: noon, calendar: utc) }
        XCTAssertEqual([count([]), count([0]), count([1]), count([0, 1, 2]), count([1, 2]), count([0, 2, 3]), count([2, 3])], [0, 1, 1, 3, 2, 1, 0])
        XCTAssertEqual(count(Array(0..<400)), 400)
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

    func testTheWeekHasTheRightNamesOverTheNewYear() {
        // January 2, 2027 is a Saturday.
        let names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        for later in 0..<7 {
            let today = utc.date(from: DateComponents(year: 2027, month: 1, day: 2 + later, hour: 23, minute: 59))!
            let week = History().week(endingOn: today, calendar: utc)
            XCTAssertEqual(week.map(\.label), (0..<6).map { names[(later + $0) % 7] } + ["Today"])
            if later == 0 { XCTAssertEqual(week.map(\.id), ["2026-12-27", "2026-12-28", "2026-12-29", "2026-12-30", "2026-12-31", "2027-01-01", "2027-01-02"]) }
        }
    }

    /// Each day of the week is the best one once, on phones whose week starts on Sunday and on Monday.
    func testTheBestDayHasItsOwnName() {
        for (number, name) in ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"].enumerated() {
            for firstWeekday in [1, 2] {
                var calendar = utc
                calendar.firstWeekday = firstWeekday
                // January 3, 2027 is a Sunday.
                func day(_ later: Int) -> Date { calendar.date(from: DateComponents(year: 2027, month: 1, day: 3 + number + later, hour: 18))! }
                var history = History()
                XCTAssertNil(history.bestDay(endingOn: day(0), calendar: calendar))
                for (later, minutes) in [(-7, 90), (-1, 20), (0, 40), (1, 25), (3, 5)] { history.add(.pushUps, amount: minutes, minutes: minutes, on: Day.key(day(later), calendar: calendar)) }
                XCTAssertEqual(history.bestDay(endingOn: day(0), calendar: calendar)?.name, "today")
                for later in 1...6 {
                    let best = history.bestDay(endingOn: day(later), calendar: calendar)
                    XCTAssertEqual(best?.name, name, "\(later) days later")
                    XCTAssertEqual(best?.minutes, 40)
                }
            }
        }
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

    func testMinutesCarryOverMidnightAndTheSkipComesBack() {
        var bank = TimeBank()
        let late = later(11 * 60 + 55), today = Day.key(late, calendar: utc), tomorrow = Day.key(late.addingTimeInterval(600), calendar: utc)
        XCTAssertNotEqual(today, tomorrow)
        bank.skip(on: today, now: late)
        _ = bank.timerReached(minute: 2, round: bank.round, now: late.addingTimeInterval(600))
        XCTAssertEqual(bank.minutesLeft, 3)
        _ = bank.timerReached(minute: 5, round: bank.round, now: late.addingTimeInterval(900))
        XCTAssertFalse(bank.canSkip(on: today))
        XCTAssertTrue(bank.canSkip(on: tomorrow))
    }

    func testTheWeekSurvivesAnotherCalendarAndClockChanges() {
        var buddhist = Calendar(identifier: .buddhist)
        buddhist.timeZone = utc.timeZone
        XCTAssertEqual(Day.key(noon, calendar: buddhist), Day.key(noon, calendar: utc))
        var newYork = utc
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        for morning in ["2026-03-08", "2026-11-01", "2027-01-01", "2028-02-29"] {
            let parts = morning.split(separator: "-").map { Int($0)! }
            let date = newYork.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 23, minute: 30))!
            XCTAssertEqual(Set(History().week(endingOn: date, calendar: newYork).map(\.id)).count, 7, morning)
            XCTAssertEqual(History().week(endingOn: date, calendar: newYork).last?.id, morning)
        }
    }

    func testTenYearsOfHistoryStaysQuick() throws {
        var history = History()
        for back in 0..<3650 { for move in Move.allCases { history.add(move, amount: 100, minutes: 100, on: Day.key(later(Double(-back) * 1440), calendar: utc)) } }
        let start = Date.now
        let copy = try JSONDecoder().decode(History.self, from: JSONEncoder().encode(history))
        XCTAssertEqual(copy.week(endingOn: noon, calendar: utc).map(\.minutes), Array(repeating: 600, count: 7))
        XCTAssertLessThan(Date.now.timeIntervalSince(start), 2)
    }

    func testTheLockNeverSells() {
        for move in Move.allCases {
            for size in Settings.setSizes {
                var settings = Settings()
                settings.move = move
                settings.setSize = size
                let face = LockFace(settings: settings, bank: TimeBank(), now: noon, calendar: utc)
                let words = [face.title, face.text, face.button, face.secondButton].joined(separator: " ").lowercased()
                for word in ["$", "buy", "open all", "upgrade", "subscri", "a month", "4.99"] { XCTAssertFalse(words.contains(word), words) }
                XCTAssertTrue(words.contains("\(size) minutes"))
            }
        }
    }
}
