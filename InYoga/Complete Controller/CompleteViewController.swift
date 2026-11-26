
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

    /// Minutes for the progress totals (stretches are timed in seconds).
    private var workoutMinutes: Int {
        let value = Int(Constants.exerciseTimePass) ?? 0
        return Constants.isOnline ? value : Int((Double(value) / 60).rounded(.up))
    }

    /// The achievement screen, over the 1.0 layout (kept in the storyboard).
    private func showAchievement() {
        let progress = ProgressStore().recordWorkout(minutes: workoutMinutes)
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
        addRecord()
        performSegue(withIdentifier: "go_to_app", sender: self)
    }
    
    func addRecord() {
        let now = Date()
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "dd MMMM yy"
        let dateString = formatter.string(from: now)
        
        let coreDataItem = DataApp(context: self.managedObjextContext)
        coreDataItem.currentDate = dateString
        coreDataItem.status = emojisArray.randomElement()!
        coreDataItem.exerciseName = Constants.titleCaptionPass
        if Constants.isOnline == true {
            coreDataItem.exerciseDuration = Constants.exerciseTimePass + " min"
        } else {
            coreDataItem.exerciseDuration = Constants.exerciseTimePass + " sec"
        }
        coreDataItem.exerciseLevel = Constants.exerciseLevelPass
        
        do {
            try self.managedObjextContext.save()
        } catch {
            print("Could not save data \(error.localizedDescription)")
        }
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
