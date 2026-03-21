
import Foundation
import AVFoundation
import Speech
import Combine

/// `AudioSessionManager` — Nhạc trưởng quản lý toàn bộ vòng lặp Nghe-Nhái.
///
/// # Vòng đời trạng thái (Flow):
/// ```
///  [IDLE]  --tapSpeak()-->  [PLAYING_TTS]  --finished-->  [READY_TO_RECORD]
///                                                                  |
///                              [RECORDING] <--tapMic()------------+
///                                   |
///        evaluateFinalScore() <--7s/tapMic()-- [RECORDING]
/// ```
///
/// # Cấu hình AVAudioSession Key Rules:
/// - **Mode PHÁT ÂM (TTS):** `.playback` / `.spokenAudio` — Ưu tiên loa, không chiếm Mic.
/// - **Mode THU ÂM (STT):** `.playAndRecord` / `.default` — Cho phép cả Mic lẫn Speaker,
///   options `.mixWithOthers` tắt đi tránh xung đột, `.allowBluetooth` để hỗ trợ tai nghe.
/// - Khi chuyển chế độ, PHẢI gọi `audioSession.setActive(false)` để giải phóng tài nguyên
///   trước khi cấu hình lại. Đây là bước then chốt ngăn crash/đơ máy.

@MainActor
class AudioSessionManager: NSObject, ObservableObject {


    // MARK: - State Machine
    enum AudioMode: Equatable {
        case idle
        case playing          // TTS đang phát
        case readyToRecord    // TTS đã xong, đang chờ user bấm Mic
        case recording        // STT đang thu âm
    }

    @Published var currentMode: AudioMode = .idle
    @Published var isPlaying: Bool = false
    @Published var isRecording: Bool = false

    // MARK: - TTS Engine
    private let synthesizer = AVSpeechSynthesizer()
    private var ttsVoice: AVSpeechSynthesisVoice? = AVSpeechSynthesisVoice(language: "en-US")

    // MARK: - STT Engine
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    // MARK: - State
    @Published var currentTranscript: String = ""
    @Published var finalResultReady: Bool = false
    private var silenceTimer: Timer?

    /// Callback khi TTS phát xong — View/ViewModel có thể lắng nghe để tự động bật Mic.
    var onPlaybackFinished: (() -> Void)?
    /// Callback khi kết quả STT sẵn sàng.
    var onTranscriptUpdated: ((String) -> Void)?

    // MARK: - Init
    override init() {
        super.init()
        synthesizer.delegate = self
        #if !targetEnvironment(simulator)
        speechRecognizer?.supportsOnDeviceRecognition = true
        #endif
    }

