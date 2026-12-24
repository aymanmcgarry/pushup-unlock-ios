import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

/// Puts the locks on and off and runs the timer, with Apple's Screen Time tools.
enum Locks {
    private static let shields = ManagedSettingsStore(named: ManagedSettingsStore.Name("locks"))
    static let timer = DeviceActivityName("earned")
    /// Wake the timer add-on when the lock hours start and end.
    static let hours = [DeviceActivityName("hours1"), DeviceActivityName("hours2")]
    /// Apple allows a timer to run for at most a week.
    static let longestTimer: TimeInterval = 6 * 24 * 60 * 60
    /// Apple's limit for apps picked one by one. Whole categories don't count toward it.
    static let mostSingleApps = 50

    /// Makes the locks match what is saved.
    static func refresh(_ store: SharedStore = .main, now: Date = .now) {
        guard store.settings.shouldLock(bank: store.bank, at: now) else { return open() }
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

    /// The lock hours just started or ended. Earned minutes only run down inside them, so the timer stops and starts too.
    static func hoursChanged(_ store: SharedStore = .main, now: Date = .now) {
        var bank = store.bank
        if store.settings.hours.isLocking(at: now), bank.isOpen, bank.needsTimer || !DeviceActivityCenter().activities.contains(timer) {
            bank.restartTimer(now: now)
            bank.needsTimer = false
            store.bank = bank
            do { try startTimer(store, now: now) } catch {
                // The minutes are kept, and the app offers to try again.
                bank.needsTimer = true
                store.bank = bank
            }
        } else if !store.settings.hours.isLocking(at: now) {
            DeviceActivityCenter().stopMonitoring([timer])
        }
        refresh(store, now: now)
    }

    /// Asks the phone to wake the timer add-on every day when the lock hours start and end.
    static func startHours(_ store: SharedStore = .main) throws {
        let center = DeviceActivityCenter()
        center.stopMonitoring(hours)
        func time(_ minutes: Int) -> DateComponents { DateComponents(hour: minutes / 60, minute: minutes % 60, second: 0) }
        for (name, check) in zip(hours, store.settings.hours.checks) {
            try center.startMonitoring(name, during: DeviceActivitySchedule(intervalStart: time(check.lowerBound), intervalEnd: time(check.upperBound), repeats: true))
        }
    }

    /// Asks the phone to report as locked apps are used. Call after every change to the bank's minutes.
    /// Outside the lock hours the timer stays off, and the minutes wait.
    static func startTimer(_ store: SharedStore = .main, now: Date = .now) throws {
        let bank = store.bank, selection = store.selection
        guard bank.isOpen, store.settings.hours.isLocking(at: now) else { return DeviceActivityCenter().stopMonitoring([timer]) }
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
