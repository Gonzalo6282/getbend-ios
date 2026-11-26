
import UIKit

class AgeViewController: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource {
    
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var pickerView: UIPickerView!
    
    var selectedAge: Int?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        pickerView.delegate = self
        pickerView.dataSource = self

        userInterfaceConfiguration()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        UIView.animate(withDuration: 1.0, delay: 0, options: [.autoreverse, .repeat, .allowUserInteraction], animations: {
            self.continueButton.transform = CGAffineTransform(scaleX: 1.02, y: 1.02) }, completion: nil)
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        81
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        "\(row + 20)"
    }

    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {

        let pickerLabel = UILabel()

        if pickerView.selectedRow(inComponent: component) == row {
            pickerLabel.attributedText = NSAttributedString(string: String(row), attributes: [NSAttributedString.Key.font:UIFont(name: "AvenirNext-Bold", size: 28.0)!, NSAttributedString.Key.foregroundColor: UIColor.systemBlue])

        } else {
            pickerLabel.attributedText = NSAttributedString(string: String(row), attributes: [NSAttributedString.Key.font:UIFont(name: "Avenir Next", size: 26.0)!, NSAttributedString.Key.foregroundColor: UIColor.black])
        }

        pickerLabel.textAlignment = .center
        return pickerLabel
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedAge = row + 18
        pickerView.reloadAllComponents()
    }

    @IBAction func nextStep(_ sender: Any) {
        hapticFeedback()
        performSegue(withIdentifier: "go_to_weight", sender: self)
    }
    
    func userInterfaceConfiguration() {
        continueButton.layer.cornerRadius = continueButton.frame.height/2
        continueButton.layer.masksToBounds = true
    }
    
}
