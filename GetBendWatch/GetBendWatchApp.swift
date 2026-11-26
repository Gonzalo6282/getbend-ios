import SwiftUI

@main
struct GetBendWatchApp: App {
    init() { WatchStore.shared.activate() }

    var body: some Scene {
        WindowGroup {
            HomeView().environmentObject(WatchStore.shared)
        }
    }
}

/// Two lists: Stretches and Workouts. Tap one to open it; swipe left and right
/// there to change exercise.
#if DEBUG
/// App Store screenshots: -watchDemo home | timer | done (with -watchExercise N).
enum WatchDemo: String {
    case home, timer, done
    static var current: WatchDemo? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-watchDemo"), i + 1 < args.count else { return nil }
        return WatchDemo(rawValue: args[i + 1])
    }
    static var exercise: Int {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-watchExercise"), i + 1 < args.count else { return 0 }
        return Int(args[i + 1]) ?? 0
    }
}
#endif

struct HomeView: View {
    @EnvironmentObject var store: WatchStore
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            List {
                if store.sessionsToday > 0 {
                    Label(store.sessionsToday == 1 ? "1 session today" : "\(store.sessionsToday) sessions today",
                          systemImage: "flame.fill")
                        .foregroundStyle(.orange)
                        .listRowBackground(Color.clear)
                }
                Section("Stretches") {
                    ForEach(Array(store.stretches.enumerated()), id: \.element.id) { index, exercise in
                        NavigationLink(value: Route(list: .stretches, index: index)) { ExerciseRow(exercise: exercise) }
                    }
                }
                if !(store.workouts.isEmpty && isDemo) {
                    Section("Workouts") {
                        if store.workouts.isEmpty && !isDemo {
                            Text("Open GetBend on your iPhone once to add the workouts here.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        ForEach(Array(store.workouts.enumerated()), id: \.element.id) { index, exercise in
                            NavigationLink(value: Route(list: .workouts, index: index)) { ExerciseRow(exercise: exercise) }
                        }
                    }
                }
            }
            .navigationTitle("GetBend")
            .navigationDestination(for: Route.self) { route in
                ExercisePager(exercises: route.list == .stretches ? store.stretches : store.workouts, start: route.index)
            }
        }
        #if DEBUG
        .onAppear {
            if let demo = WatchDemo.current, demo != .home { path = [Route(list: .stretches, index: WatchDemo.exercise)] }
        }
        #endif
    }

    private var isDemo: Bool {
        #if DEBUG
        return WatchDemo.current != nil
        #else
        return false
        #endif
    }

    struct Route: Hashable {
        enum List: Hashable { case stretches, workouts }
        let list: List
        let index: Int
    }
}

struct ExerciseRow: View {
    @EnvironmentObject var store: WatchStore
    let exercise: WatchExercise

    var body: some View {
        HStack(spacing: 8) {
            ExerciseIcon(exercise: exercise, size: 34)
            VStack(alignment: .leading, spacing: 1) {
                Text(exercise.name).font(.headline).lineLimit(2)
                Text(duration(exercise.seconds)).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            if !exercise.isFree && !store.isPremium {
                Image(systemName: "lock.fill").font(.caption).foregroundStyle(.secondary)
                    .accessibilityLabel("Premium")
            }
        }
    }
}

struct ExerciseIcon: View {
    let exercise: WatchExercise
    let size: CGFloat

    var body: some View {
        Group {
            if let icon = exercise.icon {
                Image(icon).resizable().scaledToFill()
            } else if let url = exercise.imageURL {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Image(systemName: "figure.flexibility").foregroundStyle(.tint)
                }
            } else {
                Image(systemName: "figure.flexibility").foregroundStyle(.tint)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}

/// Swipe left / right between exercises; each page has the icon, name and timer.
struct ExercisePager: View {
    let exercises: [WatchExercise]
    @State private var selection: Int
    @StateObject private var timer = WorkoutTimer()
    @EnvironmentObject var store: WatchStore

    init(exercises: [WatchExercise], start: Int) {
        self.exercises = exercises
        _selection = State(initialValue: start)
    }

    var body: some View {
        TabView(selection: $selection) {
            ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                ExercisePage(exercise: exercise, timer: timer, isCurrent: index == selection,
                             locked: !exercise.isFree && !store.isPremium)
                    .tag(index)
            }
        }
        .tabViewStyle(.page)
        .onAppear {
            loadCurrent()
            #if DEBUG
            switch WatchDemo.current {
            case .timer: timer.startOrPause()
            case .done: timer.showDoneForDemo()
            default: break
            }
            #endif
        }
        .onChange(of: selection) { _, _ in loadCurrent() }
        .onDisappear { timer.reset() }
    }

    private func loadCurrent() {
        guard exercises.indices.contains(selection) else { return }
        let exercise = exercises[selection]
        timer.load(seconds: exercise.seconds)
        timer.onFinish = { store.record(exercise, seconds: exercise.seconds) }
    }
}

struct ExercisePage: View {
    let exercise: WatchExercise
    @ObservedObject var timer: WorkoutTimer
    let isCurrent: Bool
    let locked: Bool

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle().stroke(.tint.opacity(0.25), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: isCurrent ? timer.progress : 0)
                    .stroke(.tint, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.5), value: timer.progress)
                ExerciseIcon(exercise: exercise, size: 64)
                    .opacity(locked ? 0.4 : 1)
            }
            .frame(width: 84, height: 84)

            Text(exercise.name).font(.headline).lineLimit(1).minimumScaleFactor(0.7)

            if locked {
                Label("Unlock on iPhone", systemImage: "lock.fill")
                    .font(.footnote).foregroundStyle(.secondary)
            } else if isCurrent, timer.state == .done {
                Label("Done! +1 session", systemImage: "checkmark.circle.fill")
                    .font(.footnote.weight(.semibold)).foregroundStyle(.green)
            } else {
                Text(clock(isCurrent ? timer.remaining : TimeInterval(exercise.seconds)))
                    .font(.system(.title2, design: .rounded).monospacedDigit().weight(.bold))
            }

            if !locked {
                HStack {
                    Button(action: timer.startOrPause) {
                        Image(systemName: isRunning ? "pause.fill" : "play.fill")
                    }
                    .tint(.accentColor)
                    .accessibilityLabel(isRunning ? "Pause" : "Start")
                    Button(action: timer.reset) { Image(systemName: "arrow.counterclockwise") }
                        .accessibilityLabel("Restart")
                }
                .disabled(!isCurrent)
            }
        }
        .padding(.horizontal, 4)
    }

    private var isRunning: Bool {
        if isCurrent, case .running = timer.state { return true }
        return false
    }
}

func clock(_ seconds: TimeInterval) -> String {
    let s = Int(seconds.rounded(.up))
    return String(format: "%d:%02d", s / 60, s % 60)
}

func duration(_ seconds: Int) -> String {
    seconds >= 60 ? "\(seconds / 60) min" : "\(seconds) sec"
}
