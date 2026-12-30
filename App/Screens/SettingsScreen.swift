import StoreKit
import SwiftUI
import UniformTypeIdentifiers

struct SettingsScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(Purchases.self) private var purchases
    @State private var message: String?
    @State private var showsPrivacy = false
    @Environment(\.openURL) private var openURL
    @State private var isDeleting = false
    @State private var planPageAsked: Date?

    var body: some View {
        let settings = model.settings, costsASet = model.hasLocks && !settings.isPaused
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TopBar(title: "Settings") { CloseButton { model.page = nil } }.padding(.bottom, 12)
                button("Locked apps", costsASet ? "Changing these costs one set" : nil) { model.startGuarded(.changeApps) } side: {
                    Text(settings.countsApps ? "\(settings.lockedCount)" : "Groups" as LocalizedStringKey).foregroundStyle(Style.soft)
                }
                button("Lock hours", settings.hours.isOn ? "\(settings.hours.summary)" : nil) { model.page = .hours } side: {
                    if settings.hours.isOn { arrow } else { Text("Always").foregroundStyle(Style.soft) }
                }.accessibilityIdentifier("hours")
                row("Set size") {
                    Picker("Set size", selection: Binding { settings.setSize } set: { size in model.change { $0.setSize = size } }) {
                        ForEach(Settings.setSizes, id: \.self) { Text("\($0)") }
                    }.tint(Style.soft)
                }
                row("Warn me at 1 minute") { toggle("Warn me at 1 minute", settings.warnsAtOneMinute) { isOn in Task { await model.setWarning(isOn) } } }
                row("Count without the camera", "Tap the screen with your nose") {
                    toggle("Count without the camera", settings.countsWithoutCamera) { isOn in model.change { $0.countsWithoutCamera = isOn } }
                }
                row("Read the count aloud") { toggle("Read the count aloud", settings.readsAloud) { isOn in model.change { $0.readsAloud = isOn } } }
                if settings.isPaused {
                    button("Turn locks back on") { model.change { $0.isPaused = false } } side: { arrow }
                } else if model.hasLocks {
                    button("Pause all locks", "Also costs one set") { model.startGuarded(.pause) } side: { arrow }
                }
                if purchases.plan != .none { button("Manage subscription", planLine) { managePlan() } side: { arrow } }
                button("Restore purchase") { Task { message = await purchases.restore() ? String(localized: "All your moves are open.") : purchases.nothingFound } } side: { arrow }
                if !model.history.isEmpty {
                    ShareLink(item: HistoryFile(table: model.history.table(hours: settings.hours)), preview: SharePreview("\(AppInfo.name)")) { row("Export my history", "A table for Numbers or Excel") { arrow } }.buttonStyle(.plain)
                    button("Delete my history") { isDeleting = true } side: { arrow }
                }
                button("Send feedback") { openURL(AppInfo.feedbackURL) { if !$0 { message = String(localized: "Write to us at \(AppInfo.email)") } } } side: { arrow }
                Link(destination: AppInfo.helpURL) { row("Help and contact") { arrow } }.buttonStyle(.plain)
                button("Privacy and terms") { showsPrivacy = true } side: { arrow }
                Text("Stop if anything hurts. Keep Phone, Maps and work apps unlocked.").font(.lexend(14)).foregroundStyle(Style.soft)
                    .multilineTextAlignment(.center).frame(maxWidth: .infinity).padding(.top, 40)
            }.scrollingContent().padding(.horizontal, 26).padding(.vertical, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .alert(AppInfo.name, isPresented: Binding { message != nil } set: { if !$0 { message = nil } }) { Button("OK") {} } message: { Text(message ?? "") }
        // An alert, because iOS 26 shows a confirmation dialog without its Cancel button.
        .alert("Delete my history?", isPresented: $isDeleting) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) { model.deleteHistory() }
        } message: { Text("Every day and your program progress will be gone from this iPhone. This can’t be undone. Your minutes, locked apps and lock hours stay.") }
        .sheet(isPresented: $showsPrivacy) { PrivacyScreen().foregroundStyle(.white) }
    }

    /// Apple's page over this one. If iOS can't show it, the same page opens in the browser, so that nobody is kept from cancelling.
    /// On iOS 27 Apple's page sometimes doesn't come, without an error. Then a second press opens it in the browser.
    private func managePlan() {
        if let planPageAsked {
            if Date.now.timeIntervalSince(planPageAsked) > 3 { openURL(AppInfo.plansURL) }
            return
        }
        planPageAsked = .now
        Task {
            defer { planPageAsked = nil }
            do {
                #if DEBUG
                let words = ProcessInfo.processInfo.arguments
                if words.contains("-planPageNeverComes") { try await Task.sleep(for: .seconds(600)) }
                if words.contains("-planPageFails") { throw CancellationError() }
                #endif
                let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
                guard let scene = scenes.first(where: { $0.activationState == .foregroundActive }) else { throw CancellationError() }
                try await AppStore.showManageSubscriptions(in: scene)
            } catch StoreKitError.userCancelled {} catch { openURL(AppInfo.plansURL) }
            await purchases.refresh()
        }
    }

    private var planLine: LocalizedStringKey {
        switch purchases.plan {
        case .none: ""
        case .renews(let date): "Renews \(date.formatted(date: .abbreviated, time: .omitted))"
        case .ends(let date): "Ends \(date.formatted(date: .abbreviated, time: .omitted))"
        case .paymentProblem: "Apple couldn’t take the payment"
        }
    }

    private var arrow: some View { Image(systemName: "chevron.forward").font(.system(size: 15, weight: .semibold)).foregroundStyle(Style.soft) }

    private func toggle(_ name: LocalizedStringKey, _ isOn: Bool, change: @escaping (Bool) -> Void) -> some View {
        Toggle(name, isOn: Binding { isOn } set: { change($0) }).labelsHidden().tint(Style.lime)
    }

    private func row(_ title: LocalizedStringKey, _ text: LocalizedStringKey? = nil, @ViewBuilder side: () -> some View) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                if let text { Text(text).font(.lexend(15)).foregroundStyle(Style.soft) }
            }
            Spacer(minLength: 0)
            side()
        }
        .font(.lexend(18, .medium)).padding(.vertical, 8).frame(minHeight: 66).contentShape(.rect)
        .overlay(alignment: .bottom) { Style.line.frame(height: 1) }
    }

    private func button(_ title: LocalizedStringKey, _ text: LocalizedStringKey? = nil, action: @escaping () -> Void, @ViewBuilder side: () -> some View) -> some View {
        Button(action: action) { row(title, text, side: side) }.buttonStyle(.plain)
    }
}

