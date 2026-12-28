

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
        // Calm music under the (muted) video: see BackgroundMusic.swift.
        BackgroundMusic.shared.start()

        // Lock Screen / Dynamic Island timer with Pause and Stop.
        LiveWorkout.shared.screen = self
        LiveWorkout.shared.begin(name: Constants.titleCaptionPass, kind: Constants.isOnline ? .workout : .stretch,
                                 totalSeconds: totalSeconds, remaining: progressView.remainingTime)

        // Tap the countdown to pause or resume.
        progressView.isUserInteractionEnabled = true
        progressView.isAccessibilityElement = true
        progressView.accessibilityTraits = .button
        progressView.accessibilityLabel = "Pause"
        progressView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(togglePause)))

        // Back from the Lock Screen: the countdown catches up with the clock.
        NotificationCenter.default.addObserver(self, selector: #selector(cameBack),
                                               name: UIApplication.willEnterForegroundNotification, object: nil)
    }

    private var totalSeconds: Int {
        let value = Int(Constants.exerciseTimePass) ?? 0
        return Constants.isOnline ? value * 60 : value
    }

    /// Paused by the person (not by leaving the screen).
    private var pausedByUser = false

    @objc private func togglePause() {
        hapticFeedback()
        if pausedByUser {
            pausedByUser = false
            progressView.resume()
            player.play()
            BackgroundMusic.shared.resume()
            progressView.accessibilityLabel = "Pause"
            LiveWorkout.shared.resumed(name: Constants.titleCaptionPass, remaining: progressView.remainingTime)
        } else {
            pausedByUser = true
            progressView.pause()
            player.pause()
            BackgroundMusic.shared.pause()
            progressView.accessibilityLabel = "Resume"
            LiveWorkout.shared.paused(remaining: progressView.remainingTime)
        }
    }

    @objc private func cameBack() {
        guard !pausedByUser, progressView.remainingTime > 0 else { return }
        player.play()
        BackgroundMusic.shared.resume()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        playVideo()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = videoView.bounds
        // The videos are landscape. iPad upright: show the whole video;
        // otherwise fill the screen as in 1.0.
        let upright = videoView.bounds.height > videoView.bounds.width
        var showWhole = UIDevice.isPad && upright
        #if DEBUG
        if DebugScreens.isScreenshotMode { showWhole = false } // App Store shots fill the screen
        #endif
        playerLayer?.videoGravity = showWhole ? .resizeAspect : .resizeAspectFill
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        player.pause()
        progressView.pause()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        statusObserver?.invalidate()
        player.pause()
        // A paused countdown keeps its timer (and view) alive; stop it for good.
        progressView?.reset()
    }
    
    @IBAction func backToMenu(_ sender: Any) {
        hapticFeedback()
        
        LiveWorkout.shared.cancel()
        player.pause()
        BackgroundMusic.shared.stop()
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
        // Micah's video, or the original one: see ExerciseVideos.swift.
        let video = ExerciseVideos.resolve(Constants.videoPass)
        if Constants.isOnline {
            guard let remote = URL(string: video) else { return }
            // Saved copy from an earlier play (or the preload on the description
            // screen) starts instantly; otherwise stream it.
            url = VideoCache.shared.localFile(for: remote) ?? remote
            if url.isFileURL { stopSpinner() } else { startSpinner() }
            VideoCache.shared.prefetch(remote)
        } else {
            guard let path = Bundle.main.path(forResource: video, ofType: "mp4") else { return }
            url = URL(fileURLWithPath: path)
        }

        let item = AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 5
        looper = AVPlayerLooper(player: player, templateItem: item)
        // The videos play without sound; the music comes from BackgroundMusic.
        player.isMuted = true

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

extension ExerciseViewController: LiveWorkoutScreen {
    func liveWorkoutToggle() { togglePause() }
    func liveWorkoutStop() { backToMenu(self) }
}

extension ExerciseViewController: SRCountdownTimerDelegate {
    func timerDidEnd(sender: SRCountdownTimer, elapsedTime: TimeInterval) {
        LiveWorkout.shared.finished()
        BackgroundMusic.shared.stop()
        self.performSegue(withIdentifier: "go_to_complete", sender: self)
    }
}

