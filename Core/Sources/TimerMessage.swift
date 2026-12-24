import Foundation

/// The name given to each timer report, such as "3.7" for minute 7 of the third timer.
struct TimerMessage: Equatable {
    var round: Int, minute: Int

    init(round: Int, minute: Int) { self.round = round; self.minute = minute }

    init?(name: String) {
        let parts = name.split(separator: ".").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        self.init(round: parts[0], minute: parts[1])
    }

    var name: String { "\(round).\(minute)" }
}
