import Foundation

/// What was done each day. Kept on the phone only.
struct History: Codable, Equatable {
    struct Entry: Codable, Equatable { var minutes = 0; var done: [Move: Int] = [:] }
    /// The label is short, for under the bar. The name is for a sentence.
    struct Bar: Equatable, Identifiable { var id: String; var label: String; var name: String; var minutes: Int; var isToday: Bool }

    private(set) var days: [String: Entry] = [:]

    mutating func add(_ move: Move, amount: Int, minutes: Int, on day: String) {
        days[day, default: Entry()].minutes += minutes
        days[day, default: Entry()].done[move, default: 0] += amount
    }

    func week(endingOn today: Date, calendar: Calendar = .current) -> [Bar] {
        (0..<7).reversed().compactMap { back in
            guard let date = calendar.date(byAdding: .day, value: -back, to: today) else { return nil }
            let key = Day.key(date, calendar: calendar)
            let weekday = calendar.component(.weekday, from: date) - 1, today = String(localized: "Today")
            return Bar(id: key, label: back == 0 ? today : calendar.shortWeekdaySymbols[weekday], name: back == 0 ? today.lowercased() : calendar.weekdaySymbols[weekday], minutes: days[key]?.minutes ?? 0, isToday: back == 0)
        }
    }

    /// The day with the most minutes. Nothing in an empty week.
    func bestDay(endingOn today: Date, calendar: Calendar = .current) -> Bar? {
        week(endingOn: today, calendar: calendar).filter { $0.minutes > 0 }.max { $0.minutes < $1.minutes }
    }

    /// Totals for the same seven days, largest first.
    func weekTotals(endingOn today: Date, calendar: Calendar = .current) -> [(move: Move, amount: Int)] {
        var totals: [Move: Int] = [:]
        for bar in week(endingOn: today, calendar: calendar) {
            for (move, amount) in days[bar.id]?.done ?? [:] { totals[move, default: 0] += amount }
        }
        return Move.allCases.compactMap { move in totals[move].map { (move, $0) } }.sorted { $0.amount > $1.amount }
    }

    /// Days in a row with at least one set. Today only adds to it, so the number doesn't fall to zero every midnight.
    func daysInARow(endingOn today: Date, calendar: Calendar = .current) -> Int {
        func hasASet(_ back: Int) -> Bool {
            guard let date = calendar.date(byAdding: .day, value: -back, to: today) else { return false }
            return (days[Day.key(date, calendar: calendar)]?.minutes ?? 0) > 0
        }
        var back = 1
        while hasASet(back) { back += 1 }
        return back - 1 + (hasASet(0) ? 1 : 0)
    }

    var isEmpty: Bool { days.isEmpty }

    /// Every day as a table that Numbers, Excel and Google Sheets open. Chosen lock hours come last.
    func table(hours: LockHours = LockHours(), calendar: Calendar = .current) -> String {
        func cell(_ text: String) -> String { "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        let titles = [String(localized: "Day"), String(localized: "Minutes earned")] + Move.allCases.map { $0.isHeld ? String(localized: "Plank, seconds") : $0.title }
        let rows = days.keys.sorted().map { day in ([day, "\(days[day]!.minutes)"] + Move.allCases.map { "\(days[day]!.done[$0] ?? 0)" }).joined(separator: ",") }
        func clock(_ minutes: Int) -> String { String(format: "%02d:%02d", minutes / 60, minutes % 60) }
        let lockHours = hours.isOn ? [([String(localized: "Lock hours"), hours.days.sorted().map { calendar.shortWeekdaySymbols[$0 - 1] }.joined(separator: " ")].map(cell) + [clock(hours.start), clock(hours.end)]).joined(separator: ",")] : []
        return ([titles.map(cell).joined(separator: ",")] + rows + lockHours).joined(separator: "\r\n") + "\r\n"
    }
}

// Moves are saved by name, and one this version doesn't know is skipped instead of losing the day.
extension History.Entry {
    private enum CodingKeys: String, CodingKey { case minutes, done }

    init(from decoder: Decoder) throws {
        let saved = try decoder.container(keyedBy: CodingKeys.self)
        minutes = saved.piece(.minutes, or: 0)
        for (name, amount) in saved.piece(.done, or: [String: Int]()) { if let move = Move(rawValue: name) { done[move] = amount } }
    }

    func encode(to encoder: Encoder) throws {
        var saved = encoder.container(keyedBy: CodingKeys.self)
        try saved.encode(minutes, forKey: .minutes)
        try saved.encode(Dictionary(uniqueKeysWithValues: done.map { ($0.key.rawValue, $0.value) }), forKey: .done)
    }
}
