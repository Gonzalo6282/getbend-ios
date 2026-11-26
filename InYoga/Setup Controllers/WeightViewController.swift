
import UIKit

class WeightViewController: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var weightTextField: UITextField!
    @IBOutlet weak var underLineView: UIView!
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var bottomConstraintTextField: NSLayoutConstraint!
    @IBOutlet weak var supportView: UIView!
    @IBOutlet weak var continueButton: UIButton!
    
    let center = UNUserNotificationCenter.current()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardNotification), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardNotification), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        weightTextField.delegate = self
        weightTextField.addTarget(self, action: #selector(actionTextFieldIsEditingChanged), for: UIControl.Event.editingChanged)
        if weightTextField.text == "" {
            continueButton.isEnabled = false
            continueButton.alpha = 0.2
        } else {
            continueButton.isEnabled = true
            continueButton.alpha = 1
        }

        userInterfaceConfiguration()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        UIView.animate(withDuration: 1.0, delay: 0, options: [.autoreverse, .repeat, .allowUserInteraction], animations: {
            self.continueButton.transform = CGAffineTransform(scaleX: 1.02, y: 1.02) }, completion: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardNotification), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardNotification), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.supportView.superview?.setNeedsLayout()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
        
        return false
    }
    
    @objc func actionTextFieldIsEditingChanged(sender: UITextField) {
        if weightTextField.text == "" {
            continueButton.isEnabled = false
            continueButton.alpha = 0.2
        } else {
            continueButton.isEnabled = true
            continueButton.alpha = 1
        }
     }
    
    @objc func handleKeyboardNotification(_ notification: Notification) {
        
        if let userInfo = notification.userInfo {
            
            let keyboardFrame = (userInfo[UIResponder.keyboardFrameEndUserInfoKey] as AnyObject).cgRectValue
            
            let isKeyboardShowing = notification.name == UIResponder.keyboardWillShowNotification
            
            bottomConstraint?.constant = isKeyboardShowing ? -keyboardFrame!.height : 0
            bottomConstraintTextField?.constant = isKeyboardShowing ? -continueButton.frame.height - 50 : 0
            
            UIView.animate(withDuration: 0.5, animations: { () -> Void in
                self.view.layoutIfNeeded()
            })
        }
    }
    
    @IBAction func nextStep(_ sender: Any) {
        hapticFeedback()
        performSegue(withIdentifier: "go_to_height", sender: self)
        
        Constants.save.set(weightTextField.text, forKey: "weight")
        Constants.save.set(true, forKey: "weight-saved")
    }
    
    func userInterfaceConfiguration() {
        continueButton.layer.cornerRadius = continueButton.frame.height/2
        continueButton.layer.masksToBounds = true

        continueButton.isEnabled = false
        
        weightTextField.keyboardType = UIKeyboardType.numberPad
    }

}

extension UIView {
    func constrainHeight(constant: CGFloat) {
        constraints.forEach {
            if $0.firstAttribute == .height {
                self.removeConstraint($0)
            }
        }
        
        heightAnchor.constraint(equalToConstant: constant).isActive = true
    }
}
