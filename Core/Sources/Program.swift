import Foundation

/// Four weeks that choose the move for each day. A new one comes with an app update every month.
struct Program: Identifiable, Equatable {
    struct Session: Equatable { let move: Move, sets: Int }

    /// Saved on the phone, so it never changes once released.
    let id: String
    let name: String
    let line: String
    let weeks: [[Session]]

    var sessions: [Session] { weeks.flatMap { $0 } }

    /// Weeks are written as one letter and one number for each day: S2 is two sets of squats.
    init(_ id: String, _ name: String.LocalizationValue, _ line: String.LocalizationValue, _ weeks: String...) {
        let letters: [Character: Move] = ["P": .pushUps, "S": .squats, "L": .lunges, "J": .jumpingJacks, "U": .sitUps, "K": .plank]
        self.id = id
        self.name = String(localized: name)
        self.line = String(localized: line)
        self.weeks = weeks.map { week in week.split(separator: " ").map { Session(move: letters[$0.first!]!, sets: Int($0.dropFirst())!) } }
    }

    /// What this version contains, oldest first. Each monthly update adds the next one with tools/programs.py.
    static let all = [
        Program("legs-first", "Legs First", "Squats and lunges, with a plank to rest them.",
                "S1 L1 K1 S1 L1 K1 P1", "S2 L1 K1 S2 L1 K1 P1", "S2 L2 K1 S2 L2 K1 P1", "S3 L2 K2 S2 L3 K2 P1"),
    ]

    static func with(id: String?) -> Program? { all.first { $0.id == id } }
    static var newestFirst: [Program] { all.reversed() }
    var isNewest: Bool { self == Self.all.last }
}

/// How far someone is in a program. It waits for them: a missed day moves nothing.
struct ProgramRun: Codable, Equatable {
    private var index = 0
    private var sets = 0
    private var lastDay: String?

    /// The session to do on a day. A finished session stays until the next day.
    func position(on day: String, in program: Program) -> (index: Int, sets: Int) {
        let isDone = sets >= program.sessions[index].sets
        return isDone && lastDay != day && index + 1 < program.sessions.count ? (index + 1, 0) : (index, sets)
    }

    func session(on day: String, in program: Program) -> Program.Session { program.sessions[position(on: day, in: program).index] }

    /// Sessions fully done.
    func finished(in program: Program) -> Int { index + (sets >= program.sessions[index].sets ? 1 : 0) }
    func isComplete(in program: Program) -> Bool { finished(in: program) == program.sessions.count }

    mutating func addSet(on day: String, in program: Program) {
        (index, sets) = position(on: day, in: program)
        sets += 1
        lastDay = day
    }
}

extension ProgramRun {
    init(from decoder: Decoder) throws {
        let saved = try decoder.container(keyedBy: CodingKeys.self)
        index = saved.piece(.index, or: 0)
        sets = saved.piece(.sets, or: 0)
        lastDay = saved.piece(.lastDay, or: nil)
    }
}
