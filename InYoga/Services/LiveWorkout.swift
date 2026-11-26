import ActivityKit
import Foundation
import UserNotifications

/// The workout screen's side of the Lock Screen timer.
protocol LiveWorkoutScreen: AnyObject {
    func liveWorkoutToggle()
    func liveWorkoutStop()
}

/// Starts, updates and ends the Lock Screen / Dynamic Island timer, and passes
/// its Pause and Stop buttons to the open workout screen. Also schedules the
/// "done" notification for when the time runs out with the phone locked.
@MainActor
final class LiveWorkout {
    static let shared = LiveWorkout()

    weak var screen: LiveWorkoutScreen?
    private var activity: Activity<WorkoutActivityAttributes>?
    private var listening = false
    static let doneNotificationID = "workout-done"

    /// Call once at launch: ends timers left from a previous run and listens for the buttons.
    func start() {
        guard !listening else { return }
        listening = true
        for leftover in Activity<WorkoutActivityAttributes>.activities {
            Task { await leftover.end(nil, dismissalPolicy: .immediate) }
        }
        NotificationCenter.default.addObserver(forName: WorkoutControl.notification, object: nil, queue: .main) { note in
            let action = (note.userInfo?["action"] as? String).flatMap(WorkoutControl.Action.init(rawValue:))
            MainActor.assumeIsolated { LiveWorkout.shared.handle(action) }
        }
    }

    private func handle(_ action: WorkoutControl.Action?) {
        guard let action else { return }
        guard let screen else {
            // No workout open (the app was closed): just clear the Lock Screen.
            cancel()
            return
        }
        switch action {
        case .toggle: screen.liveWorkoutToggle()
        case .stop: screen.liveWorkoutStop()
        }
    }

    /// A workout started: shows the timer.
    func begin(name: String, kind: Session.Kind, totalSeconds: Int, remaining: TimeInterval) {
        cancel()
        let endDate = Date().addingTimeInterval(remaining)
        scheduleDone(name: name, at: endDate)
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = WorkoutActivityAttributes(name: name, kind: kind.rawValue, totalSeconds: totalSeconds)
        let state = WorkoutActivityAttributes.ContentState(endDate: endDate, pausedRemaining: nil)
        activity = try? Activity.request(attributes: attributes,
                                         content: ActivityContent(state: state, staleDate: endDate.addingTimeInterval(60)))
    }

    func paused(remaining: TimeInterval) {
        cancelDone()
        let state = WorkoutActivityAttributes.ContentState(endDate: Date().addingTimeInterval(remaining),
                                                           pausedRemaining: Int(remaining.rounded()))
        update(state, stale: nil)
    }

    func resumed(name: String, remaining: TimeInterval) {
        let endDate = Date().addingTimeInterval(remaining)
        scheduleDone(name: name, at: endDate)
        update(WorkoutActivityAttributes.ContentState(endDate: endDate, pausedRemaining: nil), stale: endDate.addingTimeInterval(60))
    }

    /// Time's up: shows "Done" for a couple of minutes, then disappears.
    func finished() {
        cancelDone()
        guard let activity else { return }
        self.activity = nil
        let state = WorkoutActivityAttributes.ContentState(endDate: .now, pausedRemaining: nil, finished: true)
        Task { await activity.end(ActivityContent(state: state, staleDate: nil), dismissalPolicy: .after(.now.addingTimeInterval(120))) }
    }

    /// Workout closed early: removes the timer straight away.
    func cancel() {
        cancelDone()
        guard let activity else { return }
        self.activity = nil
        Task { await activity.end(nil, dismissalPolicy: .immediate) }
    }

    private func update(_ state: WorkoutActivityAttributes.ContentState, stale: Date?) {
        guard let activity else { return }
        Task { await activity.update(ActivityContent(state: state, staleDate: stale)) }
    }

    private func scheduleDone(name: String, at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Done! 🎉"
        content.body = "You finished \(name). Open GetBend to see your progress."
        content.sound = .default
        let seconds = max(1, date.timeIntervalSinceNow)
        let request = UNNotificationRequest(identifier: Self.doneNotificationID, content: content,
                                            trigger: UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false))
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelDone() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.doneNotificationID])
    }
}
