import Foundation
import ManagedSettings

/// Answers the two buttons on the lock.
final class LockButtonHandler: ShieldActionDelegate {
    private let store = SharedStore.main

    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(answer(action))
    }

    override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(answer(action))
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(answer(action))
    }

    private func answer(_ action: ShieldAction) -> ShieldActionResponse {
        switch action {
        case .primaryButtonPressed:
            store.askedForSet = .now
            if #available(iOS 26.5, *) { return .openParentalControlsApp }
            return .close
        case .secondaryButtonPressed:
            return skip() ? .none : .close
        default:
            return .close
        }
    }

    /// Opens the apps for five minutes, once a day. The lock goes away by itself when the shield is removed.
    private func skip() -> Bool {
        let before = store.bank
        guard LockFace(settings: store.settings, bank: before, now: .now).second == .skip else { return false }
        var bank = before
        guard bank.skip(on: Day.key(.now), now: .now) else { return false }
        store.bank = bank
        do { try Locks.startTimer(store) } catch {
            store.bank = before
            return false
        }
        Locks.refresh(store)
        return true
    }
}
