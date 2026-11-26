

import UIKit
import Purchases

class SplashViewController: UIViewController {
    
    var timer = 1

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [self] (Timer) in
            if self.timer > 0 {
                print ("\(self.timer) seconds")
                self.timer -= 1
            } else {
                Timer.invalidate()
                if Constants.save.value(forKey: "onboarding_finished") == nil {
                    self.performSegue(withIdentifier: "go_to_onboarding", sender: self)
                } else {
                    if Constants.save.value(forKey: "setup_completed") == nil {
                        print("SETUP IS NOT COMPLETED")
                        self.performSegue(withIdentifier: "go_to_setup", sender: self)
                    } else {
                        print("SETUP IS COMPLETED")
                        self.performSegue(withIdentifier: "go_to_app", sender: self)
                    }
                }
            }
        }
    }
}

