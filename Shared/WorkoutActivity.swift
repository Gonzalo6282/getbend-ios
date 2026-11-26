#if os(iOS)
import ActivityKit
import AppIntents
import Foundation

/// The workout on the Lock Screen and in the Dynamic Island (Live Activity).
/// Shared by the app (starts and updates it) and the widget extension (draws it).
struct WorkoutActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// When the countdown reaches zero (while running).
        var endDate: Date
        /// Seconds left, while paused (nil = running).
        var pausedRemaining: Int?
        var finished = false

        var isPaused: Bool { pausedRemaining != nil }
    }

    var name: String
    /// "workout" or "stretch".
    var kind: String
    /// Length in seconds, for the progress bar.
    var totalSeconds: Int
}

/// What the Lock Screen buttons ask the open workout to do.
enum WorkoutControl {
    static let notification = Notification.Name("GetBendWorkoutControl")
    enum Action: String { case toggle, stop }

    static func send(_ action: Action) {
        NotificationCenter.default.post(name: notification, object: nil, userInfo: ["action": action.rawValue])
    }
}

/// Pause / Resume button. Runs inside the app (LiveActivityIntent).
struct ToggleWorkoutIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Pause or resume the workout"
    static var openAppWhenRun = false

    init() {}

    func perform() async throws -> some IntentResult {
        await MainActor.run { WorkoutControl.send(.toggle) }
        return .result()
    }
}

/// Stop button: ends the workout without finishing it.
struct StopWorkoutIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Stop the workout"
    static var openAppWhenRun = false

    init() {}

    func perform() async throws -> some IntentResult {
        await MainActor.run { WorkoutControl.send(.stop) }
        return .result()
    }
}
#endif