    // MARK: - Authorization
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                guard status == .authorized else { completion(false); return }
                AVAudioApplication.requestRecordPermission { granted in
                    DispatchQueue.main.async { completion(granted) }
                }
            }
        }
    }

    // MARK: - PUBLIC API

    /// Phát âm thanh mẫu (TTS) cho một đoạn text.
    /// - Parameter text: Đoạn text cần phát âm.
    /// - Parameter rate: Tốc độ đọc. Mặc định 0.42 (chậm hơn người thường một chút để dễ nhái).
    func speak(text: String, rate: Float = 0.42) {
        // Dừng STT nếu có trước khi phát TTS
        stopRecordingEngine()

        currentTranscript = ""
        finalResultReady = false

        // Bước 1: Giải phóng AudioSession cũ, cấu hình lại cho TTS
        activateTTSSession()

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = ttsVoice
        utterance.rate = rate
        utterance.postUtteranceDelay = 0.2     // Khoảng nghỉ sau câu
        utterance.pitchMultiplier = 1.05

        currentMode = .playing
        isPlaying = true
        synthesizer.speak(utterance)
        print("🔊 [AudioSession] BẮT ĐẦU PHÁT ÂM: \"\(text)\"")
    }

    /// Bắt đầu thu âm giọng nói.
    func startRecording() {
        guard currentMode != .recording else { return }

        // Dừng TTS nếu đang phát
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        do {
            // Bước 1: Deactivate, reconfig AVAudioSession cho STT
            activateSTTSession()

            // Bước 2: Khởi tạo STT
            try setupRecognitionEngine()

            currentMode = .recording
            isRecording = true
            print("🎙️ [AudioSession] BẮT ĐẦU THU ÂM")

        } catch {
            print("🎙️ [AudioSession] LỖI khởi động STT: \(error.localizedDescription)")
        }
    }

    /// Dừng thu âm và kích hoạt kết quả chấm điểm.
    func stopRecording() {
        guard isRecording else { return }

        silenceTimer?.invalidate()
        finalResultReady = true
        stopRecordingEngine()

        print("🎙️ [AudioSession] DỪNG THU ÂM. Kết quả chốt: '\(currentTranscript.isEmpty ? "<Trống>" : currentTranscript)'")
    }

    // MARK: - PRIVATE: AVAudioSession Config

    private func activateTTSSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            // Giải phóng mic/audio cũ trước
            try session.setActive(false, options: .notifyOthersOnDeactivation)
            // Phát âm thuần, ưu tiên loa ngoài, KHÔNG chiếm mic
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true)
            print("🔊 [AudioSession] Session → PHÁT ÂM (.playback / .spokenAudio)")
        } catch {
            print("🔊 [AudioSession] Lỗi cấu hình TTS Session: \(error)")
        }
    }

    private func activateSTTSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            // Giải phóng session TTS trước
            try session.setActive(false, options: .notifyOthersOnDeactivation)
            // Thu âm: cần cả mic lẫn speaker để nghe lại
            try session.setCategory(.playAndRecord, mode: .default, options: [.allowBluetooth, .defaultToSpeaker])
            try session.setActive(true)
            print("🎙️ [AudioSession] Session → THU ÂM (.playAndRecord / .default)")
        } catch {
            print("🎙️ [AudioSession] Lỗi cấu hình STT Session: \(error)")
        }
    }

    // MARK: - PRIVATE: STT Engine Setup

    private func setupRecognitionEngine() throws {
        // Cleanup engine cũ tuyệt đối để tránh crash "nullptr == Tap()"
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }

        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        currentTranscript = ""
        finalResultReady = false

        let request = SFSpeechAudioBufferRecognitionRequest()
        #if targetEnvironment(simulator)
        request.requiresOnDeviceRecognition = false
        #else
        request.requiresOnDeviceRecognition = true
        #endif

        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        resetSilenceTimer()

        recognitionTask = speechRecognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }

            if let result = result {
                let text = result.bestTranscription.formattedString
                Task { @MainActor in
                    let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !cleaned.isEmpty {
                        self.currentTranscript = text
                        self.resetSilenceTimer()
                        print("🎙️ [AudioSession] Đang nghe: '\(text)'")
                        self.onTranscriptUpdated?(text)
                    }
                }

                if result.isFinal {
                    Task { @MainActor in
                        self.stopRecording()
                    }
                }
            }

            if error != nil {
                Task { @MainActor in
                    self.stopRecordingEngine()
                }
            }
        }
    }

    private func stopRecordingEngine() {
        silenceTimer?.invalidate()
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask = nil
        isRecording = false
        if currentMode == .recording {
            currentMode = .idle
        }
    }

    private func resetSilenceTimer() {
        silenceTimer?.invalidate()
        silenceTimer = Timer.scheduledTimer(withTimeInterval: 7.0, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            print("🎙️ [AudioSession] Timeout 7s. Tự động ngắt mic.")
            Task { @MainActor in
                self.stopRecording()
            }
        }
    }
}

// MARK: - AVSpeechSynthesizerDelegate
extension AudioSessionManager: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isPlaying = false
            self.currentMode = .readyToRecord
            print("🔊 [AudioSession] Phát âm XONG → sẵn sàng ghi âm")
            self.onPlaybackFinished?()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isPlaying = false
            print("🔊 [AudioSession] Phát âm bị HỦY")
        }
    }
}
