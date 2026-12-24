import FamilyControls
import Combine
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(Purchases.self) private var purchases
    @Environment(\.scenePhase) private var phase

    var body: some View {
        @Bindable var model = model
        ZStack {
            Style.dark.ignoresSafeArea()
            switch model.stage {
            case .opening: OpeningScreen()
            case .placing: PlacingScreen()
            case .counting(let purpose): CountingScreen(purpose: purpose, model: model)
            case .counterWorks: CounterWorksScreen()
            case .setSize: SetSizeScreen()
            case .home: HomeScreen()
            case .done: DoneScreen()
            case .refused: RefusedScreen()
            }
        }
        .foregroundStyle(.white)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .fullScreenCover(item: $model.page) { page in
            Group {
                switch page {
                case .moves: MovesScreen()
                case .week: WeekScreen()
                case .settings: SettingsScreen()
                }
            }
            .foregroundStyle(.white).background(Style.dark).dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .familyActivityPicker(isPresented: $model.isPicking, selection: $model.picked)
        .onChange(of: model.isPicking) { _, isOpen in if !isOpen { model.finishedPicking() } }
        .alert(AppInfo.name, isPresented: Binding { model.alert != nil } set: { if !$0 { model.alert = nil } }) { Button("OK") {} } message: { Text(model.alert ?? "") }
        .onReceive(AuthorizationCenter.shared.$authorizationStatus.receive(on: DispatchQueue.main)) { _ in model.permissionChanged() }
        .onChange(of: phase, initial: true) { _, now in if now == .active { model.returned() } }
        .onChange(of: purchases.isPaid) { _, isPaid in model.ownershipChanged(isPaid: isPaid) }
        .onChange(of: purchases.isChecking) { _, isChecking in if !isChecking { model.ownershipChanged(isPaid: purchases.isPaid) } }
    }
}
