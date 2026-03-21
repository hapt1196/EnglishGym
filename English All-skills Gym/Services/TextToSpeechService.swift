import Foundation
import AVFoundation
import Combine

/// Dịch vụ Text-to-Speech dùng chung cho Speaking & Listening/Dictation module.
/// Hoàn toàn Offline — powered by AVSpeechSynthesizer (Apple Native).
///
/// **Cách dùng:**
/// ```swift
/// // Trong ViewModel:
/// let tts = TextToSpeechService.shared
///
/// // Phát âm một từ (chậm)
/// tts.speak("breakfast", speed: .slow)
///
/// // Phát một câu (tốc độ bình thường)
/// tts.speak("I usually have breakfast before work.", speed: .normal)
///
/// // Biết khi nào đang phát để disable nút UI
/// tts.$isSpeaking.sink { isSpeaking in ... }
/// ```

@MainActor
final class TextToSpeechService: NSObject, ObservableObject {

    // MARK: - Singleton
    static let shared = TextToSpeechService()

    // MARK: - Public State
    @Published var isSpeaking: Bool = false

    /// Callback khi phát xong — dùng để tự động kích hoạt STT (nếu cần).
    var onFinished: (() -> Void)?

    // MARK: - Enums
    enum SpeakingSpeed {
        case slow       // Dùng cho từ đơn, dictation — rate = 0.38
        case normal     // Dùng cho câu hoàn chỉnh — rate = 0.52
        case fast       // Dùng cho ôn luyện nhanh — rate = 0.58

        var rate: Float {
            switch self {
            case .slow:   return AVSpeechUtteranceMinimumSpeechRate + 0.05
            case .normal: return 0.52
            case .fast:   return 0.58
            }
        }
    }

    // MARK: - Private
    private let synthesizer = AVSpeechSynthesizer()

    private override init() {
        super.init()
        synthesizer.delegate = self
        // Cấu hình AVAudioSession cho chế độ phát âm
        activateAudioSession()
    }

    // MARK: - Public API

    /// Phát âm đoạn text với giọng Anh-Mỹ.
    /// - Parameters:
    ///   - text: Đoạn text cần phát (từ đơn hoặc câu).
    ///   - speed: Tốc độ đọc. Mặc định `.normal`.
    ///   - locale: Giọng đọc. Mặc định `en-US`. Có thể dùng `en-GB`, `en-AU`, v.v.
    func speak(_ text: String, speed: SpeakingSpeed = .normal, locale: String = "en-US") {
        // Dừng nếu đang phát
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .word)
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = bestVoice(for: locale)
        utterance.rate = speed.rate
        utterance.pitchMultiplier = 1.05        // Giọng tự nhiên hơn một chút
        utterance.volume = 1.0
        utterance.postUtteranceDelay = 0.1

        isSpeaking = true
        synthesizer.speak(utterance)

        print("🔊 [TTS] Phát: \"\(text)\" | Speed: \(speed) | Locale: \(locale)")
    }

    /// Dừng phát âm ngay lập tức.
    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    // MARK: - Private: Voice Selection

    /// Chọn giọng tốt nhất cho locale chỉ định.
    /// Ưu tiên: Enhanced > Default > Fallback language initializer.
    /// Tránh dùng AVSpeechSynthesisVoice(language:) trực tiếp vì gây
    /// "DecodingError.dataCorrupted" khi fetch voices qua IPC trên một số thiết bị/simulator.
    private func bestVoice(for locale: String) -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices()
        let prefix = String(locale.prefix(5)) // e.g. "en-US"

        // 1. Enhanced quality (premium voice nếu đã download)
        if let enhanced = voices.first(where: {
            $0.language.hasPrefix(prefix) && $0.quality == .enhanced
        }) {
            return enhanced
        }

        // 2. Bất kỳ giọng nào khớp locale
        if let standard = voices.first(where: { $0.language.hasPrefix(prefix) }) {
            return standard
        }

        // 3. Fallback theo language code (en, fr, …)
        let langCode = String(locale.prefix(2)) // e.g. "en"
        if let fallback = voices.first(where: { $0.language.hasPrefix(langCode) }) {
            return fallback
        }

        // 4. Last resort — hệ thống tự chọn
        return AVSpeechSynthesisVoice(language: locale)
    }

    // MARK: - Private: AVAudioSession

    private func activateAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            // .spokenAudio: tối ưu cho giọng nói, khi có app nhạc đang phát sẽ tự tắt nhạc
            try session.setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
            try session.setActive(true)
        } catch {
            print("🔊 [TTS] Lỗi AVAudioSession: \(error.localizedDescription)")
        }
    }
}

// MARK: - AVSpeechSynthesizerDelegate
extension TextToSpeechService: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            self.onFinished?()
            print("🔊 [TTS] Hoàn tất phát âm.")
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            print("🔊 [TTS] Phát âm bị hủy.")
        }
    }
}
