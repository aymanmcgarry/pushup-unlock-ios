import SwiftUI

struct WeekScreen: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let week = model.history.week(endingOn: .now), totals = model.history.weekTotals(endingOn: .now)
        let minutes = week.reduce(0) { $0 + $1.minutes }, best = week.max { $0.minutes < $1.minutes }
        let inARow = model.history.daysInARow(endingOn: .now)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TopBar(title: "This week") { CloseButton { model.page = nil } }
                // With push-ups alone the count leads. With several moves, only the minutes can be added up.
                VStack(alignment: .leading, spacing: 0) {
                    Text(tight: (totals.count == 1 ? totals[0].amount : minutes).formatted(), by: -4.5).font(.lexend(92, .semibold, relativeTo: .largeTitle)).padding(.top, 18)
                    Note(summary(totals, minutes))
                }.accessibilityElement(children: .combine) // the sentence starts with the number
                HStack(alignment: .bottom, spacing: 9) { ForEach(week) { column($0, most: best?.minutes ?? 0) } }.frame(height: 372, alignment: .bottom).padding(.top, 34)
                if let best, best.minutes > 0 {
                    Text("Best day: \(dayName(best)), \(best.minutes) min").font(.lexend(17, .medium)).frame(maxWidth: .infinity).padding(.top, 34)
                }
                if inARow > 1 { Text("Days in a row: \(inARow)").font(.lexend(17)).foregroundStyle(Style.soft).frame(maxWidth: .infinity).padding(.top, 6) }
            }.scrollingContent().padding(.horizontal, 26).padding(.vertical, 8)
        }.scrollBounceBehavior(.basedOnSize)
    }

    private func summary(_ totals: [(move: Move, amount: Int)], _ minutes: Int) -> String {
        switch totals.count {
        case 0: String(localized: "Your first set will show up here.")
        case 1 where !totals[0].move.isHeld: String(localized: "\(totals[0].move.titleInside), \(minutes) minutes earned")
        case 1: String(localized: "seconds of plank, \(minutes) minutes earned")
        default: String(localized: "minutes earned") + "\n" + totals.map { $0.move.phrase($0.amount) }.formatted(.list(type: .and, width: .narrow))
        }
    }

    private func dayName(_ bar: History.Bar) -> String {
        guard !bar.isToday, let index = Calendar.current.shortWeekdaySymbols.firstIndex(of: bar.label) else { return bar.label.lowercased() }
        return Calendar.current.weekdaySymbols[(index + 1) % 7]
    }

    /// One block for every five minutes, or more on a week with very long days so that it still fits.
    private func column(_ bar: History.Bar, most: Int) -> some View {
        let step = max(5, Int((Double(most) / 12).rounded(.up))), blocks = Int((Double(bar.minutes) / Double(step)).rounded(.up))
        return VStack(spacing: 5) {
            Text("\(bar.minutes)").font(.fixedLexend(18, .semibold)).padding(.bottom, 4).minimumScaleFactor(0.6).lineLimit(1)
            ForEach((0..<blocks).reversed(), id: \.self) { RoundedRectangle(cornerRadius: 4).fill(Style.ring[min(9, $0)]).frame(height: 20) }
            Text(bar.label).font(.fixedLexend(13, bar.isToday ? .semibold : .regular)).foregroundStyle(bar.isToday ? .white : Style.soft).lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: 60).frame(width: 0).padding(.top, 6) // long words for today must not make the column wider
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore).accessibilityLabel("\(bar.label), \(bar.minutes) minutes")
    }
}
