

import UIKit

class GenderViewController: UIViewController {

    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var maleImageView: UIImageView!
    @IBOutlet weak var femaleImageView: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        userInterfaceConfiguration()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        UIView.animate(withDuration: 1.0, delay: 0, options: [.autoreverse, .repeat, .allowUserInteraction], animations: {
            self.continueButton.transform = CGAffineTransform(scaleX: 1.02, y: 1.02) }, completion: nil)
    }
    
    @IBAction func maleSelect(_ sender: Any) {
        hapticFeedback()
        continueButton.isEnabled = true
        
        maleImageView.image = UIImage(named: "male-selected-image")
        femaleImageView.image = UIImage(named: "female-unselected-image")
        
        continueButton.alpha = 1
    }
    
    @IBAction func femaleSelect(_ sender: Any) {
        hapticFeedback()
        continueButton.isEnabled = true
        
        maleImageView.image = UIImage(named: "male-unselected-image")
        femaleImageView.image = UIImage(named: "female-selected-image")
        
        continueButton.alpha = 1
    }
    
    @IBAction func nextStep(_ sender: Any) {
        hapticFeedback()
        performSegue(withIdentifier: "go_to_age", sender: self)
    }
    
    func userInterfaceConfiguration() {
        maleImageView.image = UIImage(named: "male-unselected-image")
        femaleImageView.image = UIImage(named: "female-unselected-image")
        
        continueButton.layer.cornerRadius = continueButton.frame.height/2
        continueButton.layer.masksToBounds = true

        continueButton.isEnabled = false
        continueButton.alpha = 0.2
    }

}
