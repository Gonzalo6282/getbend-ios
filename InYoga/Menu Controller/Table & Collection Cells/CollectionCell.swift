
import UIKit

class CollectionCell: UICollectionViewCell {

    @IBOutlet weak var programImageView: UIImageView!
    
    var collectionContent: Collection! {
        didSet {
            updateUI()
        }
    }
    
    func updateUI() {
        programImageView.image = UIImage(named: collectionContent.imageName)
    }

}