/// The history as a file, made only when someone shares it.
private struct HistoryFile: Transferable {
    let table: String

    static var transferRepresentation: some TransferRepresentation {
        // The mark in front tells Excel that the letters are not plain English ones.
        DataRepresentation(exportedContentType: .commaSeparatedText) { Data(("\u{FEFF}" + $0.table).utf8) }.suggestedFileName("Palms Down.csv")
    }
}

struct PrivacyScreen: View {
    @Environment(\.dismiss) private var dismiss
    private let parts: [(title: LocalizedStringKey, text: LocalizedStringKey)] = [
        ("Nothing leaves your iPhone", "\(AppInfo.name) has no account, no server, no ads and no tracking. We collect nothing."),
        ("The camera", "The camera only counts your moves. Pictures are checked on this iPhone as they arrive and thrown away at once. They are never saved or sent."),
        ("Your locked apps", "Apple gives the app sealed codes instead of names, so it never knows which apps you lock. Your choices, minutes and history are kept on this iPhone and go away when you delete the app."),
        ("Buying", "Apple handles the payment. We never see your name or card. The plan renews automatically every month until you cancel it in iPhone Settings. When it ends, push-ups still open your apps and your progress stays."),
        ("Your health", "This is not medical advice. Stop if anything hurts, and ask a doctor first if you aren’t sure exercise is safe for you."),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                TopBar(title: "Privacy and terms") { CloseButton { dismiss() } }
                ForEach(parts.indices, id: \.self) { part in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(parts[part].title).font(.lexend(19, .semibold)).accessibilityAddTraits(.isHeader)
                        Note(parts[part].text)
                    }
                }
                VStack(alignment: .leading, spacing: 0) {
                    Link("Privacy policy", destination: AppInfo.privacyURL).frame(minHeight: 44)
                    Link("Terms of use", destination: AppInfo.termsURL).frame(minHeight: 44)
                }.font(.lexend(17, .medium)).tint(Style.lime)
                Text("Lettering: Lexend, © 2018 The Lexend Project Authors, SIL Open Font License 1.1.").font(.lexend(14)).foregroundStyle(Style.soft)
            }.scrollingContent().padding(26)
        }.background(Style.dark)
    }
}
