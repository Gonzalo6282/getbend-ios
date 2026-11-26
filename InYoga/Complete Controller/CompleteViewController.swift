
import UIKit
import Lottie
import CoreData

class CompleteViewController: UIViewController {
    
    @IBOutlet weak var animationView: LottieAnimationView!
    @IBOutlet weak var closeButton: UIButton!
    
    var managedObjextContext: NSManagedObjectContext!
    var emojisArray = ["✊", "👍", "💪", "😎", "🔥", "🏋️", "🏆", "👏", "🌺", "🌸", "🌼", "🏵", "🧘‍♀️", "🧘", "🧘‍♂️", "🎉"]

    override func viewDidLoad() {
        super.viewDidLoad()
        
        managedObjextContext = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

        userInterfaceConfiguration()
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
