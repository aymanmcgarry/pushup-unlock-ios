import DeviceActivity
import Foundation
import UserNotifications

/// Runs by itself in the background when minutes of locked apps have been used.
final class TimerMonitor: DeviceActivityMonitor {
    private let store = SharedStore.main

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
        guard activity == Locks.timer, let message = TimerMessage(name: event.rawValue) else { return }
        var bank = store.bank
        let result = bank.timerReached(minute: message.minute, round: message.round, now: .now)
        store.bank = bank
        switch result {
        case .running(minutesLeft: 1) where store.settings.warnsAtOneMinute: warn()
        case .timeUp: Locks.refresh(store)
        case .restartTimer: startAgain()
        case .running, .ignore: break
        }
    }

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        checkHours(activity)
    }

    /// The phone may wake us a few seconds early, so look at the time half a minute from now.
    private func checkHours(_ activity: DeviceActivityName) {
        if Locks.hours.contains(activity) { Locks.hoursChanged(store, now: .now.addingTimeInterval(30)) }
    }

    /// The timer can run for six days at most. If minutes are still left then, it starts again.
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        checkHours(activity)
        var bank = store.bank
        // Restarting a timer also ends the old one, which lands here too early and must be ignored.
        guard activity == Locks.timer, bank.isOpen, let started = bank.startedAt,
              Date.now.timeIntervalSince(started) > Locks.longestTimer - 120 else { return }
        bank.restartTimer(now: .now)
        store.bank = bank
        startAgain()
    }

    /// If the phone refuses to run the timer, lock rather than leave the apps open for good.
    private func startAgain() {
        do { try Locks.startTimer(store) } catch {
            var bank = store.bank
            bank.empty()
            store.bank = bank
            Locks.refresh(store)
        }
    }

    private func warn() {
        let note = UNMutableNotificationContent()
        note.title = String(localized: "1 minute left")
        note.body = String(localized: "Your apps lock again soon.")
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "oneMinute", content: note, trigger: nil))
    }
}
