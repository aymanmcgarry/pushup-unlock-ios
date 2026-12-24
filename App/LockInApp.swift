import SwiftUI

@main
struct LockInApp: App {
    @State private var model = AppModel.start()
    @State private var purchases = Purchases()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(purchases)
                .preferredColorScheme(.dark)
                .task { await purchases.load() }
        }
    }
}
