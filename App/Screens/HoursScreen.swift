import SwiftUI

/// When the apps lock: around the clock, or at set times on chosen days. Free, like everything about locking.
struct HoursScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.fit) private var fit
    @State private var hours: LockHours

    init(hours: LockHours) { _hours = State(initialValue: hours) }

    var body: some View {
        let isChanged = hours != model.settings.hours
        Page {
            TopBar(title: "Lock hours") { CloseButton { model.page = nil } }
            DayRing(hours: hours).frame(width: 220 * fit).frame(maxWidth: .infinity).padding(.vertical, 22 * fit)
            HStack(spacing: 10) {
                choice("Always", isOn: false)
                choice("Set times", isOn: true)
            }
            if hours.isOn {
                HStack(spacing: 6) { ForEach(LockHours.weekdays, id: \.self) { day($0) } }.padding(.top, 20)
                VStack(spacing: 0) {
                    time("From", $hours.start)
                    time("Until", $hours.end, isNextDay: hours.end <= hours.start)
                }.padding(.top, 10)
            }
            Note(hours.isOn ? "Outside these hours your apps are open, and your earned minutes wait." : "Your apps are locked day and night until you do a set.").padding(.top, 18)
        } buttons: {
            if isChanged, model.costsASet(hours) { Text("Changing the hours costs one set").font(.lexend(15)).foregroundStyle(Style.soft) }
            Button("Save") { model.chooseHours(hours) }.buttonStyle(MainButton()).disabled(!isChanged).opacity(isChanged ? 1 : 0.45).accessibilityIdentifier("save-hours")
        }
        .animation(.easeOut(duration: 0.2), value: hours.isOn)
    }

    private func choice(_ title: LocalizedStringKey, isOn: Bool) -> some View {
        Button { hours.isOn = isOn } label: {
            Text(title).font(.lexend(18, .semibold)).foregroundStyle(hours.isOn == isOn ? Style.dark : .white).lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: 56).background(hours.isOn == isOn ? .white : Style.panel, in: .capsule)
        }.accessibilityAddTraits(hours.isOn == isOn ? .isSelected : [])
    }

    /// One day always stays on. Without any, nothing would ever lock.
    private func day(_ day: Int) -> some View {
        let isOn = hours.days.contains(day)
        return Button {
            if !isOn { hours.days.insert(day) } else if hours.days.count > 1 { hours.days.remove(day) }
        } label: {
            Text(Calendar.current.veryShortStandaloneWeekdaySymbols[day - 1]).font(.custom("Lexend-SemiBold", fixedSize: 17)).foregroundStyle(isOn ? Style.dark : .white)
                .frame(maxWidth: .infinity, minHeight: 46).background(isOn ? .white : Style.panel, in: .circle)
        }
        .accessibilityLabel(Calendar.current.standaloneWeekdaySymbols[day - 1]).accessibilityAddTraits(isOn ? .isSelected : []).accessibilityIdentifier("day-\(day)")
    }

    private func time(_ title: LocalizedStringKey, _ minutes: Binding<Int>, isNextDay: Bool = false) -> some View {
        DatePicker(selection: Binding { LockHours.date(minutes.wrappedValue) } set: { minutes.wrappedValue = LockHours.minutes($0) }, displayedComponents: .hourAndMinute) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.lexend(18, .medium))
                if isNextDay { Text("The next day").font(.lexend(15)).foregroundStyle(Style.soft) }
            }
        }
        .tint(Style.lime).padding(.vertical, 8).frame(minHeight: 62)
        .overlay(alignment: .bottom) { Style.line.frame(height: 1) }
    }
}

/// The day as a ring of 24 hours with midnight at the top. The locked hours are lit.
private struct DayRing: View {
    let hours: LockHours

    var body: some View {
        let lit = hours.hoursOfTheDay
        ZStack {
            ForEach(lit.indices, id: \.self) { hour in
                RingPiece(index: hour, of: 24, thickness: 0.13).fill(lit[hour] ? Style.ring[hour * 10 / 24] : Style.panel)
            }
        }
        .animation(.easeOut(duration: 0.25), value: lit)
        .aspectRatio(1, contentMode: .fit)
        .overlay {
            VStack(spacing: 2) {
                Text(hours.lengthText).font(.custom("Lexend-SemiBold", fixedSize: 44)).tracking(-1.5).lineLimit(1).minimumScaleFactor(0.4)
                Text("a day").font(.custom("Lexend-Regular", fixedSize: 16)).foregroundStyle(Style.soft)
            }.padding(.horizontal, 40)
        }
        .accessibilityElement(children: .combine)
    }
}

extension LockHours {
    /// 1 is Sunday. In the order this phone's calendar shows them.
    static var weekdays: [Int] { (0..<7).map { (Calendar.current.firstWeekday - 1 + $0) % 7 + 1 } }

    static func date(_ minutes: Int) -> Date { Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now }
    static func minutes(_ date: Date) -> Int { Calendar.current.component(.hour, from: date) * 60 + Calendar.current.component(.minute, from: date) }

    /// "8h 30m", in the phone's language.
    var lengthText: String {
        let format = DateComponentsFormatter()
        // In Chinese the short form of "8 hours" reads as "8 o'clock".
        format.unitsStyle = Locale.current.language.languageCode == .chinese ? .short : .abbreviated
        format.allowedUnits = [.hour, .minute]
        return format.string(from: TimeInterval((isOn ? length : Self.day) * 60)) ?? ""
    }

    /// "Mon – Fri, 9:00 AM – 5:00 PM"
    var summary: String {
        let names = Calendar.current.shortStandaloneWeekdaySymbols, chosen = Self.weekdays.filter(days.contains)
        let places = Self.weekdays.indices.filter { days.contains(Self.weekdays[$0]) }
        let when = if chosen.count == 7 { String(localized: "Every day") }
            else if chosen.count > 2, places.last! - places.first! == chosen.count - 1 { "\(names[chosen.first! - 1]) – \(names[chosen.last! - 1])" }
            else { chosen.map { names[$0 - 1] }.formatted(.list(type: .and, width: .narrow)) }
        return "\(when), \(Self.text(start)) – \(Self.text(end))"
    }

    private static func text(_ minutes: Int) -> String { date(minutes).formatted(date: .omitted, time: .shortened) }

    /// "5:00 PM" today, "Mon 9:00 AM" on another day.
    static func moment(_ date: Date) -> String {
        Calendar.current.isDateInToday(date) ? date.formatted(date: .omitted, time: .shortened) : date.formatted(.dateTime.weekday(.abbreviated).hour().minute())
    }
}
