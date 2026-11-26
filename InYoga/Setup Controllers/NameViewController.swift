
import UIKit

class NameViewController: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var underLineView: UIView!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var bottomConstraintTextField: NSLayoutConstraint!
    @IBOutlet weak var supportView: UIView!
    
    let center = UNUserNotificationCenter.current()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardNotification), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardNotification), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        nameTextField.delegate = self
        nameTextField.addTarget(self, action: #selector(actionTextFieldIsEditingChanged), for: UIControl.Event.editingChanged)
        if nameTextField.text == "" {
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
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardNotification), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleKeyboardNotification), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        UIView.animate(withDuration: 1.0, delay: 0, options: [.autoreverse, .repeat, .allowUserInteraction], animations: {
            self.continueButton.transform = CGAffineTransform(scaleX: 1.02, y: 1.02) }, completion: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.supportView.superview?.setNeedsLayout()
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        hapticFeedback()
        
        Constants.save.set(nameTextField.text, forKey: "name")
        Constants.save.set(true, forKey: "name-saved")
        
        performSegue(withIdentifier: "go_to_finish", sender: self)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
        
        return false
    }
    
    @objc func actionTextFieldIsEditingChanged(sender: UITextField) {
        if nameTextField.text == "" {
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
    
    func userInterfaceConfiguration(){
        continueButton.layer.cornerRadius = continueButton.frame.height/2
        continueButton.layer.masksToBounds = true

        if Constants.save.value(forKey: "name-saved") == nil {
            nameTextField.text = ""
        } else {
            continueButton.isEnabled = true
            continueButton.alpha = 1
            nameTextField.text = Constants.save.string(forKey: "name")!
        }
        
        overrideUserInterfaceStyle = .light
    }
}

