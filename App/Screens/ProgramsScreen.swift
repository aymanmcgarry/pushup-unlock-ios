import SwiftUI

/// One piece for each of the 28 days, in the color of that day's move. Days still to do are dim.
struct ProgramRing: View {
    let program: Program
    var run: ProgramRun?
    var thickness = 0.13

    var body: some View {
        let sessions = program.sessions, done = run?.finished(in: program) ?? 0
        ZStack {
            ForEach(sessions.indices, id: \.self) { day in
                RingPiece(index: day, of: sessions.count, thickness: thickness).fill(sessions[day].move.color.opacity(done == 0 || day < done ? 1 : 0.28))
            }
        }.aspectRatio(1, contentMode: .fit).accessibilityHidden(true)
    }
}

/// Every program: what is new, what is open, and what is coming.
struct ProgramsScreen: View {
    @Environment(AppModel.self) private var model
    @State private var shown: Program?

    var body: some View {
        let today = Day.key(.now), open = Program.open(on: today), coming = Program.coming(on: today)
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                TopBar(title: "4-week programs") { CloseButton { model.page = nil } }.padding(.horizontal, 12).padding(.bottom, 8)
                ForEach(open) { program in
                    Button { shown = program } label: { row(program, state(program, today)) }.buttonStyle(.plain).accessibilityIdentifier("program-\(program.id)")
                }
                if !coming.isEmpty {
                    Text("Coming").font(.lexend(19, .semibold)).accessibilityAddTraits(.isHeader).padding(.leading, 12).padding(.top, 22)
                    ForEach(coming) { row($0, String(localized: "Opens \($0.month) 1"), isOpen: false) }
                }
            }.padding(.horizontal, 14).padding(.vertical, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .fullScreenCover(item: $shown) { program in
            ProgramScreen(program: program).foregroundStyle(.white).background(Style.dark).dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        #if DEBUG
        .onAppear { if UserDefaults.standard.integer(forKey: "demo") == 25 { shown = open[0] } }
        #endif
    }

    private func state(_ program: Program, _ today: String) -> String {
        let run = model.settings.run(of: program), done = run.finished(in: program)
        if model.settings.program == program { return String(localized: "Following, day \(run.position(on: today, in: program).index + 1)") }
        if run.isComplete(in: program) { return String(localized: "Finished") }
        if done > 0 { return String(localized: "\(done) of \(program.sessions.count) days done") }
        return program.isNew(on: today) ? String(localized: "New this month") : String(localized: "Open")
    }

    private func row(_ program: Program, _ state: String, isOpen: Bool = true) -> some View {
        HStack(spacing: 16) {
            ProgramRing(program: program, run: model.settings.runs[program.id]).frame(width: 82, height: 82)
            VStack(alignment: .leading, spacing: 3) {
                Text(program.name).font(.lexend(21, .semibold)).tracking(-0.4)
                Text(program.line).font(.lexend(16)).foregroundStyle(Style.soft).fixedSize(horizontal: false, vertical: true)
                Text(state).font(.lexend(15, .medium)).foregroundStyle(isOpen ? Style.lime : Style.soft)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12).padding(.vertical, 10).frame(minHeight: 104)
        .background(model.settings.program == program ? Style.panel : .clear, in: .rect(cornerRadius: 26)).contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

/// One program, day by day. Anyone can look; following it is part of the plan.
private struct ProgramScreen: View {
    let program: Program
    @Environment(AppModel.self) private var model
    @Environment(Purchases.self) private var purchases
    @Environment(\.dismiss) private var dismiss
    @State private var paying = false

    var body: some View {
        let run = model.settings.run(of: program), done = run.finished(in: program), isFollowing = model.settings.program == program
        Page {
            HStack { Spacer(); CloseButton { dismiss() } }.padding(.trailing, -8)
            HStack(spacing: 20) {
                ProgramRing(program: program, run: run).frame(width: 112, height: 112)
                    .overlay { VStack(spacing: 0) { Text("\(done)").font(.custom("Lexend-SemiBold", fixedSize: 32)); Text("of \(program.sessions.count)").font(.custom("Lexend-Regular", fixedSize: 14)).foregroundStyle(Style.soft) } }
                    .accessibilityElement(children: .ignore).accessibilityLabel("\(done) of \(program.sessions.count) days done")
                VStack(alignment: .leading, spacing: 8) { Title(program.name, size: 34); Note(program.line) }
            }
            ForEach(program.weeks.indices, id: \.self) { week in
                Text("Week \(week + 1)").font(.lexend(17, .medium)).padding(.top, 24).accessibilityAddTraits(.isHeader)
                HStack(spacing: 6) {
                    ForEach(program.weeks[week].indices, id: \.self) { day in square(program.weeks[week][day], isDone: week * 7 + day < done) }
                }.padding(.top, 10)
            }
            Note("The number is how many sets to do that day. Miss a day and the program waits for you.").padding(.top, 24)
        } buttons: {
            if isFollowing {
                Button("Stop following") { model.choose(.pushUps); dismiss() }.buttonStyle(MainButton(fill: .white))
            } else {
                Button((run.isComplete(in: program) ? "Start again" : done > 0 ? "Go on" : "Start this program") as LocalizedStringKey) {
                    if purchases.isPaid { start() } else { paying = true }
                }.buttonStyle(MainButton()).disabled(model.settings.countsWithoutCamera).opacity(model.settings.countsWithoutCamera ? 0.45 : 1).accessibilityIdentifier("follow")
                if model.settings.countsWithoutCamera { Text("Programs need the camera. Turn off “Count without the camera” in Settings.").font(.lexend(14)).foregroundStyle(Style.soft) }
            }
        }
        .fullScreenCover(isPresented: $paying) {
            PayScreen { start() }.foregroundStyle(.white).background(Style.dark).dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
    }

    private func start() {
        model.follow(program)
        model.page = nil
    }

    private func square(_ session: Program.Session, isDone: Bool) -> some View {
        VStack(spacing: 4) {
            Image("figure-\(session.move.rawValue)").resizable().renderingMode(.template).scaledToFit().frame(height: 26)
            Text("\(session.sets)").font(.custom("Lexend-SemiBold", fixedSize: 15))
        }
        .foregroundStyle(isDone ? Style.dark : session.move.color)
        .padding(.horizontal, 5).frame(maxWidth: .infinity, minHeight: 62).background(isDone ? session.move.color : Style.panel, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(session.sets == 1 ? "\(session.move.title), 1 set" : "\(session.move.title), \(session.sets) sets").accessibilityValue(isDone ? "Done" : "")
    }
}
