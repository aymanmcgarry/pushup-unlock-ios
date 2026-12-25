import DeviceActivity
import FamilyControls
import Foundation

/// What the app needs from the phone's Screen Time. Tests use a stand-in, because locks can't run in a simulator.
@MainActor
protocol ScreenTime {
    var isAllowed: Bool { get }
    /// True while Apple has never asked this person.
    var isNew: Bool { get }
    func ask() async -> Bool
    func refreshLocks()
    func startTimer() throws
    /// False when the phone has dropped the timer, as it does when access is taken away.
    var isTimerRunning: Bool { get }
    /// Has the phone wake the add-on when the lock hours start and end, or stops that when there are none.
    func startHours() throws
    var areHoursRunning: Bool { get }
}

struct PhoneScreenTime: ScreenTime {
    var isAllowed: Bool { AuthorizationCenter.shared.authorizationStatus == .approved }
    var isNew: Bool { AuthorizationCenter.shared.authorizationStatus == .notDetermined }

    func ask() async -> Bool {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            return true
        } catch { return false }
    }

    func refreshLocks() { Locks.refresh() }
    func startTimer() throws { try Locks.startTimer() }
    var isTimerRunning: Bool { DeviceActivityCenter().activities.contains(Locks.timer) }
    func startHours() throws { try Locks.startHours() }
    var areHoursRunning: Bool { !DeviceActivityCenter().activities.filter(Locks.hours.contains).isEmpty }
}
