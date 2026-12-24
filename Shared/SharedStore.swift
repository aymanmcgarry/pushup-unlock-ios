import FamilyControls
import Foundation

/// The one place the app and its three add-ons meet. Everything stays on the phone.
struct SharedStore {
    static let group = "group.app.palmsdown"
    static let main = SharedStore(UserDefaults(suiteName: group) ?? .standard)

    private let defaults: UserDefaults

    init(_ defaults: UserDefaults) { self.defaults = defaults }

    private func read<Value: Codable>(_ key: String) -> Value? {
        guard let data = defaults.data(forKey: key) else { return nil }
        if let value = SavedData<Value>.read(data) { return value }
        // Never write over something we couldn't read. A later update may be able to bring it back.
        defaults.set(data, forKey: key + ".unread")
        return nil
    }

    private func write<Value: Codable>(_ value: Value, _ key: String) {
        if let data = SavedData.write(value) { defaults.set(data, forKey: key) }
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

    /// The set that was left halfway, if there is one.
    var halfSet: HalfSet? {
        get { read("halfSet") }
        nonmutating set { if let newValue { write(newValue, "halfSet") } else { defaults.removeObject(forKey: "halfSet") } }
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
        for key in ["settings", "bank", "history", "selection", "askedForSet", "halfSet"] { defaults.removeObject(forKey: key); defaults.removeObject(forKey: key + ".unread") }
    }
}
