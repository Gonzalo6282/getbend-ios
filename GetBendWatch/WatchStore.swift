import Foundation
import WatchConnectivity

/// One exercise on the Watch.
struct WatchExercise: Identifiable, Hashable {
    let id: String
    let name: String
    let kind: Session.Kind
    let seconds: Int
    /// Bundled icon (stretches) or image address (workouts).
    let icon: String?
    let imageURL: URL?
    /// Free without Premium (the first of each list, as on the iPhone).
    let isFree: Bool
}

/// What the Watch knows: Premium, the exercises, and finished sessions.
/// Kept on the Watch, so it works without the iPhone nearby; the iPhone
/// updates it whenever they connect.
final class WatchStore: NSObject, ObservableObject {
    static let shared = WatchStore()

    @Published private(set) var isPremium: Bool
    @Published private(set) var stretches: [WatchExercise] = []
    @Published private(set) var workouts: [WatchExercise] = []
    @Published private(set) var sessionsToday: Int = 0

    private let defaults = UserDefaults.standard
    private enum Key {
        static let context = "phoneContext"
        static let todayCount = "sessionsTodayCount"
        static let todayDate = "sessionsTodayDate"
    }

    override init() {
        isPremium = false
        super.init()
        apply(defaults.dictionary(forKey: Key.context) ?? [:])
        refreshToday()
    }

    func activate() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// Saves a finished session and sends it to the iPhone (queued if it's not near).
    func record(_ exercise: WatchExercise, seconds: Int) {
        let session = Session(date: .now, name: exercise.name, seconds: seconds, kind: exercise.kind, source: .watch,
                              level: (defaults.dictionary(forKey: Key.context)?["level"] as? String).flatMap { $0.isEmpty ? nil : $0 })
        if WCSession.isSupported() { WCSession.default.transferUserInfo(session.dictionary) }
        refreshToday()
        defaults.set(sessionsToday + 1, forKey: Key.todayCount)
        defaults.set(Date(), forKey: Key.todayDate)
        sessionsToday += 1
    }

    private func refreshToday() {
        if let date = defaults.object(forKey: Key.todayDate) as? Date, Calendar.current.isDateInToday(date) {
            sessionsToday = defaults.integer(forKey: Key.todayCount)
        } else {
            sessionsToday = 0
        }
    }

    private func apply(_ context: [String: Any]) {
        isPremium = context["premium"] as? Bool ?? false
        let stretchSeconds = context["stretchSeconds"] as? Int ?? 45
        stretches = StretchCatalog.items.enumerated().map { index, item in
            WatchExercise(id: "stretch-\(item.icon)", name: item.name, kind: .stretch, seconds: stretchSeconds,
                          icon: item.icon, imageURL: nil, isFree: index == 0)
        }
        let list = context["workouts"] as? [[String: Any]] ?? []
        workouts = list.enumerated().compactMap { index, item in
            guard let title = item["title"] as? String else { return nil }
            let minutes = item["minutes"] as? Int ?? 10
            return WatchExercise(id: "workout-\(index)-\(title)", name: title, kind: .workout, seconds: minutes * 60,
                                 icon: nil, imageURL: (item["image"] as? String).flatMap(URL.init(string:)), isFree: index == 0)
        }
    }

    /// Asks the iPhone for the latest Premium status and workouts (if it's nearby).
    func refresh() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated, session.isReachable else { return }
        session.sendMessage(["request": "context"], replyHandler: { [weak self] reply in
            if !reply.isEmpty { self?.received(reply) }
        }, errorHandler: nil)
    }

    fileprivate func received(_ context: [String: Any]) {
        defaults.set(context, forKey: Key.context)
        DispatchQueue.main.async { self.apply(context) }
    }
}

extension WatchStore: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        let context = session.receivedApplicationContext
        if !context.isEmpty { received(context) }
        refresh()
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        if session.isReachable { refresh() }
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        received(applicationContext)
    }
}
