
import UIKit
import Lottie
import CoreData
import SliceRating
import SliceUI
import SwiftUI

class CompleteViewController: UIViewController {
    
    @IBOutlet weak var animationView: LottieAnimationView!
    @IBOutlet weak var closeButton: UIButton!
    
    var managedObjextContext: NSManagedObjectContext!
    var emojisArray = ["✊", "👍", "💪", "😎", "🔥", "🏋️", "🏆", "👏", "🌺", "🌸", "🌼", "🏵", "🧘‍♀️", "🧘", "🧘‍♂️", "🎉"]

    override func viewDidLoad() {
        super.viewDidLoad()
        
        managedObjextContext = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

        userInterfaceConfiguration()
        showAchievement()
    }

    private var askedForRating = false

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Apple's rating pop-up at the happy moment (see Rating); once per screen.
        guard !askedForRating else { return }
        askedForRating = true
        Rating.prompt.ask(after: .workoutDone, delay: .seconds(1.5))
    }

    /// This session (workouts are timed in minutes, stretches in seconds).
    private var session: Session {
        let value = Int(Constants.exerciseTimePass) ?? 0
        return Session(date: .now, name: Constants.titleCaptionPass,
                       seconds: Constants.isOnline ? value * 60 : value,
                       kind: Constants.isOnline ? .workout : .stretch,
                       level: Constants.exerciseLevelPass.isEmpty ? nil : Constants.exerciseLevelPass)
    }

    /// The achievement screen, over the 1.0 layout (kept in the storyboard).
    private func showAchievement() {
        let progress = ProgressStore().record(session)
        WatchSync.shared.sendProgress()
        let view = AchievementView(
            workoutName: Constants.titleCaptionPass,
            progress: progress,
            onShare: { [weak self] image, message in self?.share(image: image, message: message) },
            onRate: { UIApplication.shared.open(AppIdentity.getBend.writeReviewURL) },
            onDone: { [weak self] in self?.backToMenu(self as Any) }
        )
        let host = UIHostingController(rootView: view)
        addChild(host)
        host.view.frame = self.view.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.view.addSubview(host.view)
        host.didMove(toParent: self)
    }

    private func share(image: UIImage, message: String) {
        hapticFeedback()
        let sheet = UIActivityViewController(activityItems: [image, message], applicationActivities: nil)
        sheet.popoverPresentationController?.sourceView = view
        sheet.popoverPresentationController?.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.maxY - 120, width: 1, height: 1)
        present(sheet, animated: true)
    }
    
    @IBAction func backToMenu(_ sender: Any) {
        hapticFeedback()
        performSegue(withIdentifier: "go_to_app", sender: self)
    }
    
    func userInterfaceConfiguration() {
        closeButton.layer.cornerRadius = closeButton.frame.height/2
        closeButton.layer.masksToBounds = true
        
        let loadingAnimation = LottieAnimationView(name: "confetti-two")
        animationView.contentMode = .scaleAspectFit
        self.animationView.addSubview(loadingAnimation)
        loadingAnimation.frame = self.animationView.bounds
        loadingAnimation.animationSpeed = 1.0
        loadingAnimation.loopMode = .loop
        loadingAnimation.play()
    }
}
