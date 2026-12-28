import AVFoundation

/// Calm music under the exercise videos (the videos themselves play muted).
///
/// - The tracks are bundled in the app (Music folder); a new track is picked each session.
/// - It never interrupts the person's own music or podcast: if something else is playing,
///   GetBend stays quiet and their audio carries on.
/// - People can switch it off in Settings › Workouts › Background music.
@MainActor
final class BackgroundMusic {
    static let shared = BackgroundMusic()

    /// File names in InYoga/Music (without .mp3). Licence: Pixabay Content License.
    static let tracks: [String] = [
        "music-light-stretching",
        "music-yoga-sunrise-flow-stretch",
        "music-sunrise-yoga-flow",
        "music-morning-sun-yoga-flow",
        "music-calm-waters",
    ]

    static let settingKey = "backgroundMusicOn"

    /// On unless the person switched it off in Settings.
    static var isOn: Bool {
        UserDefaults.standard.object(forKey: settingKey) as? Bool ?? true
    }

    private var player: AVAudioPlayer?
    private let volume: Float = 0.45

    /// A session started: picks a track and plays it quietly on a loop.
    func start() {
        stop()
        guard Self.isOn else { return }
        let session = AVAudioSession.sharedInstance()
        // Let the person's own audio win.
        guard !session.isOtherAudioPlaying else { return }
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)

        let available = Self.tracks.compactMap { Bundle.main.url(forResource: $0, withExtension: "mp3") }
        guard let url = available.randomElement(), let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.numberOfLoops = -1
        player.volume = 0
        player.play()
        player.setVolume(volume, fadeDuration: 1.5)
        self.player = player
    }

    func pause() { player?.pause() }

    func resume() {
        guard let player, !player.isPlaying else { return }
        player.play()
    }

    /// Fades out and stops (session finished or closed).
    func stop() {
        guard let player else { return }
        self.player = nil
        player.setVolume(0, fadeDuration: 0.8)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            player.stop()
            try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
        }
    }
}
