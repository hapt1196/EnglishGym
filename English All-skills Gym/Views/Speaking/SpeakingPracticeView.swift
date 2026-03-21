import SwiftUI
import SwiftData

struct SpeakingPracticeView: View {
    let lesson: Lesson
    @StateObject private var viewModel: SpeakingViewModel
    @Environment(\.dismiss) private var dismiss
    
    // For Mic Pulsing Animation
    @State private var isPulsing = false
    @State private var hasAuthorization = false
    
    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        _viewModel = StateObject(wrappedValue: SpeakingViewModel(lesson: lesson, modelContext: modelContext))
    }
    
    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Custom Nav Bar & Progress
                VStack(spacing: 16) {
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color.App.textSecondary)
                        }
                        
                        Spacer()
                        
                        Text("SPEAKING DRILL")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color.App.speaking)
                            .tracking(1)
                        
                        Spacer()
                        
                        // Placeholder for symmetry
                        Image(systemName: "xmark").opacity(0)
                    }
                    
                    // Instagram Story Style Progress
                    HStack(spacing: 6) {
                        ForEach(0..<4) { index in
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(Color(hex: "#E5E5EA"))
                                        .cornerRadius(2)
                                    
                                    if index < stageIndex() {
                                        Rectangle()
                                            .fill(Color.App.speaking)
                                            .cornerRadius(2)
                                    } else if index == stageIndex() {
                                        Rectangle()
                                            .fill(Color.App.speaking)
                                            .frame(width: geo.size.width) // Simplify animation for now
                                            .cornerRadius(2)
                                    }
                                }
                            }
                            .frame(height: 4)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 24)
                
                // Main Content
                if viewModel.isFinished {
                    SpeakingCompleteView()
                } else if !hasAuthorization {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "mic.slash.fill")
                            .font(.system(size: 64))
                            .foregroundColor(Color.App.textSecondary)
                        Text("Cần cấp quyền Microphone")
                            .font(.system(size: 20, weight: .bold))
                        Text("Để phân tích giọng nói offline, Gym cần truy cập Microphone trực tiếp.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(Color.App.textSecondary)
                            .padding(.horizontal, 32)
                        Button("Cấp quyền") {
                            viewModel.speechManager.requestAuthorization { granted in
                                hasAuthorization = granted
                            }
                        }
                        .padding()
                        .background(Color.App.speaking)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        Spacer()
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 32) {
                            switch viewModel.currentStageType {
                            case .word:
                                WordStageView(viewModel: viewModel, lesson: lesson)
                            case .chunk:
                                ChunkStageView(viewModel: viewModel, lesson: lesson)
                            case .sentence:
                                SentenceStageView(viewModel: viewModel, lesson: lesson)
                            case .monologue:
                                MonologueStageView(viewModel: viewModel, lesson: lesson)
                            }
                            
                            // Live Feedback Text
                            if !viewModel.rawTranscript.isEmpty {
                                Text(viewModel.rawTranscript)
                                    .font(.system(size: 16, design: .rounded))
                                    .foregroundColor(Color.App.textSecondary)
                                    .italic()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(Color.App.surface)
                                    .cornerRadius(12)
                            }
                            
                            // Score Indicator
                            if viewModel.hasScored {
                                VStack(spacing: 12) {
                                    Text("ĐỘ CHÍNH XÁC")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(Color.App.textSecondary)
                                    
                                    Text("\(Int(viewModel.accuracyScore * 100))%")
                                        .font(.system(size: 48, weight: .heavy))
                                        .foregroundColor(viewModel.hasPassedCurrentStage ? Color.App.listening : Color.App.grammar)
                                    
                                    if viewModel.hasPassedCurrentStage {
                                        Button(action: {
                                            viewModel.moveToNextStage()
                                        }) {
                                            Text("CHẶNG TIẾP THEO")
                                                .font(.system(size: 18, weight: .bold))
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 16)
                                                .background(Color.App.speaking)
                                                .foregroundColor(.white)
                                                .cornerRadius(16)
                                        }
                                        .padding(.top, 16)
                                    } else {
                                        Text("Cần đạt >80% để qua chặng. Hãy thử lại!")
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundColor(Color.App.grammar)
                                    }
                                }
                                .padding(.top, 24)
                            } else {
                                VStack(spacing: 12) {
                                    Text("ĐỘ CHÍNH XÁC")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(Color.App.textSecondary)
                                    
                                    Text("--%")
                                        .font(.system(size: 48, weight: .heavy))
                                        .foregroundColor(Color.App.textSecondary.opacity(0.3))
                                    
                                    Text("Sẵn sàng lắng nghe...")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(Color.App.textSecondary)
                                }
                                .padding(.top, 24)
                            }
                            
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    Spacer()
                    
                    // Giant Mic Button Layer
                    if !viewModel.hasPassedCurrentStage {
                        VStack(spacing: 16) {
                            Text(viewModel.speechManager.isRecording ? "Đang nghe... (chạm để dừng)" : "Chạm để bắt đầu nói")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(viewModel.speechManager.isRecording ? Color.App.grammar : Color.App.textSecondary)
                                .opacity(isPulsing ? 0.8 : 1.0)
                                .animation(.easeInOut, value: isPulsing)
                                
                            ZStack {
                            if viewModel.speechManager.isRecording {
                                Circle()
                                    .fill(Color.App.speaking.opacity(0.3))
                                    .frame(width: 140, height: 140)
                                    .scaleEffect(isPulsing ? 1.2 : 1.0)
                                    .opacity(isPulsing ? 0 : 1)
                                    .animation(Animation.easeInOut(duration: 1).repeatForever(autoreverses: false), value: isPulsing)
                            }
                            
                            Button(action: {
                                if viewModel.speechManager.isRecording {
                                    viewModel.speechManager.stopRecording()
                                    viewModel.evaluateFinalScore()
                                    isPulsing = false
                                } else {
                                    try? viewModel.speechManager.startRecording()
                                    isPulsing = true
                                }
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(viewModel.speechManager.isRecording ? Color.App.grammar : Color.App.speaking)
                                        .frame(width: 80, height: 80)
                                        .shadow(color: (viewModel.speechManager.isRecording ? Color.App.grammar : Color.App.speaking).opacity(0.4), radius: 10, x: 0, y: 5)
                                    
                                    Image(systemName: viewModel.speechManager.isRecording ? "stop.fill" : "mic.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        }
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar) // Focus mode
        .onAppear {
            viewModel.speechManager.requestAuthorization { granted in
                self.hasAuthorization = granted
            }
        }
    }
    
    private func stageIndex() -> Int {
        switch viewModel.currentStageType {
        case .word: return 0
        case .chunk: return 1
        case .sentence: return 2
        case .monologue: return 3
        }
    }
}

// MARK: - SubViews

struct WordStageView: View {
    @ObservedObject var viewModel: SpeakingViewModel
    let lesson: Lesson
    @ObservedObject private var tts = TextToSpeechService.shared
    
    var body: some View {
        guard let stages = lesson.content.speakingStages, viewModel.currentStageIndex < stages.stage1Words.count else { return AnyView(EmptyView()) }
        let stage = stages.stage1Words[viewModel.currentStageIndex]
        
        return AnyView(
            VStack(spacing: 8) {
                Text("CHẶNG 1: TỪ ĐƠN")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                
                // Target word
                Text(stage.target)
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundColor(Color.App.textPrimary)
                    .padding(.top, 16)
                
                Text(stage.ipa)
                    .font(.system(size: 18, design: .monospaced))
                    .foregroundColor(Color.App.speaking)
                
                // Speaker button
                Button(action: {
                    tts.speak(stage.target, speed: .slow)
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: tts.isSpeaking ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                            .symbolEffect(.variableColor.iterative, isActive: tts.isSpeaking)
                        Text(tts.isSpeaking ? "Đang phát..." : "Nghe phát âm mẫu")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(tts.isSpeaking ? Color.App.textSecondary : Color.App.speaking)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(tts.isSpeaking ? Color.App.surface : Color.App.speaking.opacity(0.12))
                    )
                }
                .disabled(tts.isSpeaking)
                .padding(.top, 12)
                
            }
            .padding(.top, 32)
        )
    }
}

struct ChunkStageView: View {
    @ObservedObject var viewModel: SpeakingViewModel
    let lesson: Lesson
    @ObservedObject private var tts = TextToSpeechService.shared
    
    var body: some View {
        guard let stages = lesson.content.speakingStages, viewModel.currentStageIndex < stages.stage2Chunks.count else { return AnyView(EmptyView()) }
        let stage = stages.stage2Chunks[viewModel.currentStageIndex]
        
        return AnyView(
            VStack(spacing: 8) {
                Text("CHẶNG 2: CỤM TỪ")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                
                KaraokeTextView(words: viewModel.karaokeWords)
                    .padding(.top, 24)
                
                // Speaker button
                Button(action: {
                    tts.speak(stage.target, speed: .normal)
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: tts.isSpeaking ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                            .symbolEffect(.variableColor.iterative, isActive: tts.isSpeaking)
                        Text(tts.isSpeaking ? "Đang phát..." : "Nghe cụm từ mẫu")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(tts.isSpeaking ? Color.App.textSecondary : Color.App.speaking)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(tts.isSpeaking ? Color.App.surface : Color.App.speaking.opacity(0.12))
                    )
                }
                .disabled(tts.isSpeaking)
                .padding(.top, 8)
                
                // Hints for critical points
                if let criticals = stage.criticalPoints, !criticals.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Chú ý phát âm:")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color.App.speaking)
                        HStack {
                            ForEach(criticals, id: \.self) { pt in
                                Text(pt)
                                    .font(.system(size: 14, weight: .bold))
                                    .padding(.horizontal, 10).padding(.vertical, 4)
                                    .background(Color.App.speaking.opacity(0.1))
                                    .cornerRadius(6)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.App.surface)
                    .cornerRadius(12)
                    .padding(.top, 24)
                }
            }
            .padding(.top, 32)
        )
    }
}

struct SentenceStageView: View {
    @ObservedObject var viewModel: SpeakingViewModel
    let lesson: Lesson
    @ObservedObject private var tts = TextToSpeechService.shared
    
    var body: some View {
        guard let stages = lesson.content.speakingStages, viewModel.currentStageIndex < stages.stage3Sentences.count else { return AnyView(EmptyView()) }
        let stage = stages.stage3Sentences[viewModel.currentStageIndex]
        
        return AnyView(VStack(spacing: 8) {
            Text("CHẶNG 3: HOÀN THIỆN CÂU")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
            
            KaraokeTextView(words: viewModel.karaokeWords)
                .padding(.top, 24)
            
            // Speaker button
            Button(action: {
                tts.speak(stage.target, speed: .normal)
            }) {
                HStack(spacing: 8) {
                    Image(systemName: tts.isSpeaking ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                        .symbolEffect(.variableColor.iterative, isActive: tts.isSpeaking)
                    Text(tts.isSpeaking ? "Đang phát..." : "Nghe câu mẫu")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(tts.isSpeaking ? Color.App.textSecondary : Color.App.speaking)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(tts.isSpeaking ? Color.App.surface : Color.App.speaking.opacity(0.12))
                )
            }
            .disabled(tts.isSpeaking)
            .padding(.top, 8)
        }
        .padding(.top, 32)
        )
    }
}

struct MonologueStageView: View {
    @ObservedObject var viewModel: SpeakingViewModel
    let lesson: Lesson
    
    var body: some View {
        guard let stages = lesson.content.speakingStages else { return AnyView(EmptyView()) }
        let stage = stages.stage4Monologue
        
        return AnyView(
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Text("CHẶNG 4: ĐỘC THOẠI")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color.App.textSecondary)
                    Spacer()
                    Image(systemName: "timer")
                    Text("\(stage.timeLimitSec)s")
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color.App.grammar)
                
                Text(stage.prompt)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                
                Text("Dùng các từ khóa sau để ghi điểm:")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
                
                // Keyword Tracker Flow Layout Fake (Since SwiftUI native flow lacks till iOS 16, we use a lazy grid or simple VStack for mock)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                    ForEach(stage.targetKeywords, id: \.self) { kw in
                        let isHit = viewModel.keywordHits.contains(kw)
                        Text(kw)
                            .font(.system(size: 15, weight: .bold))
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(isHit ? Color.App.listening : Color.App.surface)
                            .foregroundColor(isHit ? .white : Color.App.textSecondary)
                            .cornerRadius(8)
                            .animation(.spring(), value: isHit)
                    }
                }
            }
            .padding(.top, 32)
        )
    }
}

