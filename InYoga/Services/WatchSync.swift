import Foundation
import WatchConnectivity

/// The iPhone side of the Apple Watch app.
///
/// Sends the Watch what it needs to work on its own (Premium, level, the
/// workouts list) and receives sessions finished on the Watch, which go into
/// Progress like any other session.
final class WatchSync: NSObject {
    static let shared = WatchSync()

    private var session: WCSession? { WCSession.isSupported() ? WCSession.default : nil }

    func activate() {
        guard let session else { return }
        session.delegate = self
        session.activate()
    }

    /// Updates the Watch (latest wins; delivered when it next wakes).
    func sendProgress() {
        guard let session, session.activationState == .activated, session.isPaired else { return }
        makeContext { context in try? session.updateApplicationContext(context) }
    }

    /// Premium, level and the workouts list, as the Watch needs them.
    private func makeContext(_ completion: @escaping ([String: Any]) -> Void) {
        Premium.check { isPremium in
            let level = UserDefaults.standard.string(forKey: "level")
            let workouts: [[String: Any]] = ViewModel.savedModels().compactMap { model in
                guard let title = model.title else { return nil }
                return ["title": title,
                        "minutes": Int(model.duration ?? "") ?? 10,
                        "image": model.image ?? ""]
            }
            completion([
                "premium": isPremium,
                "stretchSeconds": Self.stretchSeconds(level: level),
                "level": level ?? "",
                "workouts": workouts,
                "updated": Date().timeIntervalSince1970,
            ])
        }
    }

    /// The phone picks a random length in the level's range; the Watch uses the middle.
    static func stretchSeconds(level: String?) -> Int {
        switch level {
        case "Beginner": return 35
        case "Intermediate": return 55
        case "Advanced": return 75
        default: return 45
        }
    }
}

extension WatchSync: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        if state == .activated { sendProgress() }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {}

    func sessionDidDeactivate(_ session: WCSession) {
        // Switched to another Watch: reconnect.
        session.activate()
    }

    func sessionWatchStateDidChange(_ session: WCSession) { sendProgress() }

    /// The Watch asks for the latest (when it opens, or "Check again").
    func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        guard message["request"] as? String == "context" else { return replyHandler([:]) }
        DispatchQueue.main.async { self.makeContext(replyHandler) }
    }

    /// A session finished on the Watch (queued until the phone was reachable).
    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let finished = Session(dictionary: userInfo) else { return }
        DispatchQueue.main.async {
            if ProgressStore().add([finished]) > 0 {
                NotificationCenter.default.post(name: ProgressStore.didChange, object: nil)
            }
        }
    }
}
