import UIKit

/// The app's tab bar (Home, Online, Records).
final class MainTabBarController: UITabBarController {
    /// Live classes are kept in the code but switched off for now.
    static let showsLiveClasses = false

    override func viewDidLoad() {
        super.viewDidLoad()
        if !Self.showsLiveClasses, var tabs = viewControllers,
           let online = tabs.firstIndex(where: { Self.contains(OnlineViewController.self, $0) }) {
            tabs.remove(at: online)
            setViewControllers(tabs, animated: false)
        }
    }

    private static func contains<T: UIViewController>(_ type: T.Type, _ controller: UIViewController) -> Bool {
        if controller is T { return true }
        if let nav = controller as? UINavigationController { return nav.viewControllers.contains { $0 is T } }
        return false
    }
}
