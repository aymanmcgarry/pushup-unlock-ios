import XCTest
@testable import PalmsDownCore

/// What each released version saved, kept word for word. Every update must open all of it.
/// If a test here fails because the shape changed, don't edit the sample: raise SavedDataVersion.now, teach SavedData.read the old shape and add a new sample.
final class SavedDataTests: XCTestCase {
    private enum Version1 {
        static let settings = #"{"value":{"countsApps":true,"countsWithoutCamera":false,"hasSeenPrice":true,"hours":{"days":[2,3,4],"end":1020,"isOn":true,"start":540},"isPaused":false,"isSetUp":true,"lockedCount":6,"move":"squats","programID":"legs-first","readsAloud":false,"runs":{"legs-first":{"index":3,"lastDay":"2027-02-04","sets":1}},"setSize":15,"warnsAtOneMinute":true,"wasAskedToRate":true},"version":1}"#
        static let bank = #"{"value":{"granted":10,"isSkip":false,"needsTimer":false,"round":1,"startedAt":800000000,"used":4},"version":1}"#
        static let history = #"{"value":{"days":{"2027-02-03":{"done":{"plank":40,"pushUps":20},"minutes":30}}},"version":1}"#
        static let halfSet = #"{"value":{"at":800000000,"count":7,"move":"pushUps"},"version":1}"#
    }

    private func read<Value: Codable>(_ text: String, as type: Value.Type = Value.self) throws -> Value { try XCTUnwrap(SavedData<Value>.read(Data(text.utf8))) }

    private func text(_ value: some Codable) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return String(decoding: try encoder.encode(SavedData(value: value)), as: UTF8.self)
    }

    func testVersion1OpensWithNothingLost() throws {
        let settings = try read(Version1.settings, as: Settings.self), bank = try read(Version1.bank, as: TimeBank.self), history = try read(Version1.history, as: History.self)
        XCTAssertEqual([settings.setSize, settings.lockedCount], [15, 6])
        XCTAssertEqual(settings.hours, LockHours(isOn: true, days: [2, 3, 4], start: 540, end: 1020))
        XCTAssertEqual(settings.program?.id, "legs-first")
        XCTAssertEqual(settings.runs["legs-first"]?.position(on: "2027-02-05", in: Program.all[0]).index, 4)
        XCTAssertEqual(bank.minutesLeft, 6)
        XCTAssertEqual(history.days["2027-02-03"]?.done, [.pushUps: 20, .plank: 40])
        XCTAssertEqual(try read(Version1.halfSet, as: HalfSet.self).count, 7)
    }

    /// Fails as soon as anyone changes what is saved, so it can't happen by accident.
    func testTheShapeOfSavedDataHasNotChanged() throws {
        XCTAssertEqual(try text(read(Version1.settings, as: Settings.self)), Version1.settings)
        XCTAssertEqual(try text(read(Version1.bank, as: TimeBank.self)), Version1.bank)
        XCTAssertEqual(try text(read(Version1.history, as: History.self)), Version1.history)
        XCTAssertEqual(try text(read(Version1.halfSet, as: HalfSet.self)), Version1.halfSet)
        XCTAssertEqual(SavedDataVersion.now, 1)
    }

    func testAMissingOrUnknownPieceNeverErasesTheRest() throws {
        let old = try read(#"{"version":1,"value":{"setSize":20,"isSetUp":true,"move":"handstand","lockedCount":4}}"#, as: Settings.self)
        XCTAssertEqual([old.setSize, old.lockedCount], [20, 4])
        XCTAssertEqual(old.move, .pushUps)
        XCTAssertTrue(old.readsAloud)
        XCTAssertFalse(old.hours.isOn, "without saved hours the apps lock around the clock")
        let history = try read(#"{"version":2,"value":{"days":{"2027-02-03":{"done":{"handstand":9,"pushUps":20},"minutes":30,"mood":"good"}}}}"#, as: History.self)
        XCTAssertEqual(history.days["2027-02-03"], History.Entry(minutes: 30, done: [.pushUps: 20]))
    }

    func testHistoryAsATable() {
        var history = History()
        history.add(.plank, amount: 40, minutes: 10, on: "2027-02-04")
        history.add(.pushUps, amount: 20, minutes: 20, on: "2027-02-03")
        XCTAssertEqual(history.table(), """
        "Day","Minutes earned","Push-ups","Squats","Lunges","Jumping jacks","Sit-ups","Plank, seconds"\r
        2027-02-03,20,20,0,0,0,0,0\r
        2027-02-04,10,0,0,0,0,0,40\r

        """)
        var english = Calendar(identifier: .gregorian)
        english.locale = Locale(identifier: "en_US")
        XCTAssertTrue(history.table(hours: LockHours(isOn: true), calendar: english).hasSuffix("0,40\r\n\"Lock hours\",\"Mon Tue Wed Thu Fri\",09:00,17:00\r\n"))
    }
}
