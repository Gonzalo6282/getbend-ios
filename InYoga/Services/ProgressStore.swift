import Foundation

/// Every finished session (this device, the Apple Watch, and GetBend 1.0's
/// history), and the numbers worked out from it: totals, streaks, badges,
/// days stretched. Saved in UserDefaults.
struct ProgressStore {
    struct Snapshot: Equatable {
        var sessions: Int
        var minutes: Int
        var streak: Int
        var bestStreak: Int
        /// The 7 days ending today: true where at least one session was done.
        var week: [Bool]
        /// The badge earned by this session, if any.
        var newMilestone: Milestone?
    }

    struct Milestone: Equatable, Hashable {
        let sessions: Int
        var title: String {
            sessions == 1 ? "First workout" : "\(sessions) workouts"
        }
    }

    /// Session counts that earn a badge.
    static let milestones = [1, 3, 7, 14, 30, 50, 100]

    /// Posted when sessions are added (e.g. from the Watch), on the main thread.
    static let didChange = Notification.Name("ProgressStoreDidChange")

    let defaults: UserDefaults
    var calendar = Calendar.current

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    private static let logKey = "sessionLog"

    // MARK: Sessions

    /// All sessions, oldest first.
    var sessions: [Session] {
        guard let data = defaults.data(forKey: Self.logKey),
              let list = try? JSONDecoder().decode([Session].self, from: data) else { return [] }
        return list
    }

    /// Adds sessions not already saved (same id). Returns how many were new.
    @discardableResult
    func add(_ new: [Session]) -> Int {
        var list = sessions
        let known = Set(list.map(\.id))
        let fresh = new.filter { !known.contains($0.id) }
        guard !fresh.isEmpty else { return 0 }
        list.append(contentsOf: fresh)
        list.sort { $0.date < $1.date }
        if let data = try? JSONEncoder().encode(list) { defaults.set(data, forKey: Self.logKey) }
        return fresh.count
    }

    /// Records one finished session and returns the new totals.
    func record(_ session: Session) -> Snapshot {
        add([session])
        let all = sessions
        var result = snapshot(of: all, on: session.date)
        result.newMilestone = Self.milestones.contains(all.count) ? Milestone(sessions: all.count) : nil
        return result
    }

    /// 1.0-style call: a session of `minutes` now (used by tests).
    func recordWorkout(minutes: Int, on date: Date = .now) -> Snapshot {
        record(Session(date: date, name: "Workout", seconds: minutes * 60, kind: .workout))
    }

    // MARK: Numbers

    /// Totals and streaks as of `date` (today by default).
    func snapshot(on date: Date = .now) -> Snapshot { snapshot(of: sessions, on: date) }

    private func snapshot(of all: [Session], on date: Date) -> Snapshot {
        let today = calendar.startOfDay(for: date)
        let days = Set(all.map { calendar.startOfDay(for: $0.date) })
        let week = (0..<7).reversed().map { back -> Bool in
            guard let day = calendar.date(byAdding: .day, value: -back, to: today) else { return false }
            return days.contains(day)
        }
        return Snapshot(sessions: all.count, minutes: all.reduce(0) { $0 + $1.minutes },
                        streak: currentStreak(days: days, today: today), bestStreak: bestStreak(days: days),
                        week: week, newMilestone: nil)
    }

    /// Days in a row up to today; still counts if the last day was yesterday.
    private func currentStreak(days: Set<Date>, today: Date) -> Int {
        var day = today
        if !days.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today), days.contains(yesterday) else { return 0 }
            day = yesterday
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    private func bestStreak(days: Set<Date>) -> Int {
        var best = 0, run = 0
        var previous: Date?
        for day in days.sorted() {
            if let previous, calendar.date(byAdding: .day, value: 1, to: previous) == day { run += 1 } else { run = 1 }
            best = max(best, run)
            previous = day
        }
        return best
    }

    /// Days with at least one session.
    func activeDays() -> Set<Date> { Set(sessions.map { calendar.startOfDay(for: $0.date) }) }

    /// Minutes per day for the 7 days ending today, oldest first.
    func minutesLastSevenDays(today: Date = .now) -> [(day: Date, minutes: Int)] {
        let start = calendar.startOfDay(for: today)
        let all = sessions
        return (0..<7).reversed().compactMap { back in
            guard let day = calendar.date(byAdding: .day, value: -back, to: start) else { return nil }
            let minutes = all.filter { calendar.isDate($0.date, inSameDayAs: day) }.reduce(0) { $0 + $1.minutes }
            return (day, minutes)
        }
    }

    // MARK: GetBend 1.0 history

    /// Copies the 1.0 Records history into the log, once.
    /// `records` are (date text "dd MMMM yy", name, duration "8 min" / "45 sec", level).
    func importLegacy(_ records: [(date: String, name: String, duration: String, level: String?)]) {
        let key = "sessionLogImportedLegacy"
        guard !defaults.bool(forKey: key) else { return }
        let parsers: [DateFormatter] = [Locale.current, Locale(identifier: "en_US_POSIX")].map { locale in
            let f = DateFormatter()
            f.locale = locale
            f.dateFormat = "dd MMMM yy"
            return f
        }
        let imported: [Session] = records.compactMap { record in
            guard let day = parsers.lazy.compactMap({ $0.date(from: record.date) }).first else { return nil }
            let parts = record.duration.split(separator: " ")
            let value = Int(parts.first ?? "") ?? 0
            let isMinutes = parts.dropFirst().first?.hasPrefix("min") ?? false
            return Session(date: day.addingTimeInterval(12 * 3600), name: record.name,
                           seconds: isMinutes ? value * 60 : value,
                           kind: isMinutes ? .workout : .stretch, level: record.level)
        }
        add(imported)
        defaults.set(true, forKey: key)
    }
}
