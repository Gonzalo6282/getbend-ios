import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

@main
struct GetBendWidgets: WidgetBundle {
    var body: some Widget {
        WorkoutLiveActivity()
    }
}

/// The workout timer on the Lock Screen and in the Dynamic Island.
struct WorkoutLiveActivity: Widget {
    static let blue = Color(red: 0x3E / 255, green: 0x8C / 255, blue: 0xF7 / 255)

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            LockScreenView(context: context)
                .activityBackgroundTint(Color.black.opacity(0.75))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label {
                        Text(context.attributes.name).lineLimit(1)
                    } icon: {
                        Image(systemName: symbol(context.attributes.kind)).foregroundStyle(Self.blue)
                    }
                    .font(.headline)
                    .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    TimerText(state: context.state)
                        .font(.title2.monospacedDigit().weight(.bold))
                        .frame(maxWidth: 90, alignment: .trailing)
                        .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if !context.state.finished { Controls(state: context.state) }
                }
            } compactLeading: {
                Image(systemName: symbol(context.attributes.kind)).foregroundStyle(Self.blue)
            } compactTrailing: {
                TimerText(state: context.state)
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .frame(maxWidth: 48)
            } minimal: {
                Image(systemName: context.state.isPaused ? "pause.fill" : symbol(context.attributes.kind))
                    .foregroundStyle(Self.blue)
            }
            .keylineTint(Self.blue)
        }
    }
}

private func symbol(_ kind: String) -> String {
    kind == "stretch" ? "figure.cooldown" : "figure.flexibility"
}

private struct LockScreenView: View {
    let context: ActivityViewContext<WorkoutActivityAttributes>

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: symbol(context.attributes.kind))
                    .font(.title2)
                    .foregroundStyle(WorkoutLiveActivity.blue)
                    .frame(width: 40, height: 40)
                    .background(.white.opacity(0.12), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(status).font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.7))
                    Text(context.attributes.name).font(.headline).foregroundStyle(.white).lineLimit(1)
                }
                Spacer(minLength: 8)
                TimerText(state: context.state)
                    .font(.system(size: 38, weight: .bold).monospacedDigit())
                    .foregroundStyle(.white)
                    .frame(maxWidth: 120, alignment: .trailing)
            }
            if !context.state.finished {
                ProgressBar(state: context.state, total: context.attributes.totalSeconds)
                Controls(state: context.state)
            }
        }
        .padding(16)
    }

    private var status: String {
        if context.state.finished { return "GetBend · Done 🎉" }
        return context.state.isPaused ? "GetBend · Paused" : "GetBend · Time left"
    }
}

/// Counts down by itself on the Lock Screen (no app updates needed).
private struct TimerText: View {
    let state: WorkoutActivityAttributes.ContentState

    var body: some View {
        if state.finished {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
        } else if let paused = state.pausedRemaining {
            Text(String(format: "%d:%02d", paused / 60, paused % 60))
        } else {
            Text(timerInterval: Date.now...max(state.endDate, Date.now), countsDown: true)
                .multilineTextAlignment(.trailing)
        }
    }
}

private struct ProgressBar: View {
    let state: WorkoutActivityAttributes.ContentState
    let total: Int

    var body: some View {
        let start = state.endDate.addingTimeInterval(-TimeInterval(max(total, 1)))
        Group {
            if let paused = state.pausedRemaining {
                ProgressView(value: Double(max(total - paused, 0)), total: Double(max(total, 1)))
            } else {
                ProgressView(timerInterval: start...max(state.endDate, start), countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
            }
        }
        .tint(WorkoutLiveActivity.blue)
    }
}

private struct Controls: View {
    let state: WorkoutActivityAttributes.ContentState

    var body: some View {
        HStack(spacing: 10) {
            Button(intent: ToggleWorkoutIntent()) {
                Label(state.isPaused ? "Resume" : "Pause", systemImage: state.isPaused ? "play.fill" : "pause.fill")
                    .frame(maxWidth: .infinity)
            }
            .tint(WorkoutLiveActivity.blue)
            Button(intent: StopWorkoutIntent()) {
                Label("Stop", systemImage: "stop.fill").frame(maxWidth: .infinity)
            }
            .tint(.gray)
        }
        .buttonStyle(.borderedProminent)
        .font(.subheadline.weight(.semibold))
    }
}
