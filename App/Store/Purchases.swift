import Observation
import StoreKit

/// One plan, paid by the month: the five other moves and the programs. Apple handles the rest.
@MainActor
@Observable
final class Purchases {
    enum Shelf { case loading, ready, failed }
    enum Outcome: Equatable { case bought, cancelled, waiting, failed(String) }
    /// What Settings says about the plan.
    enum Plan: Equatable { case none, renews(Date), ends(Date), paymentProblem }

    nonisolated static let monthlyID = "app.palmsdown.allmoves.monthly"

    /// True while Apple says the plan is running, also after it was cancelled and in the days Apple gives to fix a card.
    private(set) var isPaid = false
    private(set) var plan = Plan.none
    private(set) var product: Product?
    private(set) var shelf: Shelf = .loading
    /// True until Apple has told us once what this person owns.
    private(set) var isChecking = true

    @ObservationIgnored private var updates: [Task<Void, Never>] = []
    @ObservationIgnored private var ending: Task<Void, Never>?
    @ObservationIgnored private var secondLook: Task<Void, Never>?
    @ObservationIgnored private var looking: Task<Void, Never>?

    init() {
        updates = [
            Task { [weak self] in
                for await result in Transaction.updates {
                    if case .verified(let transaction) = result { await transaction.finish() }
                    await self?.heardNews()
                }
            },
            // A second way to hear about a plan that starts, ends or is approved later, in case the first one is late.
            Task { [weak self] in
                for await _ in Product.SubscriptionInfo.Status.updates { await self?.heardNews() }
            },
        ]
    }

    deinit { updates.forEach { $0.cancel() }; ending?.cancel(); secondLook?.cancel() }

    func load() async {
        await refresh()
        shelf = .loading
        product = try? await Product.products(for: [Self.monthlyID]).first
        await refresh()
        shelf = product == nil ? .failed : .ready
    }

    /// Apple's list can be a moment behind its news, for example when a parent has just said yes. So look now, and once more a little later.
    private func heardNews() async {
        await refresh()
        secondLook?.cancel()
        secondLook = Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            if !Task.isCancelled { await self?.refresh() }
        }
    }

    /// Several pieces of news can arrive at once. One look after another, so that an older answer never replaces a newer one.
    func refresh() async {
        let before = looking
        let look = Task { await before?.value; await self.look() }
        looking = look
        await look.value
    }

    private func look() async {
        var paidUntil: Date?
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.productID == Self.monthlyID, transaction.revocationDate == nil, await !isUnpaid(transaction) {
                paidUntil = transaction.expirationDate
            }
        }
        let status = try? await product?.subscription?.status.first
        plan = plan(paidUntil: paidUntil, status)
        // In the days Apple gives to fix a card, its list can be empty for a moment.
        isPaid = paidUntil != nil || status?.state == .inGracePeriod
        isChecking = false
        lookAgain(at: paidUntil)
    }

    /// On iOS 27 Apple's list also holds months nobody paid for. Only their state shows it: 0 when a parent refused (real states start at 1),
    /// and billing retry when the card failed and no days to fix it are left. Without an answer from Apple, for example offline, paid people stay paid.
    private func isUnpaid(_ transaction: Transaction) async -> Bool {
        guard let group = transaction.subscriptionGroupID, let state = try? await Product.SubscriptionInfo.status(for: group).first?.state else { return false }
        return state.rawValue == 0 || state == .inBillingRetryPeriod
    }

    /// Apple sends nothing at the moment a plan runs out, so an open app looks for itself.
    private func lookAgain(at end: Date?) {
        ending?.cancel()
        guard let wait = end?.timeIntervalSinceNow, wait > 0 else { return }
        ending = Task { [weak self] in
            try? await Task.sleep(for: .seconds(wait + 2))
            if !Task.isCancelled { await self?.refresh() }
        }
    }

    private func plan(paidUntil: Date?, _ status: Product.SubscriptionInfo.Status?) -> Plan {
        if let state = status?.state, [.inGracePeriod, .inBillingRetryPeriod].contains(state) { return .paymentProblem }
        guard let paidUntil else { return .none }
        if case .verified(let renewal)? = status?.renewalInfo, !renewal.willAutoRenew { return .ends(paidUntil) }
        return .renews(paidUntil)
    }

    var nothingFound: String {
        plan == .paymentProblem ? String(localized: "Apple couldn’t renew your plan. Update your payment in iPhone Settings, and the moves open again.") : String(localized: "No running plan was found for this Apple Account.")
    }

    func buy() async -> Outcome {
        guard let product else { return .failed(String(localized: "The App Store can’t be reached right now. Try again in a moment.")) }
        let didNotGoThrough = Outcome.failed(String(localized: "The purchase didn’t go through. Try again in a moment."))
        do {
            // To someone whose plan ended, iOS 27 can hand back the old month instead of selling a new one. Nothing was paid then, so ask once more.
            for _ in 0..<2 {
                switch try await product.purchase() {
                case .success(.verified(let transaction)):
                    await transaction.finish()
                    if let end = transaction.expirationDate, end <= .now { continue }
                    await heardNews()
                    return .bought
                case .success(.unverified):
                    return .failed(String(localized: "Apple couldn’t confirm this purchase, so the moves aren’t open yet. Try Restore in a minute."))
                case .userCancelled: return .cancelled
                case .pending: return .waiting
                @unknown default: return .cancelled
                }
            }
            await heardNews()
            return didNotGoThrough
        } catch StoreKitError.userCancelled { return .cancelled } catch { return didNotGoThrough }
    }

    /// Returns true when the purchase was found.
    func restore() async -> Bool {
        try? await AppStore.sync()
        await refresh()
        return isPaid
    }
}
