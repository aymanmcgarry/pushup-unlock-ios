import Foundation

/// The six exercises. Push-ups are free, the other five come with the one-time purchase.
enum Move: String, Codable, CaseIterable, Identifiable {
    case pushUps, squats, lunges, jumpingJacks, sitUps, plank

    var id: String { rawValue }
    var isFree: Bool { self == .pushUps }
    /// The plank is held for a time, everything else is counted.
    var isHeld: Bool { self == .plank }

    var title: String {
        switch self {
        case .pushUps: "Push-ups"
        case .squats: "Squats"
        case .lunges: "Lunges"
        case .jumpingJacks: "Jumping jacks"
        case .sitUps: "Sit-ups"
        case .plank: "Plank"
        }
    }

    /// How much of this move earns one minute: repetitions, or seconds for the plank.
    var amountPerMinute: Int {
        switch self {
        case .jumpingJacks: 2
        case .plank: 4
        default: 1
        }
    }

    func amount(forMinutes minutes: Int) -> Int { minutes * amountPerMinute }

    /// "10 push-ups", "1 lunge", "40-second plank"
    func phrase(_ amount: Int) -> String {
        switch self {
        case .plank: "\(amount)-second plank"
        default: "\(amount) \(amount == 1 ? String(title.lowercased().dropLast()) : title.lowercased())"
        }
    }

    /// The words on a button that starts a set.
    func call(_ amount: Int) -> String { (isHeld ? "Hold a " : "Do ") + phrase(amount) }

    var placing: String {
        switch self {
        case .pushUps: "Face the phone"
        case .squats, .lunges, .jumpingJacks: "Face the phone, whole body in view"
        case .sitUps, .plank: "Turn sideways to the phone"
        }
    }

    /// What to say when the camera has lost the person.
    var lostTitle: String {
        switch self {
        case .pushUps: "I can’t see your elbows"
        case .squats, .lunges, .jumpingJacks: "I can’t see your legs"
        case .sitUps, .plank: "I can’t see your hips"
        }
    }
}
