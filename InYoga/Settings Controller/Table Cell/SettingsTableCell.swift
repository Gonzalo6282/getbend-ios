
import UIKit

class SettingsTableCell: UITableViewCell {

    @IBOutlet weak var settingsImage: UIImageView!
    @IBOutlet weak var optionLabel: UILabel!
    
    var tableContent: Settings! {
        didSet {
            updateUI()
        }
    }
    
    func updateUI() {
        settingsImage.image = UIImage(named: tableContent.imageName)
        optionLabel.text = tableContent.settingsOption
    }
}
