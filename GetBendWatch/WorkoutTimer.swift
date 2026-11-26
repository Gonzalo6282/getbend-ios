import Foundation
import WatchKit

/// The countdown on the Watch. Keeps running with the wrist down (an
/// extended runtime session for physical therapy) and taps the wrist when done.
final class WorkoutTimer: NSObject, ObservableObject {
    enum State: Equatable { case ready, running(end: Date), paused(remaining: TimeInterval), done }

    @Published private(set) var state: State = .ready
    private(set) var total: TimeInterval = 45
    private var tick: Timer?
    private var runtime: WKExtendedRuntimeSession?
    var onFinish: (() -> Void)?

    func load(seconds: Int) {
        stopEverything()
        total = TimeInterval(seconds)
        state = .ready
    }

    var remaining: TimeInterval {
        switch state {
        case .ready: return total
        case .running(let end): return max(0, end.timeIntervalSinceNow)
        case .paused(let remaining): return remaining
        case .done: return 0
        }
    }

    var progress: Double { total > 0 ? 1 - remaining / total : 0 }

    func startOrPause() {
        switch state {
        case .ready, .done:
            run(for: total)
            WKInterfaceDevice.current().play(.start)
        case .paused(let remaining):
            run(for: remaining)
            WKInterfaceDevice.current().play(.start)
        case .running:
            state = .paused(remaining: remaining)
            tick?.invalidate()
            endRuntime()
            WKInterfaceDevice.current().play(.stop)
        }
    }

    #if DEBUG
    /// Screenshots: the "Done" state without recording a session.
    func showDoneForDemo() {
        stopEverything()
        state = .done
    }
    #endif

    func reset() {
        stopEverything()
        state = .ready
    }

    private func run(for seconds: TimeInterval) {
        state = .running(end: Date().addingTimeInterval(seconds))
        startRuntime()
        tick?.invalidate()
        tick = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            guard let self else { return }
            if self.remaining <= 0 { self.finish() } else { self.objectWillChange.send() }
        }
    }

    private func finish() {
        tick?.invalidate()
        state = .done
        endRuntime()
        WKInterfaceDevice.current().play(.success)
        onFinish?()
    }

    private func stopEverything() {
        tick?.invalidate()
        endRuntime()
    }

    private func startRuntime() {
        guard runtime == nil || runtime?.state == .invalid else { return }
        let session = WKExtendedRuntimeSession()
        session.delegate = self
        session.start()
        runtime = session
    }

    private func endRuntime() {
        if let runtime, runtime.state == .running { runtime.invalidate() }
        runtime = nil
    }
}

extension WorkoutTimer: WKExtendedRuntimeSessionDelegate {
    func extendedRuntimeSessionDidStart(_ session: WKExtendedRuntimeSession) {}
    func extendedRuntimeSessionWillExpire(_ session: WKExtendedRuntimeSession) {}
    func extendedRuntimeSession(_ session: WKExtendedRuntimeSession, didInvalidateWith reason: WKExtendedRuntimeSessionInvalidationReason, error: Error?) {
        DispatchQueue.main.async { if self.runtime === session { self.runtime = nil } }
    }
}
