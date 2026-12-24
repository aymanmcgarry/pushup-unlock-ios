import XCTest
@testable import PalmsDownCore

final class LockHoursTests: XCTestCase {
    private func calendar(_ zone: String = "America/Chicago") -> Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: zone)!; c.locale = Locale(identifier: "en_US"); return c }

    /// January 4, 2027 is a Monday.
    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0, month: Int = 1, _ calendar: Calendar? = nil) -> Date {
        let calendar = calendar ?? self.calendar()
        return calendar.date(from: DateComponents(year: 2027, month: month, day: day, hour: hour, minute: minute))!
    }

    private let work = LockHours(isOn: true)
    private let night = LockHours(isOn: true, days: [1, 2, 3, 4, 5], start: 22 * 60, end: 7 * 60)

    func testWithoutSetTimesTheAppsAreAlwaysLocked() {
        XCTAssertTrue(LockHours().isLocking(at: date(3, 3), calendar: calendar()))
        XCTAssertNil(LockHours().nextChange(after: date(3, 3), calendar: calendar()))
        XCTAssertTrue(LockHours().checks.isEmpty)
        XCTAssertEqual(LockHours().hoursOfTheDay.filter { $0 }.count, 24)
    }

    func testNineToFiveOnWeekdays() {
        let c = calendar()
        func locks(_ d: Date) -> Bool { work.isLocking(at: d, calendar: c) }
        XCTAssertEqual([locks(date(4, 8, 59)), locks(date(4, 9)), locks(date(4, 16, 59)), locks(date(4, 17))], [false, true, true, false])
        XCTAssertEqual([locks(date(9, 12)), locks(date(10, 12))], [false, false], "Saturday and Sunday")
        XCTAssertEqual(work.nextChange(after: date(4, 10), calendar: c), date(4, 17))
        XCTAssertEqual(work.nextChange(after: date(8, 17), calendar: c), date(11, 9), "from Friday evening to Monday")
        XCTAssertEqual(work.hoursOfTheDay.filter { $0 }.count, 8)
    }

    func testOverNight() {
        let c = calendar()
        func locks(_ d: Date) -> Bool { night.isLocking(at: d, calendar: c) }
        XCTAssertEqual([locks(date(3, 21, 59)), locks(date(3, 22)), locks(date(4, 0)), locks(date(4, 6, 59)), locks(date(4, 7))], [false, true, true, true, false])
        XCTAssertTrue(locks(date(8, 3)), "Thursday's night goes on into Friday")
        XCTAssertFalse(locks(date(8, 23)), "Friday isn't chosen")
        XCTAssertFalse(locks(date(9, 3)))
        XCTAssertEqual(night.nextChange(after: date(3, 23), calendar: c), date(4, 7))
        XCTAssertEqual(night.length, 9 * 60)
        XCTAssertEqual(night.hoursOfTheDay.filter { $0 }.count, 9)
    }

    func testWholeDays() {
        let c = calendar(), weekend = LockHours(isOn: true, days: [1, 7], start: 0, end: 0)
        XCTAssertEqual(weekend.length, 24 * 60)
        XCTAssertEqual(weekend.nextChange(after: date(8, 12), calendar: c), date(9, 0))
        XCTAssertEqual(weekend.nextChange(after: date(9, 12), calendar: c), date(11, 0), "Saturday runs into Sunday without opening")
        let always = LockHours(isOn: true, days: Set(1...7), start: 540, end: 540)
        XCTAssertNil(always.nextChange(after: date(8, 12), calendar: c))
        XCTAssertTrue(always.isLocking(at: date(8, 8, 59), calendar: c))
    }

    /// Goes through whole weeks minute by minute, also when the clocks change, and compares with what the clock on the wall says.
    func testNextChangeIsNeverWrong() {
        for zone in ["America/Chicago", "Europe/London", "Australia/Lord_Howe"] {
            let c = calendar(zone)
            for hours in [work, night, LockHours(isOn: true, days: [1, 7], start: 150, end: 180), LockHours(isOn: true, days: Set(1...7), start: 23 * 60 + 50, end: 5)] {
                for (month, day) in [(1, 4), (3, 12), (3, 26), (4, 2), (10, 1), (10, 29), (11, 5)] {
                    var now = date(day, 0, month: month, c)
                    let end = now.addingTimeInterval(4 * 86_400)
                    while now < end {
                        guard let next = hours.nextChange(after: now, calendar: c) else { return XCTFail("\(zone) \(hours)") }
                        XCTAssertGreaterThan(next, now)
                        let was = hours.isLocking(at: now, calendar: c)
                        XCTAssertNotEqual(hours.isLocking(at: next, calendar: c), was, "\(zone) \(hours) \(now)")
                        now = next
                    }
                }
            }
        }
    }

    func testThePhoneIsAskedToWakeUsAtEveryChange() {
        for start in stride(from: 0, to: 1440, by: 5) {
            for end in stride(from: 0, to: 1440, by: 35) {
                let checks = LockHours(isOn: true, days: [2], start: start, end: end).checks
                XCTAssertEqual(checks.count, start == end ? 1 : 2)
                for moment in [start, end] { XCTAssertTrue(checks.contains { $0.lowerBound == moment || $0.upperBound == moment }) }
                for check in checks {
                    XCTAssertGreaterThanOrEqual(check.count, 16, "Apple refuses less than 15 minutes")
                    XCTAssertTrue(check.lowerBound >= 0 && check.upperBound < 1440)
                }
            }
        }
    }

    func testMinutesAndPausesInsideAndOutsideTheHours() {
        let c = calendar(), noon = date(4, 12), evening = date(4, 20)
        var settings = Settings(), bank = TimeBank()
        settings.isSetUp = true
        settings.hours = work
        func locked(_ d: Date) -> Bool { settings.shouldLock(bank: bank, at: d, calendar: c) }
        XCTAssertEqual([locked(noon), locked(evening)], [true, false])
        bank.add(minutes: 10, now: evening)
        XCTAssertEqual([locked(noon), locked(evening)], [false, false])
        bank.needsTimer = true
        XCTAssertEqual([locked(noon), locked(evening)], [true, false], "without a timer the apps stay locked, but only in the hours")
        settings.isPaused = true
        XCTAssertFalse(locked(noon))
    }

    func testAnUnreadableTimeFallsBackToAlwaysLocked() throws {
        for damaged in [#"{"isOn":true,"days":[],"start":540,"end":1020}"#, #"{"isOn":true,"days":[9],"start":540,"end":1020}"#, #"{"isOn":true,"days":[2],"start":-5,"end":1020}"#, #"{"isOn":true,"days":[2],"start":5,"end":1440}"#] {
            XCTAssertEqual(try JSONDecoder().decode(LockHours.self, from: Data(damaged.utf8)), LockHours(), damaged)
        }
        XCTAssertEqual(try JSONDecoder().decode(LockHours.self, from: JSONEncoder().encode(night)), night)
    }
}
