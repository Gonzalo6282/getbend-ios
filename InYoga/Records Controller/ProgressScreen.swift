import Charts
import SliceUI
import SwiftUI

/// The Progress tab (was Records): streak, this week, month calendar, minutes
/// chart, badges and the history, grouped by day.
struct ProgressScreen: View {
    @ObservedObject var model: ProgressModel
    var onStart: () -> Void

    private let blue = Color(hex: "#3E8CF7")
    private let violet = Color(hex: "#6842FF")
    private let ink = Color(hex: "#1D1D1D")
    private let card = Color(hex: "#F5F7FB")

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Progress")
                    .font(urbanist(34, .bold)).foregroundStyle(ink)
                    .padding(.top, 8)
                    .accessibilityAddTraits(.isHeader)

                if model.sessions.isEmpty {
                    empty
                } else {
                    streakCard
                    stats
                    weekChart
                    MonthCalendar(activeDays: model.activeDays, accent: blue)
                        .padding(16)
                        .background(card, in: RoundedRectangle(cornerRadius: 20))
                    badges
                    history
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
            // A comfortable column on iPad.
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
        .background(Color.white)
    }

    // MARK: Sections

    private var empty: some View {
        VStack(spacing: 14) {
            Image(systemName: "figure.flexibility")
                .font(.system(size: 56)).foregroundStyle(blue)
                .padding(.top, 40)
            Text("Your progress starts here")
                .font(urbanist(22, .bold)).foregroundStyle(ink)
            Text("Finish your first stretch to start a streak. Every session shows up here, on your calendar and in your badges.")
                .font(urbanist(16)).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button(action: onStart) {
                Text("Start stretching")
                    .font(urbanist(17, .bold)).foregroundStyle(.white)
                    .frame(maxWidth: 320, minHeight: 54)
                    .background(blue, in: Capsule())
            }
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
    }

    private var streakCard: some View {
        HStack(spacing: 16) {
            Image(systemName: "flame.fill")
                .font(.system(size: 40)).foregroundStyle(.white)
                .frame(width: 70, height: 70)
                .background(Color.white.opacity(0.18), in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(model.snapshot.streak == 1 ? "1 day streak" : "\(model.snapshot.streak) days streak")
                    .font(urbanist(26, .bold))
                Text(streakMessage)
                    .font(urbanist(15, .medium)).opacity(0.9)
            }
            .foregroundStyle(.white)
            Spacer(minLength: 0)
        }
        .padding(18)
        .background(LinearGradient(colors: [Color(hex: "#FF8A3D"), Color(hex: "#FF4E50")], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .combine)
    }

    private var streakMessage: String {
        let s = model.snapshot
        if s.streak == 0 { return "Stretch today to start a new streak. Best: \(s.bestStreak) days" }
        if !model.stretchedToday { return "Stretch today to keep it going. Best: \(s.bestStreak) days" }
        return s.streak >= s.bestStreak ? "Your best streak yet!" : "Best: \(s.bestStreak) days"
    }

    private var stats: some View {
        HStack(spacing: 10) {
            stat("\(model.snapshot.sessions)", model.snapshot.sessions == 1 ? "session" : "sessions", "checkmark.seal.fill", violet)
            stat("\(model.snapshot.minutes)", "minutes", "timer", blue)
            stat("\(model.weekMinutes)", "min this week", "calendar", .green)
        }
    }

    private func stat(_ value: String, _ label: String, _ symbol: String, _ tint: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: symbol).foregroundStyle(tint)
            Text(value).font(urbanist(24, .bold)).foregroundStyle(ink)
            Text(label).font(urbanist(13, .medium)).foregroundStyle(.secondary)
                .lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(card, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }

    private var weekChart: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("This week").font(urbanist(18, .bold)).foregroundStyle(ink)
            Chart(model.lastSevenDays, id: \.day) { item in
                BarMark(x: .value("Day", item.day, unit: .day), y: .value("Minutes", item.minutes))
                    .foregroundStyle(Calendar.current.isDateInToday(item.day) ? blue : blue.opacity(0.45))
                    .cornerRadius(6)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                }
            }
            .chartYAxis { AxisMarks(position: .leading) }
            .frame(height: 150)
            .accessibilityLabel("Minutes stretched each day this week")
        }
        .padding(16)
        .background(card, in: RoundedRectangle(cornerRadius: 20))
    }

    private var badges: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Badges").font(urbanist(18, .bold)).foregroundStyle(ink)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 82), spacing: 10)], spacing: 12) {
                ForEach(ProgressStore.milestones, id: \.self) { goal in
                    let earned = model.snapshot.sessions >= goal
                    VStack(spacing: 6) {
                        Image(systemName: earned ? "rosette" : "lock.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(earned ? .white : Color.gray.opacity(0.6))
                            .frame(width: 58, height: 58)
                            .background(earned ? AnyShapeStyle(violet) : AnyShapeStyle(Color.gray.opacity(0.15)), in: Circle())
                        Text(goal == 1 ? "First" : "\(goal)")
                            .font(urbanist(14, .bold)).foregroundStyle(earned ? ink : .secondary)
                        if !earned {
                            Text("\(goal - model.snapshot.sessions) to go")
                                .font(urbanist(11, .medium)).foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(earned ? "Badge earned: \(goal) sessions" : "Badge locked: \(goal) sessions, \(goal - model.snapshot.sessions) to go")
                }
            }
        }
        .padding(16)
        .background(card, in: RoundedRectangle(cornerRadius: 20))
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("History").font(urbanist(18, .bold)).foregroundStyle(ink)
            ForEach(model.historyByDay, id: \.day) { group in
                Text(dayTitle(group.day))
                    .font(urbanist(14, .bold)).foregroundStyle(.secondary)
                    .padding(.top, 6)
                ForEach(group.sessions) { session in row(session) }
            }
        }
    }

    private func row(_ session: Session) -> some View {
        HStack(spacing: 12) {
            icon(for: session)
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 3) {
                Text(session.name).font(urbanist(16, .semibold)).foregroundStyle(ink).lineLimit(2)
                Text(details(session)).font(urbanist(13, .medium)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            if session.source == .watch {
                Image(systemName: "applewatch").foregroundStyle(.secondary)
                    .accessibilityLabel("Done on Apple Watch")
            }
        }
        .padding(12)
        .background(card, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func icon(for session: Session) -> some View {
        if let name = model.stretchIcon(for: session.name), let image = UIImage(named: name) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            Image(systemName: session.kind == .stretch ? "figure.cooldown" : "figure.flexibility")
                .font(.system(size: 22)).foregroundStyle(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(session.kind == .stretch ? violet : blue)
        }
    }

    private func details(_ session: Session) -> String {
        let length = session.kind == .workout ? "\(session.minutes) min" : "\(session.seconds) sec"
        let kind = session.kind == .workout ? "Workout" : "Stretch"
        let time = session.date.formatted(date: .omitted, time: .shortened)
        return [kind, length, session.level, time].compactMap { $0 }.joined(separator: " · ")
    }

    private func dayTitle(_ day: Date) -> String {
        if Calendar.current.isDateInToday(day) { return "Today" }
        if Calendar.current.isDateInYesterday(day) { return "Yesterday" }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }
}

/// A month grid: days with a session are filled; arrows go to other months.
struct MonthCalendar: View {
    let activeDays: Set<Date>
    let accent: Color
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(month.formatted(.dateTime.month(.wide).year()))
                    .font(urbanist(18, .bold))
                Spacer()
                Button { shift(-1) } label: { Image(systemName: "chevron.left") }
                    .accessibilityLabel("Previous month")
                Button { shift(1) } label: { Image(systemName: "chevron.right") }
                    .accessibilityLabel("Next month")
                    .disabled(calendar.isDate(month, equalTo: .now, toGranularity: .month))
            }
            .foregroundStyle(Color(hex: "#1D1D1D"))
            let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol).font(urbanist(12, .bold)).foregroundStyle(.secondary)
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { _, day in
                    if let day { dayCell(day) } else { Color.clear.frame(height: 34) }
                }
            }
            Text("\(daysThisMonth) \(daysThisMonth == 1 ? "day" : "days") stretched")
                .font(urbanist(13, .medium)).foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func dayCell(_ day: Date) -> some View {
        let active = activeDays.contains(day)
        let today = calendar.isDateInToday(day)
        return Text("\(calendar.component(.day, from: day))")
            .font(urbanist(14, active ? .bold : .medium))
            .foregroundStyle(active ? .white : Color(hex: "#1D1D1D"))
            .frame(width: 34, height: 34)
            .background(active ? AnyShapeStyle(accent) : AnyShapeStyle(Color.clear), in: Circle())
            .overlay(Circle().stroke(today ? accent : .clear, lineWidth: 2))
            .frame(maxWidth: .infinity)
            .accessibilityLabel(day.formatted(date: .long, time: .omitted) + (active ? ", stretched" : ""))
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    /// Leading blanks, then each day of the month.
    private var cells: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let weekday = calendar.component(.weekday, from: month)
        let blanks = (weekday - calendar.firstWeekday + 7) % 7
        let days = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: month) }
        return Array(repeating: nil, count: blanks) + days
    }

    private var daysThisMonth: Int {
        activeDays.filter { calendar.isDate($0, equalTo: month, toGranularity: .month) }.count
    }

    private func shift(_ months: Int) {
        if let next = calendar.date(byAdding: .month, value: months, to: month) { month = next }
    }
}

