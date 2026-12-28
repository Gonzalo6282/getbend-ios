

import UIKit

class SplashViewController: UIViewController {
    
    var timer = 1

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        // Micah's splash picture, or the original one: see AppImages.swift.
        for case let imageView as UIImageView in view.subviews {
            imageView.image = UIImage(named: AppImages.asset("splash-image"))
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        // 1.0 waited 2 seconds here on every launch; a short pause is enough.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self else { return }
            if Constants.save.value(forKey: "onboarding_finished") == nil {
                self.performSegue(withIdentifier: "go_to_onboarding", sender: self)
            } else if Constants.save.value(forKey: "setup_completed") == nil {
                self.performSegue(withIdentifier: "go_to_setup", sender: self)
            } else {
                self.performSegue(withIdentifier: "go_to_app", sender: self)
            }
        }
    }
}

