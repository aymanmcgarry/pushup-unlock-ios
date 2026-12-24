import Foundation

/// Four weeks that choose the move for each day. A new one opens on the first of every month.
struct Program: Identifiable, Equatable {
    struct Session: Equatable { let move: Move, sets: Int }

    /// The month it opens, like "2027-02".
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

    /// Each release must hold the next six months. See docs/programs.md.
    static let all = [
        Program("2027-02", "Legs First", "Squats and lunges, with a plank to rest them.",
                "S1 L1 K1 S1 L1 K1 P1", "S2 L1 K1 S2 L1 K1 P1", "S2 L2 K1 S2 L2 K1 P1", "S3 L2 K2 S2 L3 K2 P1"),
        Program("2027-03", "Hold Steady", "Planks most days. Sit-ups and push-ups between.",
                "K1 U1 K1 P1 K1 U1 S1", "K2 U1 K1 P1 K2 U1 S1", "K2 U2 K2 P1 K2 U1 L1", "K3 U2 K2 P2 K3 U2 L1"),
        Program("2027-04", "Quick Feet", "Jumping jacks to wake up, legs to finish.",
                "J1 S1 J1 L1 J1 S1 K1", "J1 S1 J2 L1 J1 S2 K1", "J2 S1 J2 L2 J2 S1 K1", "J3 S2 J2 L2 J3 S2 K1"),
        Program("2027-05", "Floor Work", "Everything here happens on the floor.",
                "U1 P1 K1 U1 P1 K1 U1", "U1 P2 K1 U2 P1 K1 U1", "U2 P2 K1 U2 P2 K2 U1", "U3 P2 K2 U2 P3 K2 U1"),
        Program("2027-06", "All Six", "All six moves, every single week.",
                "P1 S1 L1 J1 U1 K1 P1", "S2 L1 J1 U1 K2 P1 S1", "L2 J2 U1 K2 P2 S1 L1", "J2 U2 K2 P3 S2 L2 J1"),
        Program("2027-07", "Long Days", "Fewer moves, more sets of each.",
                "S2 S1 U2 U1 L2 L1 K1", "S3 S1 U3 U1 L3 L1 K1", "S3 S2 U3 U2 L3 L2 K2", "S4 S2 U4 U2 L4 L2 K2"),
    ]

    static func with(id: String?) -> Program? { all.first { $0.id == id } }

    /// The first program is always open, so a new subscriber has one to start with.
    func isOpen(on day: String) -> Bool { id <= day.prefix(7) || self == Self.all.first }
    func isNew(on day: String) -> Bool { id == day.prefix(7) }

    /// Newest open one first, then what is coming, soonest first.
    static func open(on day: String) -> [Program] { all.filter { $0.isOpen(on: day) }.reversed() }
    static func coming(on day: String) -> [Program] { all.filter { !$0.isOpen(on: day) } }

    /// "February"
    var month: String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")
        return calendar.monthSymbols[Int(id.suffix(2))! - 1]
    }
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
