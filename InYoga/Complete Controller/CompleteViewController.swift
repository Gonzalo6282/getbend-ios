
import UIKit
import Lottie
import CoreData
import GoogleMobileAds
import Purchases

class CompleteViewController: UIViewController, GADFullScreenContentDelegate {
    
    @IBOutlet weak var animationView: AnimationView!
    @IBOutlet weak var closeButton: UIButton!
    
    private var interstitial: GADInterstitialAd?
    
    var managedObjextContext: NSManagedObjectContext!
    var emojisArray = ["✊", "👍", "💪", "😎", "🔥", "🏋️", "🏆", "👏", "🌺", "🌸", "🌼", "🏵", "🧘‍♀️", "🧘", "🧘‍♂️", "🎉"]

    override func viewDidLoad() {
        super.viewDidLoad()
        
        managedObjextContext = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

        adMobConfiguration()
        userInterfaceConfiguration()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        Purchases.shared.purchaserInfo { (purchaserInfo, error) in
            if let e = error {
                print(e.localizedDescription)
            }
            
            if purchaserInfo?.entitlements["fullappaccess"]?.isActive == true {
                print("USER IS SUBSCRIBED")
            } else {
                self.loadAds()
            }
        }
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
        
        let loadingAnimation = AnimationView(name: "confetti-two")
        animationView.contentMode = .scaleAspectFit
        self.animationView.addSubview(loadingAnimation)
        loadingAnimation.frame = self.animationView.bounds
        loadingAnimation.animationSpeed = 1.0
        loadingAnimation.loopMode = .loop
        loadingAnimation.play()
    }
    
    //MARK: GOOGLE ADMOB CONFIGURATION
    func adMobConfiguration() {
        let request = GADRequest()
        GADInterstitialAd.load(withAdUnitID: adMobInterstitial,
                               request: request,
                               completionHandler: { [self] ad, error in
            if let error = error {
                print("Failed to load interstitial ad with error: \(error.localizedDescription)")
                return
            }
            interstitial = ad
        }
        )
    }
    
    func loadAds() {
        if interstitial != nil {
            interstitial!.present(fromRootViewController: self)
        } else {
            print("Ad wasn't ready")
        }
    }
    
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Ad did fail to present full screen content.")
    }
    
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad did dismiss full screen content.")
    }

}
