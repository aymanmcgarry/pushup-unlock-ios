import Foundation

/// When the apps lock: always, or only at set times, such as 9 to 5 on weekdays.
struct LockHours: Codable, Equatable {
    /// Off means the apps are locked around the clock. The chosen times are kept for later.
    var isOn = false
    /// The days the lock starts on. 1 is Sunday, as in Apple's calendars.
    var days: Set<Int> = [2, 3, 4, 5, 6]
    /// Minutes after midnight. An end at or before the start is on the next day.
    var start = 9 * 60, end = 17 * 60

    /// How long the lock lasts each time. The same start and end is a whole day.
    var length: Int { end > start ? end - start : end - start + Self.day }
    static let day = 24 * 60

    func isLocking(at date: Date, calendar: Calendar = .current) -> Bool {
        guard isOn else { return true }
        let now = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        let today = now.weekday ?? 1, yesterday = today == 1 ? 7 : today - 1, minute = (now.hour ?? 0) * 60 + (now.minute ?? 0)
        if end > start { return days.contains(today) && minute >= start && minute < end }
        return days.contains(today) && minute >= start || days.contains(yesterday) && minute < end
    }

    /// The next moment the apps lock or open by the clock. Nothing when that never happens.
    func nextChange(after date: Date, calendar: Calendar = .current) -> Date? {
        guard isOn else { return nil }
        let isLocking = isLocking(at: date, calendar: calendar), midnight = calendar.startOfDay(for: date)
        let moments = (0...8).compactMap { calendar.date(byAdding: .day, value: $0, to: midnight) }.flatMap { day in
            [start, end].compactMap { calendar.date(bySettingHour: $0 / 60, minute: $0 % 60, second: 0, of: day) }
        }
        return moments.sorted().first { $0 > date && self.isLocking(at: $0, calendar: calendar) != isLocking }
    }

    /// The stretches of the day in which the phone should wake the timer add-on: one that begins or ends at each change.
    /// Apple wants at least 15 minutes, and none of these runs over midnight.
    var checks: [ClosedRange<Int>] {
        guard isOn else { return [] }
        return Set([start, end]).sorted().map { $0 < Self.day - 60 ? $0...($0 + 30) : ($0 - 30)...$0 }
    }

    /// Which of the day's 24 hours are locked, for the ring.
    var hoursOfTheDay: [Bool] {
        (0..<24).map { hour in
            let middle = hour * 60 + 30
            return !isOn || (end > start ? start < middle && end > middle : start < middle || end > middle)
        }
    }
}

extension LockHours {
    init(from decoder: Decoder) throws {
        let saved = try decoder.container(keyedBy: CodingKeys.self), usual = LockHours()
        isOn = saved.piece(.isOn, or: usual.isOn)
        days = Set(saved.piece(.days, or: usual.days).filter { (1...7).contains($0) })
        start = saved.piece(.start, or: usual.start)
        end = saved.piece(.end, or: usual.end)
        // Something unreadable must never open the apps for good.
        if days.isEmpty || !(0..<Self.day).contains(start) || !(0..<Self.day).contains(end) { self = LockHours() }
    }

    private enum CodingKeys: String, CodingKey { case isOn, days, start, end }

    func encode(to encoder: Encoder) throws {
        var saved = encoder.container(keyedBy: CodingKeys.self)
        try saved.encode(isOn, forKey: .isOn)
        try saved.encode(days.sorted(), forKey: .days)
        try saved.encode(start, forKey: .start)
        try saved.encode(end, forKey: .end)
    }
}
