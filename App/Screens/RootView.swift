import Combine
import FamilyControls
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(Purchases.self) private var purchases
    @Environment(\.scenePhase) private var phase
    @State private var fit: CGFloat = 1

    var body: some View {
        @Bindable var model = model
        ZStack {
            Style.dark.ignoresSafeArea()
            Group {
                switch model.stage {
                case .opening: OpeningScreen()
                case .placing: PlacingScreen()
                case .counting(let purpose): CountingScreen(purpose: purpose, model: model)
                case .counterWorks: CounterWorksScreen()
                case .setSize: SetSizeScreen()
                case .home: HomeScreen()
                case .done: DoneScreen()
                case .refused: RefusedScreen()
                case .explaining(let permission): ExplainingScreen(permission: permission)
                }
            }.belowWindowButtons()
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { fit = min(1, max(0.6, ($0 - WindowButtons.height - 350) / 430)) }
        .foregroundStyle(.white)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .fullScreenCover(item: $model.page) { page in
            Group {
                switch page {
                case .moves: MovesScreen()
                case .programs: ProgramsScreen()
                case .week: WeekScreen()
                case .settings: SettingsScreen()
                case .hours: HoursScreen(hours: model.settings.hours)
                case .price: PayScreen {}
                }
            }
            .belowWindowButtons().foregroundStyle(.white).background(Style.dark).dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .familyActivityPicker(isPresented: $model.isPicking, selection: $model.picked)
        .onChange(of: model.isPicking) { _, isOpen in if !isOpen { model.finishedPicking() } }
        .alert(AppInfo.name, isPresented: Binding { model.alert != nil } set: { if !$0 { model.alert = nil } }) { Button("OK") {} } message: { Text(model.alert ?? "") }
        .onReceive(AuthorizationCenter.shared.$authorizationStatus.receive(on: DispatchQueue.main)) { _ in model.permissionChanged() }
        .environment(\.fit, fit)
        .onChange(of: phase, initial: true) { _, now in if now == .active { model.returned(); Task {
                await purchases.refresh()
                model.showPriceOnce(canBuy: !purchases.isPaid && purchases.shelf == .ready)
            } } }
        // While the app is open, the lock hours can start or end.
        .task(id: model.nextChange) {
            guard let next = model.nextChange else { return }
            try? await Task.sleep(for: .seconds(max(1, next.timeIntervalSinceNow + 1)))
            if !Task.isCancelled { model.returned() }
        }
        .onChange(of: purchases.shelf) { _, shelf in model.showPriceOnce(canBuy: !purchases.isPaid && !purchases.isChecking && shelf == .ready) }
        .onChange(of: purchases.isPaid) { _, isPaid in model.ownershipChanged(isPaid: isPaid) }
        .onChange(of: purchases.isChecking) { _, isChecking in if !isChecking { model.ownershipChanged(isPaid: purchases.isPaid) } }
    }
}
