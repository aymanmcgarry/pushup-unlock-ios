import Foundation

/// The person's choices. Only the app writes these; the add-ons read them.
struct Settings: Codable, Equatable {
    static let setSizes = [5, 10, 15, 20]

    /// Minutes earned by one set, which is also the number of push-ups in it.
    var setSize = 10
    var move = Move.pushUps
    var isSetUp = false
    var isPaused = false
    var warnsAtOneMinute = false
    var countsWithoutCamera = false
    var readsAloud = true
    /// How many apps, categories and sites are locked.
    var lockedCount = 0
    /// False when a whole category is locked, because then the number of apps isn't known.
    var countsApps = true

    /// Without the camera only push-ups can be counted, by touch.
    var moveInUse: Move { countsWithoutCamera ? .pushUps : move }
    var amount: Int { moveInUse.amount(forMinutes: setSize) }

    var lockedPhrase: String { countsApps && lockedCount > 0 ? (lockedCount == 1 ? "Your 1 app is" : "Your \(lockedCount) apps are") : "Your apps are" }
}

/// The words on the lock, which Apple draws. Both the lock and its buttons read this, so they always agree.
struct LockFace: Equatable {
    enum Second: Equatable { case skip, close }
    var title: String, text: String, button: String, second: Second

    var secondButton: String { second == .skip ? "Skip once today" : "Close" }

    init(settings: Settings, bank: TimeBank, now: Date, calendar: Calendar = .current) {
        let phrase = settings.moveInUse.phrase(settings.amount), verb = settings.moveInUse.isHeld ? "Hold a" : "Do"
        button = settings.moveInUse.call(settings.amount)
        if let ranOut = bank.ranOutAt, now.timeIntervalSince(ranOut) < 120 {
            title = "Time’s up"
            text = "\(verb) \(phrase) for\n\(settings.setSize) more minutes."
            second = .close
        } else {
            title = "This app is locked"
            text = "\(verb) \(phrase) to open it\nfor \(settings.setSize) minutes."
            second = bank.canSkip(on: Day.key(now, calendar: calendar)) ? .skip : .close
        }
    }
}
