
import UIKit

class DescriptionViewController: UIViewController {

    @IBOutlet weak var backgroundImage: UIImageView!
    @IBOutlet weak var personImage: UIImageView!
    @IBOutlet weak var workoutLabel: UILabel!
    @IBOutlet weak var durationView: UIView!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var startButton: UIButton!
    @IBOutlet weak var closeButton: UIButton!
    
    var beginnerRange = 25...45
    var intermediateRange = 45...65
    var advancedRange = 65...85
    
    var exerciseTime = Int()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        userInterfaceConfiguration()
    }
    
    @IBAction func startWorkout(_ sender: Any) {
        hapticFeedback()
        performSegue(withIdentifier: "go_to_exercise", sender: self)
    }
    
    @IBAction func closeDescription(_ sender: Any) {
        hapticFeedback()
        performSegue(withIdentifier: "go_to_app", sender: self)
    }
    
    func userInterfaceConfiguration() {
        overrideUserInterfaceStyle = .light
        
        startButton.layer.cornerRadius = startButton.frame.height/2
        startButton.layer.masksToBounds = true
        
        closeButton.layer.cornerRadius = closeButton.frame.height/2
        closeButton.layer.masksToBounds = true
        
        durationView.layer.cornerRadius = durationView.frame.height/2
        durationView.layer.masksToBounds = true
        
        titleLabel.text = Constants.titleCaptionPass
        subtitleLabel.text = Constants.subtitleCaptionPass
        descriptionTextView.text = Constants.descriptionPass
        
        if Constants.isOnline == true {
            workoutLabel.text = "Yoga"
            
            durationLabel.text = Constants.exerciseTimePass + " min"
            
            // Same cached images as Home, so they appear straight away.
            ImageLoader.shared.image(at: Constants.imagePass) { [weak self] image in
                if let image { self?.personImage.image = image }
            }
            ImageLoader.shared.image(at: Constants.backgroundImagePass, maxPixels: 2400) { [weak self] image in
                if let image { self?.backgroundImage.image = image }
            }
            // Start saving the video while the description is read (Wi-Fi only).
            if let video = URL(string: ExerciseVideos.resolve(Constants.videoPass)) { VideoCache.shared.prefetch(video) }
        } else {
            workoutLabel.text = "Workout"
            
            personImage.isHidden = true
            backgroundImage.image = UIImage(named: Constants.backgroundImagePass)
            
            if Constants.save.value(forKey: "level-saved") == nil {
                Constants.exerciseTimePass = "45"
                durationLabel.text = Constants.exerciseTimePass + " sec"
            } else {
                if Constants.save.string(forKey: "level")! == "Beginner" {
                    exerciseTime = beginnerRange.randomElement()!
                    Constants.exerciseTimePass = String(exerciseTime)
                    Constants.exerciseLevelPass = "Beginner"
                    durationLabel.text = Constants.exerciseTimePass + " sec"
                } else if Constants.save.string(forKey: "level")! == "Intermediate" {
                    exerciseTime = intermediateRange.randomElement()!
                    Constants.exerciseTimePass = String(exerciseTime)
                    Constants.exerciseLevelPass = "Intermediate"
                    durationLabel.text = Constants.exerciseTimePass + " sec"
                } else if Constants.save.string(forKey: "level")! == "Advanced" {
                    exerciseTime = advancedRange.randomElement()!
                    Constants.exerciseTimePass = String(exerciseTime)
                    Constants.exerciseLevelPass = "Advanced"
                    durationLabel.text = Constants.exerciseTimePass + " sec"
                }
            }
        }
    }

}

extension UIImage {

    public static func loadFrom(url: URL, completion: @escaping (_ image: UIImage?) -> ()) {
        DispatchQueue.global().async {
            if let data = try? Data(contentsOf: url) {
                DispatchQueue.main.async {
                    completion(UIImage(data: data))
                }
            } else {
                DispatchQueue.main.async {
                    completion(nil)
                }
            }
        }
    }

}
