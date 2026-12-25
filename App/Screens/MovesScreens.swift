import SwiftUI

struct MovesScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(Purchases.self) private var purchases
    @State private var wanted: Move?

    var body: some View {
        ScrollView {
            VStack(spacing: 2) {
                TopBar(title: "Pick your move") { CloseButton { model.page = nil } }.padding(.horizontal, 12).padding(.bottom, 8)
                programs
                ForEach(Move.allCases) { row($0) }
                Note(model.settings.countsWithoutCamera ? "Without the camera, only push-ups can be counted." : purchases.isPaid ? "All six moves are open." : "Push-ups are free, always.")
                    .multilineTextAlignment(.center).padding(.top, 14)
            }.scrollingContent().padding(.horizontal, 14).padding(.vertical, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .fullScreenCover(item: $wanted) { move in
            PayScreen { model.choose(move) }.belowWindowButtons().foregroundStyle(.white).background(Style.dark).dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        #if DEBUG
        .onAppear { if UserDefaults.standard.integer(forKey: "demo") == 17 { wanted = .squats } }
        #endif
    }

    private var programs: some View {
        let program = model.settings.program ?? Program.newestFirst[0]
        return Button { model.page = .programs } label: {
            HStack(spacing: 16) {
                ProgramRing(program: program, run: model.settings.run(of: program)).frame(width: 82, height: 82)
                VStack(alignment: .leading, spacing: 3) {
                    Text(model.settings.program?.name ?? String(localized: "4-week programs")).font(.lexend(21, .semibold)).tight(-0.4)
                    Text(model.programLine() ?? String(localized: "They pick the move for each day")).font(.lexend(16)).foregroundStyle(Style.soft)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.forward").font(.system(size: 15, weight: .semibold)).foregroundStyle(Style.soft).frame(width: 32)
            }
            .padding(.leading, 12).padding(.trailing, 18).frame(minHeight: 96)
            .background(model.settings.program == nil ? .clear : Style.panel, in: .rect(cornerRadius: 26)).contentShape(.rect)
        }.buttonStyle(.plain).accessibilityElement(children: .combine).accessibilityIdentifier("programs")
    }

    private func row(_ move: Move) -> some View {
        let isChosen = model.settings.program == nil && model.settings.moveInUse == move, isOwned = move.isFree || purchases.isPaid
        let size = model.settings.setSize, amount = move.amount(forMinutes: size)
        let needsCamera = model.settings.countsWithoutCamera && !move.isFree
        return Button { if isOwned { model.choose(move) } else { wanted = move } } label: {
            HStack(spacing: 16) {
                MoveBadge(move: move, width: 82)
                VStack(alignment: .leading, spacing: 3) {
                    Text(move.title).font(.lexend(21, .semibold)).tight(-0.4)
                    Text(move.isHeld ? "\(amount) sec for \(size) min" : "\(amount) for \(size) min").font(.lexend(16)).foregroundStyle(Style.soft)
                }
                Spacer(minLength: 0)
                if isChosen {
                    Image(systemName: "checkmark").font(.system(size: 15, weight: .bold)).foregroundStyle(Style.dark).frame(width: 32, height: 32).background(Style.lime, in: .circle)
                } else if !isOwned {
                    Image(systemName: "lock").font(.system(size: 18)).foregroundStyle(Style.soft).frame(width: 32)
                }
            }
            .padding(.leading, 12).padding(.trailing, 18).frame(minHeight: 96).background(isChosen ? Style.panel : .clear, in: .rect(cornerRadius: 26)).contentShape(.rect)
        }
        .buttonStyle(.plain)
        // A locked move still opens the plan, which says that the camera is needed.
        .disabled(isOwned && needsCamera).opacity(isOwned && needsCamera ? 0.45 : 1)
        .accessibilityLabel(isOwned ? "\(move.title), \(move.phrase(amount)) for \(size) minutes" : "\(move.title), \(move.phrase(amount)) for \(size) minutes, locked")
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .accessibilityIdentifier("move-\(move.rawValue)")
    }
}
