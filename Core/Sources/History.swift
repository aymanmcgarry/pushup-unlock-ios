import Foundation

/// What was done each day. Kept on the phone only.
struct History: Codable, Equatable {
    struct Entry: Codable, Equatable { var minutes = 0; var done: [Move: Int] = [:] }
    struct Bar: Equatable, Identifiable { var id: String; var label: String; var minutes: Int; var isToday: Bool }

    private(set) var days: [String: Entry] = [:]

    mutating func add(_ move: Move, amount: Int, minutes: Int, on day: String) {
        days[day, default: Entry()].minutes += minutes
        days[day, default: Entry()].done[move, default: 0] += amount
    }

    func week(endingOn today: Date, calendar: Calendar = .current) -> [Bar] {
        (0..<7).reversed().compactMap { back in
            guard let date = calendar.date(byAdding: .day, value: -back, to: today) else { return nil }
            let key = Day.key(date, calendar: calendar)
            let name = calendar.shortWeekdaySymbols[calendar.component(.weekday, from: date) - 1]
            return Bar(id: key, label: back == 0 ? String(localized: "Today") : name, minutes: days[key]?.minutes ?? 0, isToday: back == 0)
        }
    }

    /// Totals for the same seven days, largest first.
    func weekTotals(endingOn today: Date, calendar: Calendar = .current) -> [(move: Move, amount: Int)] {
        var totals: [Move: Int] = [:]
        for bar in week(endingOn: today, calendar: calendar) {
            for (move, amount) in days[bar.id]?.done ?? [:] { totals[move, default: 0] += amount }
        }
        return Move.allCases.compactMap { move in totals[move].map { (move, $0) } }.sorted { $0.amount > $1.amount }
    }
}
