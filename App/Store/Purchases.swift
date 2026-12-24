import Observation
import StoreKit

/// One thing to buy, once: the five other moves. Apple handles the rest.
@MainActor
@Observable
final class Purchases {
    enum Shelf { case loading, ready, failed }
    enum Outcome: Equatable { case bought, cancelled, waiting, failed(String) }

    nonisolated static let movesID = "app.palmsdown.moves"

    private(set) var isPaid = false
    private(set) var moves: Product?
    private(set) var shelf: Shelf = .loading
    /// True until Apple has told us once what this person owns.
    private(set) var isChecking = true

    @ObservationIgnored private var updates: Task<Void, Never>?

    init() {
        updates = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result { await transaction.finish() }
                await self?.refresh()
            }
        }
    }

    deinit { updates?.cancel() }

    func load() async {
        await refresh()
        shelf = .loading
        moves = try? await Product.products(for: [Self.movesID]).first
        shelf = moves == nil ? .failed : .ready
    }

    func refresh() async {
        var found = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.productID == Self.movesID, transaction.revocationDate == nil { found = true }
        }
        isPaid = found
        isChecking = false
    }

    func buy() async -> Outcome {
        guard let moves else { return .failed("The App Store can’t be reached right now. Try again in a moment.") }
        do {
            switch try await moves.purchase() {
            case .success(.verified(let transaction)):
                await transaction.finish()
                await refresh()
                return .bought
            case .success(.unverified):
                return .failed("Apple couldn’t confirm this purchase, so the moves aren’t open yet. Try Restore in a minute.")
            case .userCancelled: return .cancelled
            case .pending: return .waiting
            @unknown default: return .cancelled
            }
        } catch StoreKitError.userCancelled { return .cancelled } catch { return .failed("The purchase didn’t go through. Try again in a moment.") }
    }

    /// Returns true when the purchase was found.
    func restore() async -> Bool {
        try? await AppStore.sync()
        await refresh()
        return isPaid
    }
}
