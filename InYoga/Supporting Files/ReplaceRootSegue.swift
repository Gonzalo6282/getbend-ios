import UIKit

/// "go_to_app": shows Home by replacing the window's root instead of
/// presenting a new Home on top of every earlier screen.
///
/// GetBend 1.0 presented a new tab bar each time, so every workout, paywall and
/// onboarding screen stayed in memory underneath (videos, animations, timers),
/// and the app got slower the more it was used.
final class ReplaceRootSegue: UIStoryboardSegue {
    override func perform() {
        guard let window = source.view.window else {
            destination.modalPresentationStyle = .fullScreen
            source.present(destination, animated: true)
            return
        }
        let old = window.rootViewController
        // Cover the switch with a snapshot so it cross-fades like before.
        let snapshot = window.snapshotView(afterScreenUpdates: false)
        window.rootViewController = destination
        // Closes everything the old root had presented, so it's all freed.
        old?.dismiss(animated: false)
        if let snapshot {
            window.addSubview(snapshot)
            UIView.animate(withDuration: 0.3, animations: { snapshot.alpha = 0 }) { _ in snapshot.removeFromSuperview() }
        }
    }
}
