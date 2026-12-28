#if DEBUG
import UIKit

/// Debug only: open one screen straight away, to check layouts on every
/// device size (CI takes iPhone and iPad screenshots with it).
///
///   -screen Paywall | Menu | Records | Description | Exercise | Complete |
///           Settings | Onboarding | Gender | Age | Weight | Height | Goals |
///           Level | Name | Finish | Splash
enum DebugScreens {
    static var requested: String? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-screen"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }

    static func value(after flag: String) -> String? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: flag), i + 1 < args.count else { return nil }
        return args[i + 1]
    }

    static var isScreenshotMode: Bool { ProcessInfo.processInfo.arguments.contains("-demoProgress") }

    /// -demoProgress: a believable history for App Store screenshots
    /// (12-day streak, a month of sessions). Replaces this device's sessions.
    static func seedDemoProgress() {
        guard isScreenshotMode else { return }
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "sessionLog")
        defaults.set(true, forKey: "sessionLogImportedLegacy")
        defaults.set(true, forKey: "onboarding_finished")
        defaults.set(true, forKey: "setup_completed")
        defaults.set("Intermediate", forKey: "level")
        defaults.set("Emma", forKey: "name")
        defaults.set(true, forKey: "name-saved")
        let stretches = Collection.fetchCollection().map(\.programName)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        var sessions: [Session] = []
        // Days stretched: the last 12 in a row, and some before (most recent first).
        let days = Array(0..<12) + [14, 15, 16, 17, 19, 22, 23, 24, 26, 29, 30, 31, 33, 36, 37, 40]
        for (n, back) in days.enumerated() {
            guard let day = calendar.date(byAdding: .day, value: -back, to: today) else { continue }
            let count = back == 0 ? 1 : (n % 3 == 0 ? 2 : 1)
            for k in 0..<count {
                let hour = k == 0 ? 8 : 19
                let date = day.addingTimeInterval(TimeInterval(hour * 3600 + (n * 7 % 50) * 60))
                let name = stretches[(n * 3 + k * 5) % stretches.count]
                sessions.append(Session(date: date, name: name, seconds: [45, 55, 65, 75][(n + k) % 4], kind: .stretch,
                                        source: n % 5 == 1 ? .watch : .phone, level: "Intermediate"))
            }
        }
        ProgressStore().add(sessions)
    }

    /// Replaces the window's root with the requested screen. Returns false if none was asked for.
    @discardableResult
    static func open(in window: UIWindow?) -> Bool {
        guard let name = requested, let window else { return false }
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        func make(_ id: String) -> UIViewController { storyboard.instantiateViewController(withIdentifier: id) }

        // Screens that read the chosen exercise: a stretch (-exercise N, first by default).
        let all = Collection.fetchCollection()
        let pick = Int(value(after: "-exercise") ?? "") ?? 0
        if let first = all.indices.contains(pick) ? all[pick] : all.first {
            Constants.isOnline = false
            Constants.videoPass = first.videoUrl
            Constants.titleCaptionPass = first.programName
            Constants.subtitleCaptionPass = first.shortDescription
            Constants.descriptionPass = first.description
            Constants.backgroundImagePass = AppImages.asset(first.descriptionImage)
            Constants.exerciseTimePass = "45"
        }

        // iPad: these open as cards over Home, as they do in the app.
        let cards = ["Paywall": "DraftSubscriptionViewController", "Description": "DescriptionViewController",
                     "Complete": "CompleteViewController"]
        if UIDevice.isPad, let id = cards[name] {
            let tabs = make("MainTabBarController")
            window.rootViewController = tabs
            window.makeKeyAndVisible()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                let card = make(id)
                card.modalPresentationStyle = .formSheet
                card.preferredContentSize = AdaptivePresentSegue.fittedCardSize(in: window.bounds.size)
                tabs.present(card, animated: false)
            }
            return true
        }

        let root: UIViewController
        switch name {
        case "Paywall": root = make("DraftSubscriptionViewController")
        case "Menu", "Records":
            let tabs = make("MainTabBarController")
            root = tabs
            if name == "Records", let tabs = tabs as? UITabBarController {
                tabs.loadViewIfNeeded()
                tabs.selectedIndex = (tabs.viewControllers?.count ?? 1) - 1
            }
        case "Settings":
            root = UIViewController()
            root.view.backgroundColor = .white
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                root.presentGetBendSettings(onUpgrade: {}, onEditProfile: {})
            }
        default: root = make(name.hasSuffix("Controller") ? name : name + "ViewController")
        }
        root.modalPresentationStyle = .fullScreen
        window.rootViewController = root
        window.makeKeyAndVisible()
        return true
    }
}
#endif
