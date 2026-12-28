

import UIKit

class OnboardingViewController: UIViewController, UIGestureRecognizerDelegate {
    
    @IBOutlet weak var onboardingImageView: UIImageView!
    @IBOutlet weak var onboardingTitle: UILabel!
    @IBOutlet weak var nextButtonOutlet: UIButton!

    let save = UserDefaults.standard
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        overrideUserInterfaceStyle = .light
        
        onboardingImageView.image = UIImage(named: AppImages.asset("onboarding-one-image"))
        onboardingTitle.text = "Find the right workout for what you need"
        
        userInterfaceConfiguration()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        UIView.animate(withDuration: 1.0, delay: 0, options: [.autoreverse, .repeat, .allowUserInteraction], animations: {
            self.nextButtonOutlet.transform = CGAffineTransform(scaleX: 1.02, y: 1.02) }, completion: nil)
    }
    
    @IBAction func nextOnboarding(_ sender: UIButton) {
        hapticFeedback()
        sender.tag += 1
        if sender.tag > 3 { sender.tag = 0 }
        switch sender.tag {
        case 1:
            onboardingImageView.image = UIImage(named: AppImages.asset("onboarding-two-image"))
            onboardingTitle.text = "Make suitable workouts and great results"
        case 2:
            onboardingImageView.image = UIImage(named: AppImages.asset("onboarding-three-image"))
            onboardingTitle.text = "Let's do a workout and live healthy with us"
        case 3:
            performSegue(withIdentifier: "go_to_setup", sender: self)
            save.set(true, forKey: "onboarding_finished")
            save.synchronize()
        default:
            onboardingImageView.image = UIImage(named: AppImages.asset("onboarding-one-image"))
            onboardingTitle.text = "Find the right workout for what you need"
        }
    }
    
    func userInterfaceConfiguration() {
        nextButtonOutlet.layer.cornerRadius = nextButtonOutlet.frame.height/2
        nextButtonOutlet.layer.masksToBounds = true
    }

}
