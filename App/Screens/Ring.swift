import SwiftUI

/// A ring of separate pieces, one for each push-up or minute.
struct Ring: View {
    var lit: Int
    var pieces = 10
    /// Leave out for the ten ring colors.
    var color: Color?
    var off = Style.panel
    /// How thick the ring is, as a part of its width.
    var thickness = 0.13

    var body: some View {
        ZStack {
            ForEach(0..<pieces, id: \.self) { piece in
                RingPiece(index: piece, of: pieces, thickness: thickness)
                    .fill(piece < lit ? color ?? Style.ring[min(9, piece * 10 / max(1, pieces))] : off)
            }
        }
        .animation(.easeOut(duration: 0.25), value: lit)
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

struct RingPiece: Shape {
    let index: Int, of: Int
    let thickness: Double

    init(index: Int, of: Int, thickness: Double) { self.index = index; self.of = of; self.thickness = thickness }

    /// Rings run clockwise in every language, like a clock.
    var layoutDirectionBehavior: LayoutDirectionBehavior { .fixed }

    func path(in rect: CGRect) -> Path {
        let width = min(rect.width, rect.height), step = 360 / Double(of), start = -90 + (Double(index) + 0.09) * step
        var line = Path()
        line.addArc(center: CGPoint(x: rect.midX, y: rect.midY), radius: width * (1 - thickness) / 2,
                    startAngle: .degrees(start), endAngle: .degrees(start + step * 0.82), clockwise: false)
        return line.strokedPath(StrokeStyle(lineWidth: width * thickness, lineCap: .butt))
    }
}

/// The big ring with a number in the middle.
struct NumberRing: View {
    let number: Int
    var unit: String?
    var lit: Int
    var pieces = 10
    var width: CGFloat = 304
    var off = Style.panel

    var body: some View {
        Ring(lit: lit, pieces: pieces, off: off).overlay {
            VStack(spacing: 0) {
                Text(tight: number.formatted(), by: -width * 0.02).font(.fixedLexend(width * 0.4, .semibold)).monospacedDigit()
                    .contentTransition(.numericText(value: Double(number))).animation(.easeOut(duration: 0.2), value: number)
                if let unit { Text(unit).font(.fixedLexend(17)).foregroundStyle(Style.soft).padding(.top, -width * 0.05) }
            }
        }
        .frame(width: width, height: width)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(number) \(unit ?? "")")
    }
}

/// A move's figure inside its own ring.
struct MoveBadge: View {
    let move: Move
    let width: CGFloat
    var body: some View {
        Ring(lit: 10, color: move.color, thickness: 0.1).overlay {
            Image("figure-\(move.rawValue)").resizable().scaledToFit().frame(width: width * 0.6, height: width * 0.54)
        }.frame(width: width, height: width)
    }
}
