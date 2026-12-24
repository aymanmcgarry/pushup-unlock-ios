import Foundation

/// The six exercises. Push-ups are free, the other five come with the monthly plan.
enum Move: String, Codable, CaseIterable, Identifiable {
    case pushUps, squats, lunges, jumpingJacks, sitUps, plank

    var id: String { rawValue }
    var isFree: Bool { self == .pushUps }
    /// The plank is held for a time, everything else is counted.
    var isHeld: Bool { self == .plank }

    var title: String {
        switch self {
        case .pushUps: String(localized: "Push-ups")
        case .squats: String(localized: "Squats")
        case .lunges: String(localized: "Lunges")
        case .jumpingJacks: String(localized: "Jumping jacks")
        case .sitUps: String(localized: "Sit-ups")
        case .plank: String(localized: "Plank")
        }
    }

    /// The name in the middle of a sentence. German keeps the capital letter.
    var titleInside: String { Bundle.main.preferredLocalizations.first?.hasPrefix("de") == true ? title : title.lowercased() }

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
        case .pushUps: amount == 1 ? String(localized: "1 push-up") : String(localized: "\(amount) push-ups")
        case .squats: amount == 1 ? String(localized: "1 squat") : String(localized: "\(amount) squats")
        case .lunges: amount == 1 ? String(localized: "1 lunge") : String(localized: "\(amount) lunges")
        case .jumpingJacks: amount == 1 ? String(localized: "1 jumping jack") : String(localized: "\(amount) jumping jacks")
        case .sitUps: amount == 1 ? String(localized: "1 sit-up") : String(localized: "\(amount) sit-ups")
        case .plank: String(localized: "\(amount)-second plank")
        }
    }

    /// The words on a button that starts a set. Whole sentences, because other languages order the words differently.
    func call(_ amount: Int) -> String {
        switch self {
        case .pushUps: String(localized: "Do \(amount) push-ups")
        case .squats: String(localized: "Do \(amount) squats")
        case .lunges: String(localized: "Do \(amount) lunges")
        case .jumpingJacks: String(localized: "Do \(amount) jumping jacks")
        case .sitUps: String(localized: "Do \(amount) sit-ups")
        case .plank: String(localized: "Hold a \(amount)-second plank")
        }
    }

    /// The words on a button that adds another set.
    func more(_ amount: Int) -> String { isHeld ? String(localized: "Hold \(amount) more") : String(localized: "Do \(amount) more") }

    var placing: String {
        switch self {
        case .pushUps: String(localized: "Face the phone")
        case .squats, .lunges, .jumpingJacks: String(localized: "Face the phone, whole body in view")
        case .sitUps, .plank: String(localized: "Turn sideways to the phone")
        }
    }

    /// What to say when the camera has lost the person.
    var lostTitle: String {
        switch self {
        case .pushUps: String(localized: "I can’t see your elbows")
        case .squats, .lunges, .jumpingJacks: String(localized: "I can’t see your legs")
        case .sitUps, .plank: String(localized: "I can’t see your hips")
        }
    }

    /// What to change when a repetition didn't count. Short, because it is also said out loud.
    func fix(_ miss: SetCounter.Miss) -> String {
        switch (self, miss) {
        case (.pushUps, .notBackUp): String(localized: "Push all the way up")
        case (.squats, .notBackUp), (.lunges, .notBackUp): String(localized: "Stand all the way up")
        case (.jumpingJacks, .tooShallow): String(localized: "Hands up, feet apart")
        case (.jumpingJacks, .notBackUp): String(localized: "Hands down, feet together")
        case (.sitUps, .tooShallow): String(localized: "Sit all the way up")
        case (.sitUps, .notBackUp): String(localized: "Lie all the way back")
        default: String(localized: "Go lower")
        }
    }
}
