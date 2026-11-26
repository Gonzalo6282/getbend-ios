import SwiftUI
import UIKit

/// The second tab: Progress (ProgressScreen). It replaces 1.0's Records list,
/// whose history is copied into the session log at first launch.
class RecordsViewController: UIViewController {

    // 1.0's list, still in the storyboard; hidden.
    @IBOutlet weak var messageView: UIView!
    @IBOutlet weak var tableView: UITableView!

    private let model = ProgressModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        tabBarItem.accessibilityLabel = "Progress"
        messageView?.isHidden = true
        tableView?.isHidden = true

        let host = UIHostingController(rootView: ProgressScreen(model: model, onStart: { [weak self] in
            self?.tabBarController?.selectedIndex = 0
        }))
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        host.didMove(toParent: self)

        // Sessions from the Apple Watch can arrive while this tab is open.
        NotificationCenter.default.addObserver(forName: ProgressStore.didChange, object: nil, queue: .main) { [weak self] _ in
            self?.model.reload()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        model.reload()
    }
}
