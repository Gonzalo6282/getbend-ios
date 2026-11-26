
import UIKit

class LevelViewController: UIViewController {
    
    @IBOutlet weak var beginnerView: UIView!
    @IBOutlet weak var beginnerImageView: UIImageView!
    @IBOutlet weak var beginnerLabel: UILabel!
    @IBOutlet weak var intermediateView: UIView!
    @IBOutlet weak var intermediateImageView: UIImageView!
    @IBOutlet weak var intermediateLabel: UILabel!
    @IBOutlet weak var advancedView: UIView!
    @IBOutlet weak var advancedImageView: UIImageView!
    @IBOutlet weak var advancedLabel: UILabel!
    
    @IBOutlet weak var continueButton: UIButton!
    
    var isBeginnerSelected = false
    var isIntermediateSelected = false
    var isAdvancedSelected = false

    override func viewDidLoad() {
        super.viewDidLoad()

        userInterfaceConfiguration()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        UIView.animate(withDuration: 1.0, delay: 0, options: [.autoreverse, .repeat, .allowUserInteraction], animations: {
            self.continueButton.transform = CGAffineTransform(scaleX: 1.02, y: 1.02) }, completion: nil)
    }
    
    @IBAction func selectBeginner(_ sender: Any) {
        hapticFeedback()
        
        isBeginnerSelected = true
        isIntermediateSelected = false
        isAdvancedSelected = false
        
        beginnerView.clipsToBounds = true
        beginnerView.layer.cornerRadius = 14
        beginnerView.layer.borderWidth = 0
        beginnerView.layer.borderColor = UIColor.white.cgColor
        beginnerView.layer.shadowColor = UIColor.black.cgColor
        beginnerView.layer.shadowOffset = CGSize(width: 0, height: 0)
        beginnerView.layer.shadowRadius = 8
        beginnerView.layer.shadowOpacity = 0.15
        beginnerView.layer.masksToBounds = false
        beginnerImageView.clipsToBounds = true
        beginnerImageView.layer.cornerRadius = 14
        beginnerImageView.isHidden = false
        beginnerLabel.textColor = .white
        
        intermediateView.clipsToBounds = true
        intermediateView.layer.cornerRadius = 14
        intermediateView.layer.borderWidth = 0
        intermediateView.layer.borderColor = UIColor.white.cgColor
        intermediateView.layer.shadowColor = UIColor.black.cgColor
        intermediateView.layer.shadowOffset = CGSize(width: 0, height: 0)
        intermediateView.layer.shadowRadius = 8
        intermediateView.layer.shadowOpacity = 0.15
        intermediateView.layer.masksToBounds = false
        intermediateImageView.clipsToBounds = true
        intermediateImageView.layer.cornerRadius = 14
        intermediateImageView.isHidden = true
        intermediateLabel.textColor = .black
        
        advancedView.clipsToBounds = true
        advancedView.layer.cornerRadius = 14
        advancedView.layer.borderWidth = 0
        advancedView.layer.borderColor = UIColor.white.cgColor
        advancedView.layer.shadowColor = UIColor.black.cgColor
        advancedView.layer.shadowOffset = CGSize(width: 0, height: 0)
        advancedView.layer.shadowRadius = 8
        advancedView.layer.shadowOpacity = 0.15
        advancedView.layer.masksToBounds = false
        advancedImageView.clipsToBounds = true
        advancedImageView.layer.cornerRadius = 14
        advancedImageView.isHidden = true
        advancedLabel.textColor = .black
        
        continueButton.isEnabled = true
        continueButton.alpha = 1
    }
    
    @IBAction func selectIntermediate(_ sender: Any) {
        hapticFeedback()
        
        isBeginnerSelected = false
        isIntermediateSelected = true
        isAdvancedSelected = false
        
        beginnerView.clipsToBounds = true
        beginnerView.layer.cornerRadius = 14
        beginnerView.layer.borderWidth = 0
        beginnerView.layer.borderColor = UIColor.white.cgColor
        beginnerView.layer.shadowColor = UIColor.black.cgColor
        beginnerView.layer.shadowOffset = CGSize(width: 0, height: 0)
        beginnerView.layer.shadowRadius = 8
        beginnerView.layer.shadowOpacity = 0.15
        beginnerView.layer.masksToBounds = false
        beginnerImageView.clipsToBounds = true
        beginnerImageView.layer.cornerRadius = 14
        beginnerImageView.isHidden = true
        beginnerLabel.textColor = .black
        
        intermediateView.clipsToBounds = true
        intermediateView.layer.cornerRadius = 14
        intermediateView.layer.borderWidth = 0
        intermediateView.layer.borderColor = UIColor.white.cgColor
        intermediateView.layer.shadowColor = UIColor.black.cgColor
        intermediateView.layer.shadowOffset = CGSize(width: 0, height: 0)
        intermediateView.layer.shadowRadius = 8
        intermediateView.layer.shadowOpacity = 0.15
        intermediateView.layer.masksToBounds = false
        intermediateImageView.clipsToBounds = true
        intermediateImageView.layer.cornerRadius = 14
        intermediateImageView.isHidden = false
        intermediateLabel.textColor = .white
        
        advancedView.clipsToBounds = true
        advancedView.layer.cornerRadius = 14
        advancedView.layer.borderWidth = 0
        advancedView.layer.borderColor = UIColor.white.cgColor
        advancedView.layer.shadowColor = UIColor.black.cgColor
        advancedView.layer.shadowOffset = CGSize(width: 0, height: 0)
        advancedView.layer.shadowRadius = 8
        advancedView.layer.shadowOpacity = 0.15
        advancedView.layer.masksToBounds = false
        advancedImageView.clipsToBounds = true
        advancedImageView.layer.cornerRadius = 14
        advancedImageView.isHidden = true
        advancedLabel.textColor = .black
        
        continueButton.isEnabled = true
        continueButton.alpha = 1
    }
    
