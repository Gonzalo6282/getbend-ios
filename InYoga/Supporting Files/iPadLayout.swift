import UIKit

extension UIDevice {
    static var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }
}

extension UIView {
    /// iPad: keeps this view in a centered column instead of stretching it
    /// across the screen. Replaces its left/right constraints in the superview.
    func centerInColumn(maxWidth: CGFloat = 720) {
        guard UIDevice.isPad, let container = superview else { return }
        let sides: Set<NSLayoutConstraint.Attribute> = [.leading, .trailing, .left, .right, .leadingMargin, .trailingMargin, .centerX, .width]
        let horizontal = container.constraints.filter { c in
            (c.firstItem === self && sides.contains(c.firstAttribute)) || (c.secondItem === self && sides.contains(c.secondAttribute))
        }
        NSLayoutConstraint.deactivate(horizontal)
        translatesAutoresizingMaskIntoConstraints = false
        let fill = widthAnchor.constraint(equalTo: container.widthAnchor)
        fill.priority = .defaultHigh
        NSLayoutConstraint.activate([
            centerXAnchor.constraint(equalTo: container.centerXAnchor),
            widthAnchor.constraint(lessThanOrEqualToConstant: maxWidth),
            leadingAnchor.constraint(greaterThanOrEqualTo: container.safeAreaLayoutGuide.leadingAnchor),
            fill,
        ])
    }
}

/// Every storyboard screen opened with a presentation segue (except Home).
/// iPhone: full screen, as in 1.0. iPad: a phone-sized card in the middle of
/// the screen, so layouts made for the iPhone are never stretched or cropped.
/// The workout video stays full screen on iPad too.
final class AdaptivePresentSegue: UIStoryboardSegue {
    static let cardSize = CGSize(width: 430, height: 900)

    override func perform() {
        let destination = self.destination
        if UIDevice.isPad, !(destination is ExerciseViewController) {
            if source.modalPresentationStyle == .formSheet || source.modalPresentationStyle == .currentContext {
                // Next step of a flow already in a card (onboarding): stays in the same card.
                source.definesPresentationContext = true
                destination.modalPresentationStyle = .currentContext
            } else {
                destination.modalPresentationStyle = .formSheet
                destination.preferredContentSize = Self.fittedCardSize(in: source.view.window?.bounds.size ?? source.view.bounds.size)
                destination.isModalInPresentation = true // closed with its own buttons, as on iPhone
            }
        } else {
            destination.modalPresentationStyle = .fullScreen
        }
        destination.modalTransitionStyle = slidesUp ? .coverVertical : .crossDissolve
        source.present(destination, animated: true)
    }

    /// 1.0's animations: these slid up, the rest faded.
    private var slidesUp: Bool {
        ["go_to_description", "go_to_settings", "go_to_complete"].contains(identifier ?? "")
            || (identifier == "user_not_subscribed" && source is MenuViewController)
    }

    /// The card, shortened to fit landscape iPads (never below an iPhone SE's height).
    static func fittedCardSize(in screen: CGSize) -> CGSize {
        CGSize(width: cardSize.width, height: max(667, min(cardSize.height, screen.height - 60)))
    }
}
