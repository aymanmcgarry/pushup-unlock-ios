import SwiftUI

enum Style {
    static let dark = Color(red: 11 / 255, green: 10 / 255, blue: 20 / 255)
    static let panel = Color(red: 38 / 255, green: 36 / 255, blue: 58 / 255)
    static let edge = Color(red: 74 / 255, green: 70 / 255, blue: 104 / 255)
    static let line = Color(red: 45 / 255, green: 42 / 255, blue: 66 / 255)
    static let soft = Color(red: 185 / 255, green: 182 / 255, blue: 204 / 255)
    static let lime = Color(red: 182 / 255, green: 1, blue: 60 / 255)

    /// Written in Arabic, whatever region the phone is set to.
    static let isArabic = Bundle.main.preferredLocalizations.first?.hasPrefix("ar") == true

    /// The ring's ten colors, clockwise from the top.
    static let ring: [Color] = [0xB6FF3C, 0x7DFB5B, 0x3DF08A, 0x19E3C0, 0x1FC4F5, 0x3E93FF, 0x7A6BFF, 0xB455FF, 0xEE45D8, 0xFF4B9A].map(color)

    private static func color(_ hex: Int) -> Color {
        Color(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
}

extension EnvironmentValues {
    /// Shrinks the big rings on short iPhones so the words under them stay in sight. 1 on current sizes, about 0.7 on an iPhone SE.
    @Entry var fit: CGFloat = 1
}

extension Move {
    var color: Color {
        switch self {
        case .pushUps: Style.ring[0]
        case .squats: Style.ring[3]
        case .lunges: Style.ring[4]
        case .jumpingJacks: Style.ring[6]
        case .sitUps: Style.ring[8]
        case .plank: Style.ring[9]
        }
    }
}

extension Font {
    enum LexendWeight: String { case regular = "Lexend-Regular", medium = "Lexend-Medium", semibold = "Lexend-SemiBold" }

    static func lexend(_ size: CGFloat, _ weight: LexendWeight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        guard Style.isArabic else { return .custom(weight.rawValue, size: size, relativeTo: style) }
        // Lexend has no Arabic letters. Apple's own do, in these sizes, and they still grow with the phone's text size.
        let nearest: Font.TextStyle = switch size {
        case ..<12: .caption2
        case ..<14: .caption
        case ..<16: .subheadline
        case ..<17: .callout
        case ..<19: .body
        case ..<21: .title3
        case ..<25: .title2
        case ..<33: .title
        default: .largeTitle
        }
        return size > 60 ? .system(size: size, weight: weight.system) : .system(nearest, weight: weight.system)
    }

    /// For numbers and words inside rings, which don't grow.
    static func fixedLexend(_ size: CGFloat, _ weight: LexendWeight = .regular) -> Font {
        Style.isArabic ? .system(size: size, weight: weight.system) : .custom(weight.rawValue, fixedSize: size)
    }
}

private extension Font.LexendWeight {
    var system: Font.Weight {
        switch self { case .regular: .regular; case .medium: .medium; case .semibold: .semibold }
    }
}

extension Text {
    /// Moves large letters closer together. Arabic letters are joined, and this would break them.
    @ViewBuilder func tight(_ amount: CGFloat) -> some View {
        if Style.isArabic { self } else { tracking(amount).textRenderer(RoomAtTheEdge()) }
    }

    /// The same for a large number on one line. Only the gaps between the characters shrink, so it stays in the middle.
    init(tight number: String, by amount: CGFloat) {
        var text = AttributedString(number)
        if !Style.isArabic, text.characters.count > 1 {
            text[text.startIndex..<text.characters.index(before: text.endIndex)].swiftUI.tracking = amount
        }
        self.init(text)
    }
}

/// Tighter letters also make the space for the words narrower, and iOS cuts the last letter off there.
private struct RoomAtTheEdge: TextRenderer {
    var displayPadding: EdgeInsets { EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 8) }
    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        for line in layout { context.draw(line) }
    }
}

struct Title: View {
    let text: Text
    let size: CGFloat
    init(_ words: LocalizedStringKey, size: CGFloat = 40) { text = Text(words); self.size = size }
    @_disfavoredOverload init(_ words: String, size: CGFloat = 40) { text = Text(verbatim: words); self.size = size }

    var body: some View {
        text.font(.lexend(size, .semibold, relativeTo: .largeTitle)).tight(-size * 0.045).lineSpacing(Style.isArabic ? 3 : -2)
            .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
    }
}

struct Note: View {
    let text: Text
    init(_ words: LocalizedStringKey) { text = Text(words) }
    @_disfavoredOverload init(_ words: String) { text = Text(verbatim: words) }
    var body: some View { text.font(.lexend(17)).foregroundStyle(Style.soft).lineSpacing(3).fixedSize(horizontal: false, vertical: true) }
}

struct MainButton: ButtonStyle {
    var fill = Style.lime
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.lexend(18, .semibold)).foregroundStyle(Style.dark).lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 58).background(fill, in: .capsule)
            .scaleEffect(configuration.isPressed ? 0.97 : 1).animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct QuietButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.lexend(17, .medium)).foregroundStyle(.white).multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.8).frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(.rect).opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct CloseButton: View {
    var fill = Style.panel
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white).frame(width: 44, height: 44).background(fill, in: .circle)
        }.accessibilityLabel("Close")
    }
}

/// A title on the left and something on the right.
struct TopBar<Side: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder var side: Side
    var body: some View {
        HStack(spacing: 12) {
            Text(title).font(.lexend(22, .semibold, relativeTo: .title2)).tight(-0.6).accessibilityAddTraits(.isHeader)
            Spacer()
            side
        }.frame(minHeight: 44)
    }
}

extension View {
    /// On an iPad the app opens in a window, and Apple's three window buttons lie on top of its left corner.
    func belowWindowButtons() -> some View { safeAreaPadding(.top, WindowButtons.height) }
}

enum WindowButtons {
    static let height: CGFloat = {
        // An iPhone app on an iPad is told that it runs on an iPhone, so ask for the machine itself.
        var system = utsname()
        uname(&system)
        let machine = withUnsafeBytes(of: &system.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
        return (ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? machine).hasPrefix("iPad") ? 34 : 0
    }()
}

extension View {
    /// Marks what scrolls, so that the tests can check that its end is never behind the buttons.
    func scrollingContent() -> some View { accessibilityElement(children: .contain).accessibilityIdentifier("content") }
}

/// A screen with its buttons fixed at the bottom. The rest scrolls only when it doesn't fit.
struct Page<Content: View, Buttons: View>: View {
    @ViewBuilder var content: Content
    @ViewBuilder var buttons: Buttons

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) { content }.scrollingContent().frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 26).padding(.top, 8).padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 4) { buttons }.padding(.horizontal, 26).padding(.top, 8).padding(.bottom, 8).background(Style.dark)
        }
        .background(Style.dark)
    }
}
