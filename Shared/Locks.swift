import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

/// Puts the locks on and off and runs the timer, with Apple's Screen Time tools.
enum Locks {
    private static let shields = ManagedSettingsStore(named: ManagedSettingsStore.Name("locks"))
    static let timer = DeviceActivityName("earned")
    /// Apple allows a timer to run for at most a week.
    static let longestTimer: TimeInterval = 6 * 24 * 60 * 60
    /// Apple's limit for apps picked one by one. Whole categories don't count toward it.
    static let mostSingleApps = 50

    /// Makes the locks match what is saved.
    static func refresh(_ store: SharedStore = .main) {
        let settings = store.settings
        guard settings.isSetUp, !settings.isPaused, !store.bank.isRunning else { return open() }
        let selection = store.selection
        shields.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        shields.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
        shields.shield.applicationCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
        shields.shield.webDomainCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
    }

    static func open() {
        shields.shield.applications = nil
        shields.shield.webDomains = nil
        shields.shield.applicationCategories = nil
        shields.shield.webDomainCategories = nil
    }

    /// Asks the phone to report as locked apps are used. Call after every change to the bank's minutes.
    static func startTimer(_ store: SharedStore = .main, now: Date = .now) throws {
        let bank = store.bank, selection = store.selection
        guard bank.isOpen else { return DeviceActivityCenter().stopMonitoring([timer]) }
        let events = Dictionary(uniqueKeysWithValues: bank.reportingMinutes.map { minute in
            (DeviceActivityEvent.Name(TimerMessage(round: bank.round, minute: minute).name),
             DeviceActivityEvent(applications: selection.applicationTokens, categories: selection.categoryTokens, webDomains: selection.webDomainTokens,
                                 threshold: DateComponents(hour: minute / 60, minute: minute % 60), includesPastActivity: false))
        })
        let parts: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        let schedule = DeviceActivitySchedule(intervalStart: Calendar.current.dateComponents(parts, from: now),
                                              intervalEnd: Calendar.current.dateComponents(parts, from: now.addingTimeInterval(longestTimer)), repeats: false)
        try DeviceActivityCenter().startMonitoring(timer, during: schedule, events: events)
    }
}
