import FamilyControls
import Foundation

/// What the app needs from the phone's Screen Time. Tests use a stand-in, because locks can't run in a simulator.
@MainActor
protocol ScreenTime {
    var isAllowed: Bool { get }
    func ask() async -> Bool
    func refreshLocks()
    func startTimer() throws
}

struct PhoneScreenTime: ScreenTime {
    var isAllowed: Bool { AuthorizationCenter.shared.authorizationStatus == .approved }

    func ask() async -> Bool {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            return true
        } catch { return false }
    }

    func refreshLocks() { Locks.refresh() }
    func startTimer() throws { try Locks.startTimer() }
}
