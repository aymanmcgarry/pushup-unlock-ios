import SwiftUI

struct MovesScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(Purchases.self) private var purchases
    @State private var wanted: Move?

    var body: some View {
        ScrollView {
            VStack(spacing: 4) {
                TopBar(title: "Pick your move") { CloseButton { model.page = nil } }.padding(.horizontal, 12).padding(.bottom, 8)
                ForEach(Move.allCases) { row($0) }
                Note(model.settings.countsWithoutCamera ? "Without the camera, only push-ups can be counted." : purchases.isPaid ? "All six moves are yours." : "Push-ups are free, always.")
                    .multilineTextAlignment(.center).padding(.top, 14)
            }.padding(.horizontal, 14).padding(.vertical, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .fullScreenCover(item: $wanted) { move in
            PayScreen { model.choose(move) }.foregroundStyle(.white).background(Style.dark).dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        #if DEBUG
        .onAppear { if ProcessInfo.processInfo.arguments.suffix(2) == ["-demo", "17"] { wanted = .squats } }
        #endif
    }

    private func row(_ move: Move) -> some View {
        let isChosen = model.settings.moveInUse == move, isOwned = move.isFree || purchases.isPaid
        let size = model.settings.setSize, amount = move.amount(forMinutes: size)
        return Button { if isOwned { model.choose(move) } else { wanted = move } } label: {
            HStack(spacing: 16) {
                MoveBadge(move: move, width: 82)
                VStack(alignment: .leading, spacing: 3) {
                    Text(move.title).font(.lexend(21, .semibold)).tracking(-0.4)
                    Text("\(amount)\(move.isHeld ? " sec" : "") for \(size) min").font(.lexend(16)).foregroundStyle(Style.soft)
                }
                Spacer(minLength: 0)
                if isChosen {
                    Image(systemName: "checkmark").font(.system(size: 15, weight: .bold)).foregroundStyle(Style.dark).frame(width: 32, height: 32).background(Style.lime, in: .circle)
                } else if !isOwned {
                    Image(systemName: "lock").font(.system(size: 18)).foregroundStyle(Style.soft).frame(width: 32)
                }
            }
            .padding(.leading, 12).padding(.trailing, 18).frame(minHeight: 104).background(isChosen ? Style.panel : .clear, in: .rect(cornerRadius: 26)).contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(model.settings.countsWithoutCamera && !move.isFree)
        .opacity(model.settings.countsWithoutCamera && !move.isFree ? 0.45 : 1)
        .accessibilityLabel("\(move.title), \(amount)\(move.isHeld ? " seconds" : "") for \(size) minutes\(isOwned ? "" : ", locked")")
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .accessibilityIdentifier("move-\(move.rawValue)")
    }
}

/// The only place that asks for money. It opens when a locked move is tapped.
struct PayScreen: View {
    let onOwned: () -> Void
    @Environment(Purchases.self) private var purchases
    @Environment(\.dismiss) private var dismiss
    @Environment(\.fit) private var fit
    @State private var message: String?
    @State private var isBusy = false
    @State private var showsPrivacy = false

    var body: some View {
        Page {
            HStack { Spacer(); CloseButton { dismiss() } }.padding(.trailing, -8)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), alignment: .center, spacing: 22) {
                ForEach(Move.allCases) { move in
                    VStack(spacing: 6) {
                        MoveBadge(move: move, width: 106 * fit)
                        Text(move == .jumpingJacks ? "Jacks" : move.title).font(.lexend(16, .medium)).lineLimit(1).minimumScaleFactor(0.8)
                        Text("Yours, free").font(.lexend(14, .semibold)).foregroundStyle(Style.lime).opacity(move.isFree ? 1 : 0).accessibilityHidden(!move.isFree).frame(height: move.isFree || move.id == "squats" || move.id == "lunges" ? nil : 0)
                    }.accessibilityElement(children: .combine)
                }
            }.padding(.horizontal, -8).padding(.top, 12)
            Title("Five more ways to open your apps", size: 38).padding(.top, 22)
            Note("Switch moves when your arms are done.").padding(.top, 12)
        } buttons: {
            Button(buttonText) { Task { await buy() } }.buttonStyle(MainButton(fill: .white)).disabled(isBusy || purchases.shelf == .loading).opacity(isBusy ? 0.6 : 1).accessibilityIdentifier("buy")
            Text("Paid once, yours to keep").font(.lexend(14)).foregroundStyle(Style.soft).padding(.top, 6)
            HStack {
                Button("Not now") { dismiss() }
                Spacer()
                Button("Restore") { Task { await restore() } }
                Spacer()
                Link("Terms", destination: AppInfo.termsURL)
                Spacer()
                Button("Privacy") { showsPrivacy = true }
            }.font(.lexend(14, .medium)).foregroundStyle(Style.soft).frame(minHeight: 44)
        }
        .alert(AppInfo.name, isPresented: Binding { message != nil } set: { if !$0 { message = nil } }) { Button("OK") {} } message: { Text(message ?? "") }
        .sheet(isPresented: $showsPrivacy) { PrivacyScreen().foregroundStyle(.white) }
    }

    private var buttonText: String {
        switch purchases.shelf {
        case .ready: "Unlock five moves for \(purchases.moves?.displayPrice ?? "")"
        case .loading: "Checking the price"
        case .failed: "Try again"
        }
    }

    private func finish() { onOwned(); dismiss() }

    private func buy() async {
        guard purchases.shelf == .ready else {
            await purchases.load()
            if purchases.shelf == .failed { message = "The App Store can’t be reached right now. Push-ups still work." }
            return
        }
        isBusy = true
        defer { isBusy = false }
        switch await purchases.buy() {
        case .bought: finish()
        case .cancelled: break
        case .waiting: message = "This purchase is waiting for approval. The moves open by themselves once it’s approved."
        case .failed(let reason): message = reason
        }
    }

    private func restore() async {
        isBusy = true
        defer { isBusy = false }
        if await purchases.restore() { finish() } else { message = "No earlier purchase was found for this Apple Account." }
    }
}