/// What the Progress tab shows; reloaded when the tab appears or sessions arrive.
final class ProgressModel: ObservableObject {
    @Published private(set) var sessions: [Session] = []
    @Published private(set) var snapshot = ProgressStore.Snapshot(sessions: 0, minutes: 0, streak: 0, bestStreak: 0, week: [], newMilestone: nil)
    @Published private(set) var activeDays: Set<Date> = []
    @Published private(set) var lastSevenDays: [(day: Date, minutes: Int)] = []

    private let stretchIcons: [String: String] = Dictionary(
        Collection.fetchCollection().map { ($0.programName.lowercased(), $0.imageName) }, uniquingKeysWith: { a, _ in a })

    func reload() {
        let store = ProgressStore()
        sessions = store.sessions
        snapshot = store.snapshot()
        activeDays = store.activeDays()
        lastSevenDays = store.minutesLastSevenDays()
    }

    var weekMinutes: Int { lastSevenDays.reduce(0) { $0 + $1.minutes } }
    var stretchedToday: Bool { activeDays.contains(Calendar.current.startOfDay(for: .now)) }

    var historyByDay: [(day: Date, sessions: [Session])] {
        let groups = Dictionary(grouping: sessions) { Calendar.current.startOfDay(for: $0.date) }
        return groups.keys.sorted(by: >).map { ($0, groups[$0]!.sorted { $0.date > $1.date }) }
    }

    func stretchIcon(for name: String) -> String? { stretchIcons[name.lowercased()] }
}

func urbanist(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
    .custom("Urbanist", size: size).weight(weight)
}
