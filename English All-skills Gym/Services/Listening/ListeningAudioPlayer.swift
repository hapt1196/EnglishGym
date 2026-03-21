import Foundation
import AVFoundation
import Combine

// MARK: - Listening Audio Player
/// Singleton audio engine for the Listening module.
/// Manages AVAudioSession, playback, segment play, rewind, and rate control.

@MainActor
final class ListeningAudioPlayer: ObservableObject {

    static let shared = ListeningAudioPlayer()

    // MARK: - Published State

    @Published private(set) var isPlaying = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var playbackRate: Float = 1.0
    @Published private(set) var isLoaded = false

    // MARK: - Private State

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var audioFile: AVAudioFile?
    private var segmentEndTime: TimeInterval = 0
    private var segmentStartTime: TimeInterval = 0
    private var timeObserver: Any?
    private var displayLink: CADisplayLink?

    private init() {}

    // MARK: - Load Audio

    func loadAudio(fileName: String) {
        stopAndCleanup()

        guard let url = Bundle.main.url(forResource: fileName, withExtension: nil) else {
            print("ListeningAudioPlayer: file not found - \(fileName)")
            return
        }

        do {
            try configureAudioSession()
            try setupAudioEngine(url: url)
            isLoaded = true
        } catch {
            print("ListeningAudioPlayer: load error - \(error.localizedDescription)")
        }
    }

    private func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default, options: [])
        try session.setActive(true)
    }

    private func setupAudioEngine(url: URL) throws {
        audioFile = try AVAudioFile(forReading: url)
        guard let file = audioFile else { return }

        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()

        guard let engine = audioEngine, let player = playerNode else { return }

        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: file.processingFormat)
        duration = Double(file.length) / file.processingFormat.sampleRate

        try engine.start()
    }

    // MARK: - Play Segment

    /// Play audio from startTime to endTime, then auto-pause.
    func playSegment(start: TimeInterval, end: TimeInterval) {
        guard let player = playerNode, let file = audioFile, let engine = audioEngine else { return }

        if !engine.isRunning {
            do { try engine.start() } catch { return }
        }

        player.stop()

        let sampleRate = file.processingFormat.sampleRate
        let startFrame = AVAudioFramePosition(start * sampleRate)
        let endFrame = AVAudioFramePosition(end * sampleRate)
        let frameCount = AVAudioFrameCount(endFrame - startFrame)

        guard frameCount > 0 else { return }

        segmentStartTime = start
        segmentEndTime = end

        player.scheduleSegment(
            file,
            startingFrame: startFrame,
            frameCount: frameCount,
            at: nil
        ) { [weak self] in
            Task { @MainActor in
                self?.handlePlaybackCompletion()
            }
        }

        player.rate = playbackRate
        player.play()
        isPlaying = true
        currentTime = start
        startTimeTracking()
    }

    private func handlePlaybackCompletion() {
        isPlaying = false
        currentTime = segmentEndTime
        stopTimeTracking()
    }

    // MARK: - Playback Controls

    func togglePlayPause() {
        guard let player = playerNode, let engine = audioEngine else { return }

        if !engine.isRunning {
            do { try engine.start() } catch { return }
        }

        if isPlaying {
            player.pause()
            isPlaying = false
            stopTimeTracking()
        } else {
            // Resume from current position
            player.play()
            isPlaying = true
            startTimeTracking()
        }
    }

    func rewind(seconds: TimeInterval = 5.0) {
        guard let player = playerNode, let file = audioFile else { return }

        let sampleRate = file.processingFormat.sampleRate
        let newTime = max(segmentStartTime, currentTime - seconds)
        let newFrame = AVAudioFramePosition(newTime * sampleRate)
        let remainingFrames = AVAudioFrameCount(AVAudioFramePosition(segmentEndTime * sampleRate) - newFrame)

        guard remainingFrames > 0 else { return }

        player.stop()
        player.scheduleSegment(
            file,
            startingFrame: newFrame,
            frameCount: remainingFrames,
            at: nil
        ) { [weak self] in
            Task { @MainActor in
                self?.handlePlaybackCompletion()
            }
        }

        currentTime = newTime
        player.rate = playbackRate
        player.play()
        isPlaying = true
    }

    func setPlaybackRate(_ rate: Float) {
        playbackRate = rate
        playerNode?.rate = rate
    }

    // MARK: - Time Tracking

    private func startTimeTracking() {
        stopTimeTracking()
        displayLink = CADisplayLink(target: self, selector: #selector(tickTime))
        displayLink?.preferredFrameRateRange = CAFrameRateRange(minimum: 15, maximum: 30)
        displayLink?.add(to: .main, forMode: .common)
    }

    @objc private func tickTime() {
        guard isPlaying, let player = playerNode, let file = audioFile else { return }

        if let nodeTime = player.lastRenderTime,
           let playerTime = player.playerTime(forNodeTime: nodeTime) {
            let sampleRate = file.processingFormat.sampleRate
            let elapsed = Double(playerTime.sampleTime) / sampleRate
            currentTime = segmentStartTime + (elapsed * Double(playbackRate))
        }
    }

    private func stopTimeTracking() {
        displayLink?.invalidate()
        displayLink = nil
    }

    // MARK: - Cleanup

    func stopAndCleanup() {
        playerNode?.stop()
        audioEngine?.stop()
        stopTimeTracking()
        isPlaying = false
        currentTime = 0
        isLoaded = false
        audioFile = nil
        playerNode = nil
        audioEngine = nil

        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    deinit {
        // Safe cleanup outside main actor
        Task { @MainActor in
            stopAndCleanup()
        }
    }
}
