import SwiftUI

/// The only place that asks for money. It opens when a locked move or program is tapped, and once by itself after the first success.
struct PayScreen: View {
    let onOwned: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(Purchases.self) private var purchases
    @Environment(\.dismiss) private var dismiss
    @Environment(\.fit) private var fit
    @State private var message: String?
    @State private var isBusy = false
    @State private var showsPrivacy = false

    private let locked = Move.allCases.filter { !$0.isFree }

    var body: some View {
        Page {
            HStack {
                Text("All Moves").font(.lexend(22, .semibold, relativeTo: .title2)).tracking(-0.6)
                Spacer()
                CloseButton { dismiss() }
            }.padding(.trailing, -8)
            Ring(lit: 10, thickness: 0.11).overlay { price }.frame(width: 226 * fit).frame(maxWidth: .infinity).padding(.top, 6)
            HStack(spacing: 0) {
                ForEach(locked) { move in
                    VStack(spacing: 6) {
                        Image("figure-\(move.rawValue)").resizable().renderingMode(.template).scaledToFit().foregroundStyle(move.color).frame(width: 50 * fit, height: 44 * fit)
                        Text(move == .jumpingJacks ? String(localized: "Jacks") : move.title).font(.lexend(14, .medium)).lineLimit(1).minimumScaleFactor(0.8)
                    }.frame(maxWidth: .infinity).accessibilityElement(children: .combine)
                }
            }.padding(.top, 22 * fit).padding(.horizontal, -10)
            Title("Arms tired? Let your legs open your apps.", size: 31).padding(.top, 22 * fit)
            Note("Five more moves, and a 4-week program that picks the move for you. An app update brings a new program every month. Locking and push-ups stay free.").padding(.top, 10)
        } buttons: {
            Button(buttonText) { Task { await buy() } }.buttonStyle(MainButton(fill: .white)).disabled(isBusy || purchases.shelf == .loading).opacity(isBusy ? 0.6 : 1).accessibilityIdentifier("buy")
            Text("Renews automatically every month until you cancel").multilineTextAlignment(.center).font(.lexend(14)).foregroundStyle(Style.soft).padding(.top, 6)
            HStack {
                Button { dismiss() } label: { small("Not now") }
                Spacer()
                Button { Task { await restore() } } label: { small("Restore") }
                Spacer()
                Link(destination: AppInfo.termsURL) { small("Terms") }
                Spacer()
                Button { showsPrivacy = true } label: { small("Privacy") }
            }.font(.lexend(14, .medium)).foregroundStyle(Style.soft).frame(minHeight: 44)
        }
        .alert(AppInfo.name, isPresented: Binding { message != nil } set: { if !$0 { message = nil } }) { Button("OK") {} } message: { Text(message ?? "") }
        .onAppear { model.sawPrice() }
        .sheet(isPresented: $showsPrivacy) { PrivacyScreen().foregroundStyle(.white) }
    }

    /// Small words with a finger-sized place to tap.
    private func small(_ words: LocalizedStringKey) -> some View { Text(words).frame(minWidth: 44, minHeight: 44).contentShape(.rect) }

    /// Apple gives the price, in the person's own currency.
    @ViewBuilder private var price: some View {
        if let product = purchases.product {
            VStack(spacing: 0) {
                Text(product.displayPrice).font(.custom("Lexend-SemiBold", fixedSize: 46 * fit)).tracking(-2 * fit).lineLimit(1).minimumScaleFactor(0.4)
                Text("a month").font(.custom("Lexend-Regular", fixedSize: 17 * max(0.85, fit))).foregroundStyle(Style.soft)
            }.padding(.horizontal, 36 * fit).accessibilityElement(children: .combine)
        }
    }

    private var buttonText: LocalizedStringKey {
        switch purchases.shelf {
        case .ready: "Subscribe for \(purchases.product?.displayPrice ?? "") a month"
        case .loading: "Checking the price"
        case .failed: "Try again"
        }
    }

    private func finish() { onOwned(); dismiss() }

    private func buy() async {
        guard purchases.shelf == .ready else {
            await purchases.load()
            if purchases.shelf == .failed { message = String(localized: "The App Store can’t be reached right now. Push-ups still work.") }
            return
        }
        isBusy = true
        defer { isBusy = false }
        switch await purchases.buy() {
        case .bought: finish()
        case .cancelled: break
        case .waiting: message = String(localized: "This purchase is waiting for approval. The moves open by themselves once it’s approved.")
        case .failed(let reason): message = reason
        }
    }

    private func restore() async {
        isBusy = true
        defer { isBusy = false }
        if await purchases.restore() { finish() } else { message = purchases.nothingFound }
    }
}
