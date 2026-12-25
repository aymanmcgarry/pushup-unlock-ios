import FamilyControls
import StoreKit
import SwiftUI

struct HomeScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.fit) private var fit

    var body: some View {
        let minutes = model.bank.minutesLeft, size = model.settings.setSize
        VStack(spacing: 0) {
            Page {
                TopBar(title: "\(AppInfo.name)") {
                    if model.hasLocks { Label(status, systemImage: model.isLocked ? "lock" : "lock.open").font(.lexend(16, .medium)) }
                }
                NumberRing(number: minutes, unit: minutes == 1 ? String(localized: "minute") : String(localized: "minutes"), lit: min(minutes, size), pieces: size, width: (model.lostAccess ? 262 : 304) * fit).frame(maxWidth: .infinity).padding(.top, 28 * fit)
                VStack(spacing: 18) {
                    Title(headline, size: 30).multilineTextAlignment(.center)
                    if model.hasLocks { LockedIcons() }
                    if let note { Note(note).multilineTextAlignment(.center) }
                }.frame(maxWidth: .infinity).padding(.top, 34 * fit)
            } buttons: {
                if model.timerFailed {
                    Button("Open my apps") { model.retryTimer() }.buttonStyle(MainButton())
                } else if model.lostAccess {
                    Button("Turn locks back on") { Task { await model.askAgain() } }.buttonStyle(MainButton())
                } else if model.settings.isPaused {
                    Button("Turn locks back on") { model.change { $0.isPaused = false } }.buttonStyle(MainButton())
                } else {
                    Button(model.bank.isOpen ? model.settings.moveInUse.more(model.settings.amount) : model.settings.moveInUse.call(model.settings.amount)) { model.startSet(.earn) }
                        .buttonStyle(MainButton())
                }
                if model.lostAccess { Button(model.settings.moveInUse.call(model.settings.amount)) { model.startSet(.earn) }.buttonStyle(QuietButton()) }
                else if !model.hasLocks { Button("Choose apps to lock") { Task { await model.chooseApps() } }.buttonStyle(QuietButton()) }
            }
            HStack {
                tab("Moves", "figure.strengthtraining.functional", .moves)
                tab("Week", "chart.bar.fill", .week)
                tab("Settings", "slider.horizontal.3", .settings)
            }.padding(.horizontal, 24).padding(.top, 6)
        }
    }

    private var status: LocalizedStringKey {
        let count = model.settings.lockedCount
        return if model.settings.countsApps { model.isLocked ? "\(count) locked" : "\(count) open" } else { model.isLocked ? "locked" : "open" }
    }

    private var headline: String {
        if model.lostAccess { return String(localized: "Your locks are off") }
        if !model.hasLocks { return String(localized: "Nothing is locked yet") }
        if model.settings.isPaused { return String(localized: "Your locks are paused") }
        if model.timerFailed { return String(localized: "Your minutes are ready") }
        if model.bank.isOpen, model.bank.isSkip, !model.isOffHours { return String(localized: "Skip used") }
        return model.settings.headline(isLocked: model.isLocked)
    }

    private var note: String? {
        if model.lostAccess { return String(localized: "Screen Time access was turned off, so apps can’t lock. Your apps and minutes are saved.") }
        if !model.hasLocks || model.settings.isPaused || model.timerFailed { return nil }
        if model.isOffHours, let next = model.nextChange {
            return String(localized: "Next lock: \(LockHours.moment(next))") + (model.bank.isOpen ? "\n" + String(localized: "Your minutes wait until then.") : "")
        }
        if model.bank.isOpen { return model.bank.isSkip ? String(localized: "Your next skip is tomorrow.") : String(localized: "Time only runs down while you use a locked app.") }
        return model.programLine() ?? (model.isLocked ? model.nextChange.map { String(localized: "Locked until \(LockHours.moment($0))") } : nil)
    }

    private func tab(_ title: LocalizedStringKey, _ icon: String, _ page: AppModel.Page) -> some View {
        Button { model.page = page } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 20, weight: .medium)).frame(height: 25)
                Text(title).font(.lexend(14, .medium))
            }.frame(maxWidth: .infinity, minHeight: 50).contentShape(.rect)
        }
    }
}

/// The icons of the locked apps. Apple draws them, so the app never learns which they are.
private struct LockedIcons: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        HStack(spacing: 10) {
            #if DEBUG
            if model.isPretend { SampleIcons() }
            #endif
            let apps = Array(model.picked.applicationTokens.prefix(6))
            ForEach(apps, id: \.self) { Label($0).labelStyle(.iconOnly).scaleEffect(1.5).frame(width: 44, height: 44) }
            ForEach(Array(model.picked.categoryTokens.prefix(6 - apps.count)), id: \.self) { Label($0).labelStyle(.iconOnly).scaleEffect(1.5).frame(width: 44, height: 44) }
        }.accessibilityHidden(true)
    }
}

struct DoneScreen: View {
    @Environment(\.requestReview) private var askToRate
    @Environment(AppModel.self) private var model
    @Environment(\.fit) private var fit
    var body: some View {
        let minutes = model.bank.minutesLeft, size = model.settings.setSize, opened = model.bank.isOpen && !model.timerFailed
        Page {
            NumberRing(number: opened ? minutes : size, unit: opened ? String(localized: "minutes") : model.settings.moveInUse.isHeld ? String(localized: "done") : model.settings.moveInUse.titleInside, lit: size, pieces: size, width: 326 * fit)
                .frame(maxWidth: .infinity).padding(.top, 54 * fit).padding(.bottom, 40 * fit)
            if let done = model.lastSession { Text(done).font(.lexend(18, .medium)).foregroundStyle(Style.lime).padding(.bottom, 8) }
            Title(model.isOffHours ? "Your minutes are saved" : opened ? "Your apps are open" : model.timerFailed ? "Your minutes are saved" : "Set counted")
            Note(model.isOffHours ? "They wait until your lock hours start. Your apps are open now." : opened ? "Go back to what you were opening. Time only runs down while you use a locked app."
                 : model.timerFailed ? "Your iPhone couldn’t start the timer, so your apps are still locked." : "It’s in your week. No apps are locked right now.").padding(.top, 14)
        } buttons: {
            if model.timerFailed { Button("Open my apps") { model.retryTimer() }.buttonStyle(MainButton()) }
            else { Button("Done") { model.stage = .home; if model.shouldAskToRate() { askToRate() } }.buttonStyle(MainButton()) }
            let more = model.settings.moveInUse.more(model.settings.amount)
            Button(opened ? String(localized: "\(more), get \(size) more") : more) { model.startSet(.earn) }.buttonStyle(QuietButton())
        }
    }
}
