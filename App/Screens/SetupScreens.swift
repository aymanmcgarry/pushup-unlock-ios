import SwiftUI

struct OpeningScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.fit) private var fit
    var body: some View {
        Page {
            HStack(spacing: 11) {
                Image("mark").resizable().frame(width: 40, height: 40).overlay { RoundedRectangle(cornerRadius: 9).stroke(Style.edge, lineWidth: 1) }
                Text(AppInfo.name).font(.lexend(22, .semibold, relativeTo: .title2)).tight(-0.6)
            }.accessibilityElement(children: .combine)
            Ring(lit: 10, thickness: 0.123).overlay { Image("figure-pushUps").resizable().scaledToFit().padding(72 * fit) }
                .frame(maxWidth: 324 * fit).frame(maxWidth: .infinity).padding(.vertical, 34 * fit)
            Title("Push-ups open your apps", size: 42)
            Note("1 push-up is 1 minute. Locking apps is free, with no account.").padding(.top, 14)
        } buttons: {
            Button("Start") { model.stage = .placing }.buttonStyle(MainButton())
        }
    }
}

struct PlacingScreen: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        Page {
            Title("Lean your phone on a wall", size: 42).padding(.top, 14)
            Note("Put it on the floor, screen facing you, about three steps away. The camera counts for you.").padding(.top, 16)
            PlacingPicture()
                // The iPhone Duo keeps its clock beside the page. The wall goes on under it, to the edge of the screen.
                .background(alignment: .trailing) { Style.panel.frame(width: 120).offset(x: 119) }
                .environment(\.layoutDirection, .leftToRight) // the drawing doesn't turn around
                .padding(.horizontal, -26).padding(.top, 60)
        } buttons: {
            Button("Continue") { model.startSet(.test) }.buttonStyle(MainButton())
            Button("Test it later") { Task { await model.chooseApps() } }.buttonStyle(QuietButton())
        }
    }
}

/// The phone leaning on the wall, looking at someone doing a push-up.
private struct PlacingPicture: View {
    var body: some View {
        Canvas { context, size in
            let unit = size.width / 390, floor = 222 * unit
            context.fill(Path(CGRect(x: 0, y: floor, width: size.width, height: 38 * unit)), with: .color(Style.panel))
            context.fill(Path(CGRect(x: 354 * unit, y: 0, width: 36 * unit, height: floor)), with: .color(Style.panel))
            var sight = Path()
            for (from, to) in [((302.0, 168.0), (70.0, 62.0)), ((302, 190), (40, 204))] {
                sight.move(to: CGPoint(x: from.0 * unit, y: from.1 * unit)); sight.addLine(to: CGPoint(x: to.0 * unit, y: to.1 * unit))
            }
            context.stroke(sight, with: .color(Style.lime), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [3, 9]))
            var phone = context
            phone.translateBy(x: 334 * unit, y: 220 * unit)
            phone.rotate(by: .degrees(14))
            phone.fill(Path(roundedRect: CGRect(x: -12 * unit, y: -92 * unit, width: 14 * unit, height: 92 * unit), cornerRadius: 5 * unit), with: .color(Style.lime))
            let person = context.resolve(Image("figure-pushUps"))
            let wide = 236 * unit, tall = wide * person.size.height / person.size.width
            context.draw(person, in: CGRect(x: 30 * unit, y: floor - tall + 2 * unit, width: wide, height: tall))
        }
        .aspectRatio(390 / 260, contentMode: .fit).accessibilityHidden(true)
    }
}

struct CounterWorksScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.fit) private var fit
    var body: some View {
        Page {
            Ring(lit: 3, pieces: 3).overlay { Image(systemName: "checkmark").font(.system(size: 76 * fit, weight: .semibold)) }
                .frame(width: 298 * fit).frame(maxWidth: .infinity).padding(.vertical, 50 * fit)
            Title("It counted all three", size: 42)
            Note("Next, Apple asks for Screen Time access. That is how your apps get locked. We never see which ones you pick.").padding(.top, 16)
        } buttons: {
            Button("Continue") { Task { await model.chooseApps(isExplained: true) } }.buttonStyle(MainButton())
        }
    }
}

struct SetSizeScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.fit) private var fit
    var body: some View {
        let size = model.settings.setSize
        Page {
            Title("How many to open your apps?", size: 38).padding(.top, 10)
            NumberRing(number: size, unit: String(localized: "push-ups"), lit: size, pieces: size, width: 266 * fit).frame(maxWidth: .infinity).padding(.vertical, 26 * fit)
            Text("That opens them for \(size) minutes").font(.lexend(18, .medium)).frame(maxWidth: .infinity)
            HStack(spacing: 10) {
                ForEach(Settings.setSizes, id: \.self) { choice in
                    Button { model.change { $0.setSize = choice } } label: {
                        Text("\(choice)").font(.lexend(24, .semibold)).foregroundStyle(choice == size ? Style.dark : .white)
                            .frame(maxWidth: .infinity, minHeight: 66).background(choice == size ? .white : Style.panel, in: .capsule)
                    }.accessibilityAddTraits(choice == size ? .isSelected : [])
                }
            }.padding(.top, 20)
            Note("Knee push-ups count too.").frame(maxWidth: .infinity).padding(.top, 22)
        } buttons: {
            Button("Lock my apps") { model.lockApps() }.buttonStyle(MainButton())
        }
    }
}

/// Says in our own words what Apple is about to ask, and why. It has no way around Apple's question, as Apple wants it.
struct ExplainingScreen: View {
    let permission: Permission
    @Environment(AppModel.self) private var model
    @Environment(\.fit) private var fit

    private var words: (icon: String, title: LocalizedStringKey, note: LocalizedStringKey) {
        switch permission {
        case .screenTime: ("hourglass", "Let it lock your apps", "Next, Apple asks for Screen Time access. That is how your apps get locked. We never see which ones you pick.")
        case .camera: ("camera", "Let the camera count", "Next, Apple asks for camera access. The camera sees you move and counts. Pictures are never saved or sent.")
        case .notifications: ("bell", "One minute left", "Next, Apple asks about notifications. You get one when your minutes are almost used up, and no others.")
        }
    }

    var body: some View {
        Page {
            Ring(lit: 10).overlay { Image(systemName: words.icon).font(.system(size: 76 * fit, weight: .medium)) }
                .frame(width: 298 * fit).frame(maxWidth: .infinity).padding(.vertical, 46 * fit)
            Title(words.title)
            Note(words.note).padding(.top, 14)
        } buttons: {
            Button("Continue") { Task { await model.goOn(to: permission) } }.buttonStyle(MainButton())
        }
    }
}

struct RefusedScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.fit) private var fit
    @Environment(\.openURL) private var openURL
    var body: some View {
        Page {
            Ring(lit: 0).overlay { Image(systemName: "lock").font(.system(size: 76 * fit, weight: .medium)) }
                .frame(width: 298 * fit).frame(maxWidth: .infinity).padding(.vertical, 46 * fit)
            Title("Apps can’t lock yet")
            Note("\(AppInfo.name) needs Screen Time access, and it is turned off. Turn it on in iPhone Settings, then come back here.").padding(.top, 14)
        } buttons: {
            Button("Open Settings") { if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) } }.buttonStyle(MainButton())
            Button("Just count push-ups") { model.useWithoutLocks() }.buttonStyle(QuietButton())
        }
    }
}
