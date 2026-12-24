import FamilyControls
import Foundation

/// The one place the app and its three add-ons meet. Everything stays on the phone.
struct SharedStore {
    static let group = "group.app.lockinpushups"
    static let main = SharedStore(UserDefaults(suiteName: group) ?? .standard)

    private let defaults: UserDefaults

    init(_ defaults: UserDefaults) { self.defaults = defaults }

    private func read<Value: Decodable>(_ key: String) -> Value? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(Value.self, from: $0) }
    }

    private func write(_ value: some Encodable, _ key: String) {
        if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
    }

    var settings: Settings {
        get { read("settings") ?? Settings() }
        nonmutating set { write(newValue, "settings") }
    }

    var bank: TimeBank {
        get { read("bank") ?? TimeBank() }
        nonmutating set { write(newValue, "bank") }
    }

    var history: History {
        get { read("history") ?? History() }
        nonmutating set { write(newValue, "history") }
    }

    /// Which apps are locked. Apple hands these over as sealed tokens, without names.
    var selection: FamilyActivitySelection {
        get { read("selection") ?? FamilyActivitySelection() }
        nonmutating set { write(newValue, "selection") }
    }

    /// When the lock's main button was last tapped, so the app can go straight to the camera.
    var askedForSet: Date? {
        get { defaults.object(forKey: "askedForSet") as? Date }
        nonmutating set { defaults.set(newValue, forKey: "askedForSet") }
    }

    func eraseEverything() {
        for key in ["settings", "bank", "history", "selection", "askedForSet"] { defaults.removeObject(forKey: key) }
    }
}
