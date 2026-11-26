

import UIKit

class RecordsCell: UITableViewCell {
    
    @IBOutlet weak var holderView: UIView!
    @IBOutlet weak var exerciseLabel: UILabel!
    @IBOutlet weak var exerciseLevelLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var datelabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        holderView.clipsToBounds = true
        holderView.layer.cornerRadius = 16
        holderView.layer.borderWidth = 0
        holderView.layer.borderColor = UIColor.white.cgColor
        holderView.layer.shadowColor = UIColor.black.cgColor
        holderView.layer.shadowOffset = CGSize(width: 0, height: 0)
        holderView.layer.shadowRadius = 6
        holderView.layer.shadowOpacity = 0.15
        holderView.layer.masksToBounds = false
    }
}
