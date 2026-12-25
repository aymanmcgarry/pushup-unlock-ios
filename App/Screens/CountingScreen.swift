import AVFoundation
import SwiftUI

struct CountingScreen: View {
    let purpose: SetPurpose
    @Environment(AppModel.self) private var model
    @State private var session: SetSession

    init(purpose: SetPurpose, model: AppModel) {
        self.purpose = purpose
        let settings = model.settings, isTest = purpose == .test
        let byTouch = settings.countsWithoutCamera || (PoseCamera.isRefused && !model.isPretend)
        let move = isTest ? .pushUps : settings.moveInUse, goal = isTest ? 3 : settings.amount
        _session = State(initialValue: SetSession(
            move: move, goal: goal, pushUpGoal: isTest ? 3 : settings.setSize,
            eyes: byTouch ? nil : model.makeEyes(), readsAloud: settings.readsAloud,
            startingAt: model.start(for: purpose, move: move, goal: goal),
            onCount: { move, count in model.counted(purpose, move: move, count: count) }
        ) { move, amount in model.finishSet(purpose, move: move, amount: amount) })
    }

    var body: some View {
        Group {
            if session.mode == .touch { TouchCounting(session: session, close: close) } else { cameraCounting }
        }
        .task { await session.start() }
        .onDisappear { session.end() }
    }

    private func close() { session.end(); model.leaveSet(purpose) }

    /// A long set has too many pieces to see, so the ring never shows more than twenty.
    private var pieces: Int { min(20, session.goal) }

    private var cameraCounting: some View {
        ZStack {
            CameraPicture(session: session.preview).ignoresSafeArea().accessibilityHidden(true)
            LinearGradient(stops: [.init(color: Style.dark.opacity(0.88), location: 0), .init(color: Style.dark.opacity(0.25), location: 0.5), .init(color: Style.dark.opacity(0.8), location: 1)],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 0) {
                NumberRing(number: session.counter.count, lit: session.counter.count * pieces / session.goal, pieces: pieces, width: 254, off: .white.opacity(0.26)).padding(.top, 44)
                if session.isLost {
                    card(session.move.lostTitle, "Move back a step, or turn on a light. \(saved)")
                } else if let miss = session.miss {
                    card(session.move.fix(miss), "That one didn’t count.").accessibilityIdentifier("miss")
                }
                Spacer()
                HStack {
                    Text(hint).font(.lexend(20, .medium))
                    Spacer()
                    CloseButton(fill: Style.dark.opacity(0.75), action: close)
                }.padding(.bottom, 10)
            }.padding(.horizontal, 26)
        }
    }

    private func card(_ title: String, _ text: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Title(title, size: 28)
            Text(text).font(.lexend(17)).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Style.dark).frame(maxWidth: .infinity, alignment: .leading).padding(22).background(.white, in: .rect(cornerRadius: 28)).padding(.top, 34)
        .accessibilityElement(children: .combine)
    }

    private var saved: String {
        let count = session.counter.count, phrase = session.move.phrase(count)
        if count == 0 { return "" }
        if session.move.isHeld { return String(localized: "Your \(count) seconds are saved.") }
        return count == 1 ? String(localized: "Your \(phrase) is saved.") : String(localized: "Your \(phrase) are saved.")
    }

    private var hint: String {
        if !session.hasSeenSomeone { return session.move.placing }
        let left = session.move.isHeld ? String(localized: "\(session.left) more seconds") : String(localized: "\(session.left) more")
        return switch purpose {
        case .test: String(localized: "\(left) to test it")
        case .earn: model.hasLocks ? String(localized: "\(left) to open") : String(localized: "\(left) to go")
        case .changeApps: String(localized: "\(left) to change your apps")
        case .changeHours: String(localized: "\(left) to change your hours")
        case .pause: String(localized: "\(left) to pause")
        }
    }
}

/// Counting without the camera: each touch of the nose is one push-up.
private struct TouchCounting: View {
    let session: SetSession
    let close: () -> Void
    @State private var isTouching = false

    var body: some View {
        VStack(spacing: 0) {
            HStack { Spacer(); CloseButton(action: close) }
            Text(tight: session.counter.count.formatted(), by: -6).font(.fixedLexend(130, .semibold)).monospacedDigit()
                .accessibilityElement(children: .ignore).accessibilityLabel("\(session.counter.count) push-ups")
            Ring(lit: session.counter.count, pieces: session.goal).overlay {
                Circle().fill(isTouching ? Style.lime : .white).padding(63)
                    .overlay { Text("Nose here").font(.lexend(23, .semibold)).foregroundStyle(Style.dark) }
            }
            .frame(width: 308, height: 308).contentShape(.circle)
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { _ in if !isTouching { isTouching = true; session.touch() } }
                .onEnded { _ in isTouching = false })
            .accessibilityElement(children: .ignore).accessibilityLabel("Nose here").accessibilityIdentifier("nose").accessibilityAddTraits(.isButton).accessibilityAction { session.touch() }
            Note("Lay the phone flat under your face. Each touch is one push-up. No camera needed.").multilineTextAlignment(.center).padding(.top, 34)
            Spacer(minLength: 0)
        }.padding(.horizontal, 26).padding(.top, 8)
    }
}

private struct CameraPicture: UIViewRepresentable {
    let session: AVCaptureSession?

    final class PictureView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var picture: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }

    func makeUIView(context: Context) -> PictureView {
        let view = PictureView()
        view.backgroundColor = UIColor(Style.dark)
        view.picture.videoGravity = .resizeAspectFill
        view.picture.session = session
        return view
    }

    func updateUIView(_ view: PictureView, context: Context) { if view.picture.session !== session { view.picture.session = session } }
}
