import XCTest
@testable import PalmsDownCore

final class ProgramTests: XCTestCase {
    private let first = Program.all[0]
    private func day(_ number: Int) -> String { String(format: "2027-02-%02d", number) }

    func testEachProgramIsFourFullWeeksAndNew() {
        XCTAssertFalse(Program.all.isEmpty, "someone who pays always has one")
        for program in Program.all {
            XCTAssertEqual(program.weeks.map(\.count), [7, 7, 7, 7], program.name)
            XCTAssertTrue(program.sessions.allSatisfy { (1...4).contains($0.sets) }, program.name)
            XCTAssertGreaterThanOrEqual(program.sessions.filter { !$0.move.isFree }.count, 15, "\(program.name) must use the paid moves")
        }
        XCTAssertEqual(Set(Program.all.map(\.id)).count, Program.all.count)
        XCTAssertEqual(Set(Program.all.map(\.name)).count, Program.all.count)
        XCTAssertEqual(Set(Program.all.map { $0.sessions.map { "\($0.move)\($0.sets)" }.joined() }).count, Program.all.count, "each must be new")
    }

    func testOneSessionADayAndMissedDaysWait() {
        var run = ProgramRun()
        run.addSet(on: day(1), in: first)
        run.addSet(on: day(1), in: first)
        XCTAssertEqual(run.finished(in: first), 1, "extra sets don't use up tomorrow")
        XCTAssertEqual(run.position(on: day(1), in: first).index, 0)
        XCTAssertEqual(run.session(on: day(9), in: first), first.sessions[1])
        run.addSet(on: day(9), in: first)
        XCTAssertEqual(run.finished(in: first), 2)
    }

    func testAHalfDoneSessionGoesOnTheNextDay() {
        var run = ProgramRun()
        for number in 1...7 { run.addSet(on: day(number), in: first) }
        XCTAssertEqual(first.sessions[7].sets, 2)
        run.addSet(on: day(8), in: first)
        XCTAssertEqual(run.finished(in: first), 7)
        XCTAssertTrue(run.position(on: day(9), in: first) == (7, 1))
        run.addSet(on: day(9), in: first)
        XCTAssertEqual(run.finished(in: first), 8)
    }

    func testTheProgramChoosesTheMoveUntilItIsFinished() throws {
        for program in Program.all {
            var settings = Settings(), number = 0
            settings.programID = program.id
            for session in program.sessions {
                number += 1
                let today = "day-\(number)"
                for _ in 0..<session.sets {
                    XCTAssertEqual(settings.move(on: today), session.move)
                    settings.runs[program.id, default: ProgramRun()].addSet(on: today, in: program)
                }
            }
            XCTAssertNil(settings.program, "a finished program lets go")
            XCTAssertEqual(settings.move(on: "after"), .pushUps)
            XCTAssertEqual(try JSONDecoder().decode(Settings.self, from: JSONEncoder().encode(settings)), settings)
        }
    }

    func testWithoutTheCameraProgramsStepAside() {
        var settings = Settings()
        settings.programID = first.id
        settings.countsWithoutCamera = true
        XCTAssertEqual(settings.move(on: day(1)), .pushUps)
    }
}
