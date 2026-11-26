

import Foundation
import UIKit

class TableCell: UITableViewCell {

    @IBOutlet weak var backgroundImageView: UIImageView!
    @IBOutlet weak var programImageView: UIImageView!
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var durationView: UIView!
    
    private var imageLoader: ImageLoader { .shared }
    /// The workout this cell shows now, so a late image from a reused cell is ignored.
    private var shownTitle: String?

    override func prepareForReuse() {
        super.prepareForReuse()
        programImageView.image = nil
        backgroundImageView.image = nil
    }
    
    var jsonModel:JSONModel? {
        didSet {
            durationView.layer.cornerRadius = durationView.frame.height/2
            durationView.layer.masksToBounds = true
            
            guard let jsonModel = jsonModel else {return}
            let title = jsonModel.title
            shownTitle = title
            
            if let title = jsonModel.title {
                self.captionLabel.text = title
            } else {
                self.captionLabel.text = Constants.emptyText
            }
            
            if let shortDescription = jsonModel.shortDescription {
                self.descriptionLabel.text = shortDescription
            } else {
                self.descriptionLabel.text = Constants.emptyText
            }
            
            if let duration = jsonModel.duration {
                self.durationLabel.text = duration + " min"
            } else {
                self.durationLabel.text = Constants.emptyText
            }
            
            if let imageName = jsonModel.image {
                imageLoader.obtainImageWithPath(imagePath: imageName) { [weak self] image in
                    guard let self, self.shownTitle == title else { return }
                    self.programImageView.image = image
                }
            } else {
                self.programImageView.image = UIImage(named: Constants.placeholderImage)
            }
            
            if let backgroundImageName = jsonModel.backgroundImage {
                imageLoader.obtainImageWithPath(imagePath: backgroundImageName) { [weak self] backgroundImage in
                    guard let self, self.shownTitle == title else { return }
                    self.backgroundImageView.image = backgroundImage
                }
            } else {
                self.programImageView.image = UIImage(named: Constants.placeholderImage)
            }
        }
    }
}
