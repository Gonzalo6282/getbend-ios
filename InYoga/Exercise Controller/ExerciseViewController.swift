

import UIKit
import AVKit
import AVFoundation

class ExerciseViewController: UIViewController {
    
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var videoView: UIView!
    @IBOutlet weak var progressView: SRCountdownTimer!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var blurView: UIVisualEffectView!
    @IBOutlet weak var spinner: UIActivityIndicatorView!
    
    /// One player for the whole screen; AVPlayerLooper repeats the stretch
    /// videos without creating new players (1.0 stacked a new player and
    /// layer on every loop, which made long stretches laggy).
    var player = AVQueuePlayer()
    var playerLayer: AVPlayerLayer?
    private var looper: AVPlayerLooper?
    private var statusObserver: NSKeyValueObservation?

    var exerciseTime = Int()
    var countDownTime = Double()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        progressView.delegate = self
        
        userInterfaceConfiguration()
        startTimer()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        playVideo()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = videoView.bounds
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        player.pause()
        progressView.pause()
    }

    deinit {
        statusObserver?.invalidate()
        player.pause()
        // A paused countdown keeps its timer (and view) alive; stop it for good.
        progressView?.reset()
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
        // Already set up (e.g. back from the background): just carry on.
        if playerLayer != nil {
            player.play()
            return
        }

        let url: URL
        if Constants.isOnline {
            guard let remote = URL(string: Constants.videoPass) else { return }
            // Saved copy from an earlier play (or the preload on the description
            // screen) starts instantly; otherwise stream it.
            url = VideoCache.shared.localFile(for: remote) ?? remote
            if url.isFileURL { stopSpinner() } else { startSpinner() }
            VideoCache.shared.prefetch(remote)
        } else {
            guard let path = Bundle.main.path(forResource: Constants.videoPass, ofType: "mp4") else { return }
            url = URL(fileURLWithPath: path)
        }

        let item = AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 5
        looper = AVPlayerLooper(player: player, templateItem: item)

        let layer = AVPlayerLayer(player: player)
        layer.frame = videoView.bounds
        layer.videoGravity = .resizeAspectFill
        videoView.layer.addSublayer(layer)
        playerLayer = layer

        // Spinner off as soon as the video is actually playing.
        statusObserver = player.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self] player, _ in
            guard player.timeControlStatus == .playing else { return }
            DispatchQueue.main.async { self?.stopSpinner() }
        }
        player.play()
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

