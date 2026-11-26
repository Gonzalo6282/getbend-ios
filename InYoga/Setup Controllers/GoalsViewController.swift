

import UIKit

class GoalsViewController: UIViewController {

    @IBOutlet weak var fitterView: UIView!
    @IBOutlet weak var fitterImageView: UIImageView!
    @IBOutlet weak var weightView: UIView!
    @IBOutlet weak var weightImageView: UIImageView!
    @IBOutlet weak var loseWeightView: UIView!
    @IBOutlet weak var loseWeightImageView: UIImageView!
    @IBOutlet weak var musclesView: UIView!
    @IBOutlet weak var musclesImageView: UIImageView!
    @IBOutlet weak var enduranceView: UIView!
    @IBOutlet weak var enduranceImageView: UIImageView!
    
    @IBOutlet weak var continueButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        userInterfaceConfiguration()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        UIView.animate(withDuration: 1.0, delay: 0, options: [.autoreverse, .repeat, .allowUserInteraction], animations: {
            self.continueButton.transform = CGAffineTransform(scaleX: 1.02, y: 1.02) }, completion: nil)
    }
    
    @IBAction func selectFitter(_ sender: UIButton) {
        hapticFeedback()
        
        sender.tag += 1
        if sender.tag > 1 { sender.tag = 0 }
        switch sender.tag {
        case 1:
            fitterView.clipsToBounds = true
            fitterView.layer.borderWidth = 2
            fitterView.layer.borderColor = UIColor(hex: "3E8CF7").cgColor
            
            fitterImageView.image = UIImage(named: "selected-image")
        default:
            fitterView.clipsToBounds = true
            fitterView.layer.cornerRadius = 14
            fitterView.layer.borderWidth = 0
            fitterView.layer.borderColor = UIColor.white.cgColor
            fitterView.layer.shadowColor = UIColor.black.cgColor
            fitterView.layer.shadowOffset = CGSize(width: 0, height: 0)
            fitterView.layer.shadowRadius = 8
            fitterView.layer.shadowOpacity = 0.15
            fitterView.layer.masksToBounds = false
            
            fitterImageView.image = UIImage(named: "unselected-image")
        }
        
        continueButton.isEnabled = true
        continueButton.alpha = 1
    }
    
    @IBAction func selectWeight(_ sender: UIButton) {
        hapticFeedback()
        
        sender.tag += 1
        if sender.tag > 1 { sender.tag = 0 }
        switch sender.tag {
        case 1:
            weightView.clipsToBounds = true
            weightView.layer.borderWidth = 2
            weightView.layer.borderColor = UIColor(hex: "3E8CF7").cgColor
            
            weightImageView.image = UIImage(named: "selected-image")
        default:
            weightView.clipsToBounds = true
            weightView.layer.cornerRadius = 14
            weightView.layer.borderWidth = 0
            weightView.layer.borderColor = UIColor.white.cgColor
            weightView.layer.shadowColor = UIColor.black.cgColor
            weightView.layer.shadowOffset = CGSize(width: 0, height: 0)
            weightView.layer.shadowRadius = 8
            weightView.layer.shadowOpacity = 0.15
            weightView.layer.masksToBounds = false
            
            weightImageView.image = UIImage(named: "unselected-image")
        }
        
        continueButton.isEnabled = true
        continueButton.alpha = 1
    }
    
    @IBAction func selectLoseWeight(_ sender: UIButton) {
        hapticFeedback()
        
        sender.tag += 1
        if sender.tag > 1 { sender.tag = 0 }
        switch sender.tag {
        case 1:
            loseWeightView.clipsToBounds = true
            loseWeightView.layer.borderWidth = 2
            loseWeightView.layer.borderColor = UIColor(hex: "3E8CF7").cgColor
            
            loseWeightImageView.image = UIImage(named: "selected-image")
        default:
            loseWeightView.clipsToBounds = true
            loseWeightView.layer.cornerRadius = 14
            loseWeightView.layer.borderWidth = 0
            loseWeightView.layer.borderColor = UIColor.white.cgColor
            loseWeightView.layer.shadowColor = UIColor.black.cgColor
            loseWeightView.layer.shadowOffset = CGSize(width: 0, height: 0)
            loseWeightView.layer.shadowRadius = 8
            loseWeightView.layer.shadowOpacity = 0.15
            loseWeightView.layer.masksToBounds = false
            
            loseWeightImageView.image = UIImage(named: "unselected-image")
        }
        
        continueButton.isEnabled = true
        continueButton.alpha = 1
    }
    
    @IBAction func selectMuscles(_ sender: UIButton) {
        hapticFeedback()
        
        sender.tag += 1
        if sender.tag > 1 { sender.tag = 0 }
        switch sender.tag {
        case 1:
            musclesView.clipsToBounds = true
            musclesView.layer.borderWidth = 2
            musclesView.layer.borderColor = UIColor(hex: "3E8CF7").cgColor
            
            musclesImageView.image = UIImage(named: "selected-image")
        default:
            musclesView.clipsToBounds = true
            musclesView.layer.cornerRadius = 14
            musclesView.layer.borderWidth = 0
            musclesView.layer.borderColor = UIColor.white.cgColor
            musclesView.layer.shadowColor = UIColor.black.cgColor
            musclesView.layer.shadowOffset = CGSize(width: 0, height: 0)
            musclesView.layer.shadowRadius = 8
            musclesView.layer.shadowOpacity = 0.15
            musclesView.layer.masksToBounds = false
            
            musclesImageView.image = UIImage(named: "unselected-image")
        }
        
        continueButton.isEnabled = true
        continueButton.alpha = 1
    }
    
    @IBAction func selectEndurance(_ sender: UIButton) {
        hapticFeedback()
        
        sender.tag += 1
        if sender.tag > 1 { sender.tag = 0 }
        switch sender.tag {
        case 1:
            enduranceView.clipsToBounds = true
            enduranceView.layer.borderWidth = 2
            enduranceView.layer.borderColor = UIColor(hex: "3E8CF7").cgColor
            
            enduranceImageView.image = UIImage(named: "selected-image")
        default:
            enduranceView.clipsToBounds = true
            enduranceView.layer.cornerRadius = 14
            enduranceView.layer.borderWidth = 0
            enduranceView.layer.borderColor = UIColor.white.cgColor
            enduranceView.layer.shadowColor = UIColor.black.cgColor
            enduranceView.layer.shadowOffset = CGSize(width: 0, height: 0)
            enduranceView.layer.shadowRadius = 8
            enduranceView.layer.shadowOpacity = 0.15
            enduranceView.layer.masksToBounds = false
            
            enduranceImageView.image = UIImage(named: "unselected-image")
        }
        
        continueButton.isEnabled = true
        continueButton.alpha = 1
    }
    
    @IBAction func nextStep(_ sender: Any) {
        hapticFeedback()
        performSegue(withIdentifier: "go_to_level", sender: self)
    }
    
    func userInterfaceConfiguration() {
        continueButton.layer.cornerRadius = continueButton.frame.height/2
        continueButton.layer.masksToBounds = true

        continueButton.isEnabled = false
        continueButton.alpha = 0.2
        
        fitterView.clipsToBounds = true
        fitterView.layer.cornerRadius = 14
        fitterView.layer.borderWidth = 0
        fitterView.layer.borderColor = UIColor.white.cgColor
        fitterView.layer.shadowColor = UIColor.black.cgColor
        fitterView.layer.shadowOffset = CGSize(width: 0, height: 0)
        fitterView.layer.shadowRadius = 8
        fitterView.layer.shadowOpacity = 0.15
        fitterView.layer.masksToBounds = false
        
        weightView.clipsToBounds = true
        weightView.layer.cornerRadius = 14
        weightView.layer.borderWidth = 0
        weightView.layer.borderColor = UIColor.white.cgColor
        weightView.layer.shadowColor = UIColor.black.cgColor
        weightView.layer.shadowOffset = CGSize(width: 0, height: 0)
        weightView.layer.shadowRadius = 8
        weightView.layer.shadowOpacity = 0.15
        weightView.layer.masksToBounds = false
        
        loseWeightView.clipsToBounds = true
        loseWeightView.layer.cornerRadius = 14
        loseWeightView.layer.borderWidth = 0
        loseWeightView.layer.borderColor = UIColor.white.cgColor
        loseWeightView.layer.shadowColor = UIColor.black.cgColor
        loseWeightView.layer.shadowOffset = CGSize(width: 0, height: 0)
        loseWeightView.layer.shadowRadius = 8
        loseWeightView.layer.shadowOpacity = 0.15
        loseWeightView.layer.masksToBounds = false
        
        musclesView.clipsToBounds = true
        musclesView.layer.cornerRadius = 14
        musclesView.layer.borderWidth = 0
        musclesView.layer.borderColor = UIColor.white.cgColor
        musclesView.layer.shadowColor = UIColor.black.cgColor
        musclesView.layer.shadowOffset = CGSize(width: 0, height: 0)
        musclesView.layer.shadowRadius = 8
        musclesView.layer.shadowOpacity = 0.15
        musclesView.layer.masksToBounds = false
        
        enduranceView.clipsToBounds = true
        enduranceView.layer.cornerRadius = 14
        enduranceView.layer.borderWidth = 0
        enduranceView.layer.borderColor = UIColor.white.cgColor
        enduranceView.layer.shadowColor = UIColor.black.cgColor
        enduranceView.layer.shadowOffset = CGSize(width: 0, height: 0)
        enduranceView.layer.shadowRadius = 8
        enduranceView.layer.shadowOpacity = 0.15
        enduranceView.layer.masksToBounds = false
    }

}