    @IBAction func selectAdvanced(_ sender: Any) {
        hapticFeedback()
        
        isBeginnerSelected = false
        isIntermediateSelected = false
        isAdvancedSelected = true
        
        beginnerView.clipsToBounds = true
        beginnerView.layer.cornerRadius = 14
        beginnerView.layer.borderWidth = 0
        beginnerView.layer.borderColor = UIColor.white.cgColor
        beginnerView.layer.shadowColor = UIColor.black.cgColor
        beginnerView.layer.shadowOffset = CGSize(width: 0, height: 0)
        beginnerView.layer.shadowRadius = 8
        beginnerView.layer.shadowOpacity = 0.15
        beginnerView.layer.masksToBounds = false
        beginnerImageView.clipsToBounds = true
        beginnerImageView.layer.cornerRadius = 14
        beginnerImageView.isHidden = true
        beginnerLabel.textColor = .black
        
        intermediateView.clipsToBounds = true
        intermediateView.layer.cornerRadius = 14
        intermediateView.layer.borderWidth = 0
        intermediateView.layer.borderColor = UIColor.white.cgColor
        intermediateView.layer.shadowColor = UIColor.black.cgColor
        intermediateView.layer.shadowOffset = CGSize(width: 0, height: 0)
        intermediateView.layer.shadowRadius = 8
        intermediateView.layer.shadowOpacity = 0.15
        intermediateView.layer.masksToBounds = false
        intermediateImageView.clipsToBounds = true
        intermediateImageView.layer.cornerRadius = 14
        intermediateImageView.isHidden = true
        intermediateLabel.textColor = .black
        
        advancedView.clipsToBounds = true
        advancedView.layer.cornerRadius = 14
        advancedView.layer.borderWidth = 0
        advancedView.layer.borderColor = UIColor.white.cgColor
        advancedView.layer.shadowColor = UIColor.black.cgColor
        advancedView.layer.shadowOffset = CGSize(width: 0, height: 0)
        advancedView.layer.shadowRadius = 8
        advancedView.layer.shadowOpacity = 0.15
        advancedView.layer.masksToBounds = false
        advancedImageView.clipsToBounds = true
        advancedImageView.layer.cornerRadius = 14
        advancedImageView.isHidden = false
        advancedLabel.textColor = .white
        
        continueButton.isEnabled = true
        continueButton.alpha = 1
    }

    @IBAction func nextStep(_ sender: Any) {
        hapticFeedback()
        
        if isBeginnerSelected == true {
            Constants.workoutLevel = "Beginner"
            Constants.save.set(Constants.workoutLevel, forKey: "level")
            Constants.save.set(true, forKey: "level-saved")
        } else if isIntermediateSelected == true {
            Constants.workoutLevel = "Intermediate"
            Constants.save.set(Constants.workoutLevel, forKey: "level")
            Constants.save.set(true, forKey: "level-saved")
        } else {
            Constants.workoutLevel = "Advanced"
            Constants.save.set(Constants.workoutLevel, forKey: "level")
            Constants.save.set(true, forKey: "level-saved")
        }
        
        performSegue(withIdentifier: "go_to_name", sender: self)
    }
    
    func userInterfaceConfiguration() {
        continueButton.layer.cornerRadius = continueButton.frame.height/2
        continueButton.layer.masksToBounds = true
        
        beginnerView.clipsToBounds = true
        beginnerView.layer.cornerRadius = 14
        beginnerView.layer.borderWidth = 0
        beginnerView.layer.borderColor = UIColor.white.cgColor
        beginnerView.layer.shadowColor = UIColor.black.cgColor
        beginnerView.layer.shadowOffset = CGSize(width: 0, height: 0)
        beginnerView.layer.shadowRadius = 8
        beginnerView.layer.shadowOpacity = 0.15
        beginnerView.layer.masksToBounds = false
        beginnerImageView.clipsToBounds = true
        beginnerImageView.layer.cornerRadius = 14
        beginnerImageView.isHidden = true
        beginnerLabel.textColor = .black
        
        intermediateView.clipsToBounds = true
        intermediateView.layer.cornerRadius = 14
        intermediateView.layer.borderWidth = 0
        intermediateView.layer.borderColor = UIColor.white.cgColor
        intermediateView.layer.shadowColor = UIColor.black.cgColor
        intermediateView.layer.shadowOffset = CGSize(width: 0, height: 0)
        intermediateView.layer.shadowRadius = 8
        intermediateView.layer.shadowOpacity = 0.15
        intermediateView.layer.masksToBounds = false
        intermediateImageView.clipsToBounds = true
        intermediateImageView.layer.cornerRadius = 14
        intermediateImageView.isHidden = true
        intermediateLabel.textColor = .black
        
        advancedView.clipsToBounds = true
        advancedView.layer.cornerRadius = 14
        advancedView.layer.borderWidth = 0
        advancedView.layer.borderColor = UIColor.white.cgColor
        advancedView.layer.shadowColor = UIColor.black.cgColor
        advancedView.layer.shadowOffset = CGSize(width: 0, height: 0)
        advancedView.layer.shadowRadius = 8
        advancedView.layer.shadowOpacity = 0.15
        advancedView.layer.masksToBounds = false
        advancedImageView.clipsToBounds = true
        advancedImageView.layer.cornerRadius = 14
        advancedImageView.isHidden = true
        advancedLabel.textColor = .black

        continueButton.isEnabled = false
        continueButton.alpha = 0.2
    }

}
