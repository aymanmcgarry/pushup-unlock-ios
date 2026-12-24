import Foundation

/// The minutes that have been earned and used. The app adds to it; the timer add-on takes from it.
struct TimeBank: Codable, Equatable {
    /// Minutes handed out when the phone's timer was last started.
    private(set) var granted = 0
    /// How many of those have been used in locked apps.
    private(set) var used = 0
    /// Goes up every time the timer is restarted, so late messages from an old timer are ignored.
    private(set) var round = 0
    private(set) var startedAt: Date?
    private(set) var ranOutAt: Date?
    /// The day ("2026-12-24") the daily skip was last used.
    private(set) var skipDay: String?
    /// True while the minutes left came from the daily skip.
    private(set) var isSkip = false

    var minutesLeft: Int { max(0, granted - used) }
    var isOpen: Bool { minutesLeft > 0 }
    /// Set when the phone refused to start its timer. The apps must stay locked until it runs.
    var needsTimer = false
    var isRunning: Bool { isOpen && !needsTimer }

    static let skipMinutes = 5

    mutating func add(minutes: Int, now: Date) {
        restart(with: minutesLeft + minutes, now: now)
        isSkip = false
    }

    func canSkip(on day: String) -> Bool { skipDay != day && !isOpen }

    @discardableResult
    mutating func skip(on day: String, now: Date) -> Bool {
        guard canSkip(on: day) else { return false }
        skipDay = day
        restart(with: Self.skipMinutes, now: now)
        isSkip = true
        return true
    }

    enum TimerResult: Equatable { case ignore, running(minutesLeft: Int), timeUp, restartTimer }

    /// The phone's timer says this many minutes of locked apps have been used.
    mutating func timerReached(minute: Int, round: Int, now: Date) -> TimerResult {
        guard round == self.round, isOpen, minute > used, let startedAt else { return .ignore }
        // The timer sometimes fires far too early. Nobody can use 10 minutes in 1 minute, so trust the clock.
        let possible = Int((now.timeIntervalSince(startedAt) + 20) / 60)
        guard minute <= possible else {
            used = min(max(used, possible), granted - 1)
            restart(with: minutesLeft, now: now)
            return .restartTimer
        }
        used = min(minute, granted)
        guard isOpen else {
            ranOutAt = now
            isSkip = false
            return .timeUp
        }
        return .running(minutesLeft: minutesLeft)
    }

    /// Starts the timer again with whatever is left.
    mutating func restartTimer(now: Date) { restart(with: minutesLeft, now: now) }

    /// Takes the remaining minutes away, for when the phone can't run the timer.
    mutating func empty() { restart(with: 0, now: startedAt ?? .distantPast) }

    private mutating func restart(with minutes: Int, now: Date) {
        granted = minutes
        used = 0
        round += 1
        startedAt = now
        ranOutAt = nil
    }

    /// The minutes at which the timer should report. Every minute, unless there are very many.
    var reportingMinutes: [Int] {
        guard granted > 0 else { return [] }
        let step = max(1, Int((Double(granted) / 60).rounded(.up)))
        var minutes = Set(stride(from: step, through: granted, by: step))
        minutes.insert(granted)
        if granted > 1 { minutes.insert(granted - 1) }
        return minutes.sorted()
    }
}

extension TimeBank {
    init(from decoder: Decoder) throws {
        let saved = try decoder.container(keyedBy: CodingKeys.self)
        granted = saved.piece(.granted, or: 0)
        used = saved.piece(.used, or: 0)
        round = saved.piece(.round, or: 0)
        startedAt = saved.piece(.startedAt, or: nil)
        ranOutAt = saved.piece(.ranOutAt, or: nil)
        skipDay = saved.piece(.skipDay, or: nil)
        isSkip = saved.piece(.isSkip, or: false)
        needsTimer = saved.piece(.needsTimer, or: false)
    }
}

enum Day {
    /// "2026-12-24" in the phone's own time zone. Always the same kind of year, so switching the phone's calendar loses nothing.
    static func key(_ date: Date, calendar: Calendar = .current) -> String {
        var days = Calendar(identifier: .gregorian)
        days.timeZone = calendar.timeZone
        let parts = days.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}
