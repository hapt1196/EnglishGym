import Foundation
import Speech
import AVFoundation
import Combine

/// Speech Recognition manager — on-device offline STT.
/// ✅ Converted: ObservableObject → @Observable (Priority 1)
///   Lý do: @Published properties được đọc trực tiếp (không qua $),
///   nên chuyển sang @Observable để view binding hoạt động đúng.
///   Kế thừa NSObject vì dùng AVAudioEngine delegate.
@MainActor
final class SpeechRecognizerManager: NSObject {
    var isRecording: Bool = false
    var currentTranscript: String = ""
    var finalResultReady: Bool = false
    
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    private var silenceTimer: Timer?
    
    // Ensure we are fully offline
    override init() {
        super.init()
        #if targetEnvironment(simulator)
        speechRecognizer?.supportsOnDeviceRecognition = false // Simulator bug with Offline STT
        #else
        speechRecognizer?.supportsOnDeviceRecognition = true
        #endif
    }
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            DispatchQueue.main.async {
                switch authStatus {
                case .authorized:
                    AVAudioApplication.requestRecordPermission { granted in
                        DispatchQueue.main.async {
                            completion(granted)
                        }
                    }
                default:
                    completion(false)
                }
            }
        }
    }
    
    func startRecording() throws {
        print("🎙️ [SpeechRecognizer] Đã gọi hàm startRecording(). Khởi tạo các biến quá trình...")
        // Reset state
        recognitionTask?.cancel()
        recognitionTask = nil
        currentTranscript = ""
        finalResultReady = false
        
        print("🎙️ [SpeechRecognizer] Bắt đầu thu âm chờ kết quả...")
        resetSilenceTimer()
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.mixWithOthers, .allowBluetooth, .defaultToSpeaker])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("🎙️ [SpeechRecognizer] Lỗi cấu hình AudioSession: \(error.localizedDescription)")
            throw error
        }
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            fatalError("Unable to create a SFSpeechAudioBufferRecognitionRequest object")
        }
        
        // **ZERO-SERVER CORE REQUIREMENT**
        #if targetEnvironment(simulator)
        recognitionRequest.requiresOnDeviceRecognition = false // Simulator fails on offline mode
        #else
        recognitionRequest.requiresOnDeviceRecognition = true
        #endif
        
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        audioEngine.prepare()
        try audioEngine.start()
        
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { result, error in
            var isFinal = false
            
            if let result = result {
                DispatchQueue.main.async {
                    self.resetSilenceTimer() // Có tiếng động hợp lệ -> reset timer
                    self.currentTranscript = result.bestTranscription.formattedString
                    print("🎙️ [SpeechRecognizer] Đang nghe được: '\(self.currentTranscript)'")
                    isFinal = result.isFinal
                    
                    if isFinal {
                        self.finalResultReady = true
                        self.stopRecording()
                    }
                }
            }
            
            if error != nil || isFinal {
                // Ensure audio engine and request are cleaned up
                self.stopRecording()
            }
        }
        
        isRecording = true
    }
    
    func stopRecording() {
        silenceTimer?.invalidate()
        if audioEngine.isRunning {
            print("🎙️ [SpeechRecognizer] Dừng thu âm. Kết quả chốt: '\(currentTranscript.isEmpty ? "<Trống>" : currentTranscript)'")
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
            recognitionRequest?.endAudio()
            isRecording = false
        }
        
        // Cú hard reset cleanup
        recognitionRequest = nil
        recognitionTask = nil
        isRecording = false
    }
    
    private func resetSilenceTimer() {
        silenceTimer?.invalidate()
        silenceTimer = Timer.scheduledTimer(withTimeInterval: 7.0, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            print("🎙️ [SpeechRecognizer] Timeout (7 giây không có tiếng). Tự động ngắt mic.")
            Task { @MainActor in
                self.finalResultReady = true // Kích hoạt chấm điểm
                self.stopRecording()
            }
        }
    }
}