// Custom Karaoke Text Builder
struct KaraokeTextView: View {
    let words: [WordAlignmentStatus]
    
    var body: some View {
        // Wrapping text in SwiftUI before iOS 16 is tricky without custom Layout. 
        // We will mock it with a basic wrapped HStack or string concatenation depending on the iOS target.
        // For standard iOS 15+ we can use a sequence of Texts added together `+`
        words.map { wordView(for: $0) }.reduce(Text(""), +)
            .lineSpacing(10)
            .multilineTextAlignment(.center)
    }
    
    private func wordView(for status: WordAlignmentStatus) -> Text {
        var t = Text(status.word + " ")
            .font(.system(size: 32, weight: .bold))
        
        switch status.status {
        case .pending:
            t = t.foregroundColor(Color.App.textSecondary.opacity(0.4))
        case .matched:
            t = t.foregroundColor(Color.App.speaking) // Neon blue/custom highlight
        case .missed:
            t = t.foregroundColor(Color.App.textSecondary.opacity(0.1)).strikethrough()
        case .wrong:
            t = t.foregroundColor(Color.App.grammar)
        }
        return t
    }
}

struct SpeakingCompleteView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "mic.badge.plus")
                .font(.system(size: 80))
                .foregroundColor(Color.App.speaking)
            
            Text("Hoàn thành!")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
            
            Text("Phiên tập nói ngày hôm nay đã kết thúc. Bạn đã vượt qua 4 chặng thử thách.")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                
            Spacer()
            
            Button(action: { dismiss() }) {
                Text("Trở về")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.App.speaking)
                    .cornerRadius(16)
                    .shadow(color: Color.App.speaking.opacity(0.3), radius: 10, x: 0, y: 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }
}
