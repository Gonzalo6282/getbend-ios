import Foundation

/// Workouts done, minutes stretched, the daily streak and milestone badges.
/// Saved in UserDefaults; one call per finished workout.
struct ProgressStore {
    struct Snapshot: Equatable {
        var sessions: Int
        var minutes: Int
        var streak: Int
        var bestStreak: Int
        /// The 7 days ending today: true where at least one workout was done.
        var week: [Bool]
        /// The badge earned by this workout, if any.
        var newMilestone: Milestone?
    }

    struct Milestone: Equatable {
        let sessions: Int
        var title: String {
            sessions == 1 ? "First workout" : "\(sessions) workouts"
        }
    }

    /// Session counts that earn a badge.
    static let milestones = [1, 3, 7, 14, 30, 50, 100]

    let defaults: UserDefaults
    var calendar = Calendar.current

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    private enum Key {
        static let sessions = "progressSessions"
        static let minutes = "progressMinutes"
        static let streak = "progressStreak"
        static let bestStreak = "progressBestStreak"
        static let lastDay = "progressLastDay"
        static let days = "progressDays"
    }

    /// Records one finished workout and returns the new totals.
    func recordWorkout(minutes: Int, on date: Date = .now) -> Snapshot {
        let today = calendar.startOfDay(for: date)
        let sessions = defaults.integer(forKey: Key.sessions) + 1
        let total = defaults.integer(forKey: Key.minutes) + max(1, minutes)
        var streak = defaults.integer(forKey: Key.streak)
        if let last = defaults.object(forKey: Key.lastDay) as? Date {
            let gap = calendar.dateComponents([.day], from: calendar.startOfDay(for: last), to: today).day ?? 0
            if gap == 1 { streak += 1 } else if gap > 1 || streak == 0 { streak = 1 }
        } else {
            streak = 1
        }
        let best = max(streak, defaults.integer(forKey: Key.bestStreak))
        var days = Set((defaults.array(forKey: Key.days) as? [Double]) ?? [])
        days.insert(today.timeIntervalSince1970)
        // Keep the last 60 days only.
        let cutoff = calendar.date(byAdding: .day, value: -60, to: today)?.timeIntervalSince1970 ?? 0
        days = days.filter { $0 >= cutoff }

        defaults.set(sessions, forKey: Key.sessions)
        defaults.set(total, forKey: Key.minutes)
        defaults.set(streak, forKey: Key.streak)
        defaults.set(best, forKey: Key.bestStreak)
        defaults.set(today, forKey: Key.lastDay)
        defaults.set(Array(days), forKey: Key.days)

        let week = (0..<7).reversed().map { back -> Bool in
            guard let day = calendar.date(byAdding: .day, value: -back, to: today) else { return false }
            return days.contains(day.timeIntervalSince1970)
        }
        let milestone = Self.milestones.contains(sessions) ? Milestone(sessions: sessions) : nil
        return Snapshot(sessions: sessions, minutes: total, streak: streak, bestStreak: best, week: week, newMilestone: milestone)
    }
}
