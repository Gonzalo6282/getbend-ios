

import UIKit
import AVKit
import AVFoundation
import SRCountdownTimer

class ExerciseViewController: UIViewController {
    
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var videoView: UIView!
    @IBOutlet weak var progressView: SRCountdownTimer!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var blurView: UIVisualEffectView!
    @IBOutlet weak var spinner: UIActivityIndicatorView!
    
    var player = AVPlayer()
    var playerLayer: AVPlayerLayer!
    var playerItem: AVPlayerItem?
    var playbackLikelyToKeepUpKeyPathObserver: NSKeyValueObservation?
    var playbackBufferEmptyObserver: NSKeyValueObservation?
    var playbackBufferFullObserver: NSKeyValueObservation?
    
    var exerciseTime = Int()
    var countDownTime = Double()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        progressView.delegate = self
        
        userInterfaceConfiguration()
        startTimer()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        playVideo()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        player.pause()
        progressView.pause()
    }
    
    @IBAction func backToMenu(_ sender: Any) {
        hapticFeedback()
        
        player.pause()
        performSegue(withIdentifier: "go_to_app", sender: self)
    }
    
    func startTimer() {
        if Constants.isOnline == true {
            progressView.start(beginingValue: Int(Constants.exerciseTimePass)!*60, interval: 1)
        } else {
            progressView.start(beginingValue: Int(Constants.exerciseTimePass)!, interval: 1)
        }
    }
    
    func playVideo() {
        if Constants.isOnline == true {
            startSpinner()
            
            let fileUrl = URL(string: Constants.videoPass)
            player = AVPlayer(url: fileUrl!)
            playerLayer = AVPlayerLayer(player: player)
            
            playerLayer.frame = videoView.bounds
            playerLayer.videoGravity = AVLayerVideoGravity.resizeAspectFill
            videoView.layer.addSublayer(playerLayer)
            
            self.player.addPeriodicTimeObserver(forInterval: CMTimeMake(value: 1, timescale: 600), queue: DispatchQueue.main, using: { time in
                if self.player.currentItem?.status == AVPlayerItem.Status.readyToPlay {
                    if (self.player.currentItem?.isPlaybackLikelyToKeepUp) != nil {
                        self.stopSpinner()
                    }
                }
            })
            
            self.player.play()
        } else {
            let path = URL(fileURLWithPath: Bundle.main.path(forResource: Constants.videoPass, ofType: "mp4")!)
            let player = AVPlayer(url: path)
            playerLayer = AVPlayerLayer(player: player)
            
            playerLayer.frame = videoView.bounds
            playerLayer.videoGravity = AVLayerVideoGravity.resizeAspectFill
            videoView.layer.addSublayer(playerLayer)
            
            player.play()
            
            player.actionAtItemEnd = AVPlayer.ActionAtItemEnd.none
            NotificationCenter.default.addObserver(self, selector: #selector(ExerciseViewController.videoDidPlayToEnd(_:)), name: NSNotification.Name(rawValue: "AVPlayerItemDidPlayToEndTimeNotification"), object: player.currentItem)
        }
    }
    
    @objc func videoDidPlayToEnd(_ notification: Notification){
        playVideo()
    }
    
    func startSpinner() {
        blurView.isHidden = false
        spinner.isHidden = false
        spinner.startAnimating()
    }
    
    func stopSpinner() {
        blurView.isHidden = true
        spinner.isHidden = true
        spinner.stopAnimating()
    }
    
    func userInterfaceConfiguration() {
        closeButton.layer.cornerRadius = closeButton.frame.height/2
        closeButton.layer.masksToBounds = true
        
        progressView.labelFont = UIFont.systemFont(ofSize: 36, weight: .bold)
        progressView.labelTextColor = UIColor(hex: "FFFFFF")
        
        if Constants.isOnline == true {
            progressView.useMinutesAndSecondsRepresentation = true
        } else {
            progressView.useMinutesAndSecondsRepresentation = false
            
            blurView.isHidden = true
            spinner.isHidden = true
            spinner.stopAnimating()
        }
        
        progressView.lineWidth = 16
        
        captionLabel.text = Constants.titleCaptionPass
        
        overrideUserInterfaceStyle = .light
        UIApplication.shared.isIdleTimerDisabled = true
    }
}

extension ExerciseViewController: SRCountdownTimerDelegate {
    func timerDidEnd(sender: SRCountdownTimer, elapsedTime: TimeInterval) {
        self.performSegue(withIdentifier: "go_to_complete", sender: self)
    }
}

