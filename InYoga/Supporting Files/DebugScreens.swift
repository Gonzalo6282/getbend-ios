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

    /// Replaces the window's root with the requested screen. Returns false if none was asked for.
    @discardableResult
    static func open(in window: UIWindow?) -> Bool {
        guard let name = requested, let window else { return false }
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        func make(_ id: String) -> UIViewController { storyboard.instantiateViewController(withIdentifier: id) }

        // Screens that read the chosen exercise: the first stretch (Cat cow).
        if let first = Collection.fetchCollection().first {
            Constants.isOnline = false
            Constants.videoPass = first.videoUrl
            Constants.titleCaptionPass = first.programName
            Constants.subtitleCaptionPass = first.shortDescription
            Constants.descriptionPass = first.description
            Constants.backgroundImagePass = first.descriptionImage
            Constants.exerciseTimePass = "45"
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
