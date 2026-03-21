import SwiftUI
import SwiftData

struct VocabularyPracticeView: View {
    let lesson: Lesson
    let modelContext: ModelContext
    
    @StateObject private var viewModel: VocabularyViewModel
    @Environment(\.dismiss) private var dismiss
    
    @FocusState private var isInputFocused: Bool
    
    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        self.modelContext = modelContext
        _viewModel = StateObject(wrappedValue: VocabularyViewModel(lesson: lesson, modelContext: modelContext))
    }
    
    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()
            
            if viewModel.queue.isEmpty && !viewModel.isFinished {
                VStack(spacing: 16) {
                    ProgressView()
                    Text("Đang tải dữ liệu...")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                }
            } else if viewModel.isFinished {
                SessionCompleteView()
            } else if let task = viewModel.currentTask {
                VStack(spacing: 0) {
                    // Nav Bar
                    HStack {
                        Button(action: { dismiss() }) {
                            HStack(spacing: 4) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 16, weight: .bold))
                                Text("Thoát")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(Color.App.textSecondary)
                        }
                        
                        Spacer()
                        
                        Text("ÔN TẬP")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)
                            .tracking(1)
                        
                        Spacer()
                        
                        Text("\(viewModel.currentIndex + 1) / \(viewModel.queue.count)")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(Color.App.textSecondary)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                    
                    // Task Progress Tracker
                    GeometryReader { geo in
                        let progress = CGFloat(viewModel.currentIndex) / CGFloat(max(1, viewModel.queue.count))
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color(hex: "#E5E5EA"))
                                .frame(height: 6)
                                .cornerRadius(3)
                            
                            Rectangle()
                                .fill(Color.App.vocabulary)
                                .frame(width: max(0, min(geo.size.width * progress, geo.size.width)), height: 6)
                                .cornerRadius(3)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: progress)
                        }
                    }
                    .frame(height: 6)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                    
                    // Main Content Area
                    if viewModel.isShowingFailContent {
                        FailStateView(task: task, input: viewModel.currentInput, onContinue: {
                            viewModel.acknowledgeFailAndContinue()
                            isInputFocused = false
                        })
                    } else {
                        ScrollView {
                            VStack(spacing: 0) {
                                switch task.step {
                                case .recognition:
                                    RecognitionStepView(task: task, viewModel: viewModel)
                                case .muscleMemory:
                                    MuscleMemoryStepView(task: task, viewModel: viewModel, isFocused: $isInputFocused)
                                case .dictation:
                                    DictationStepView(task: task, viewModel: viewModel, isFocused: $isInputFocused)
                                case .context:
                                    ContextStepView(task: task, viewModel: viewModel, isFocused: $isInputFocused)
                                }
                            }
                            .padding(.horizontal, 24)
                        }
                        
                        Spacer()
                        
                        // Check Button
                        if task.step != .recognition {
                            Button(action: checkAnswer) {
                                Text("Kiểm tra")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 18)
                                    .background(Color.App.vocabulary)
                                    .cornerRadius(16)
                                    .shadow(color: Color.App.vocabulary.opacity(0.3), radius: 10, x: 0, y: 4)
                            }
                            .padding(.horizontal, 24)
                            .padding(.bottom, 24)
                        }
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar) // Hide Bottom Bar on Push
        .onAppear {
            if viewModel.queue.isEmpty {
                viewModel.generateQueue()
            }
        }
    }
    
    private func checkAnswer() {
        guard let task = viewModel.currentTask else { return }
        let target = task.word.word.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let input = viewModel.currentInput.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        let isCorrect = (target == input)
        viewModel.submitAnswer(isCorrect: isCorrect)
        if !isCorrect {
            isInputFocused = false // dismiss kb on fail
        }
    }
}

// MARK: - Step Views

struct RecognitionStepView: View {
    let task: DrillTask
    @ObservedObject var viewModel: VocabularyViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            StepBadge(title: "Bước 1: Nhận diện")
            
            Text(task.word.word)
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
                .padding(.bottom, 8)
            
            Text(task.word.ipa)
                .font(.system(size: 16, design: .monospaced))
                .foregroundColor(Color.App.textSecondary)
                .padding(.bottom, 48)
            
            VStack(spacing: 12) {
                // Static options for deterministic rendering in mock
                let opts = [task.word.meaning, "độc đáo, hiếm có", "cổ xưa, lỗi thời", "phức tạp, khó hiểu"].shuffled()
                ForEach(opts, id: \.self) { option in
                    Button(action: {
                        viewModel.submitAnswer(isCorrect: option == task.word.meaning)
                    }) {
                        Text(option)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.App.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 18)
                            .background(Color.App.surface)
                            .cornerRadius(16)
                            .shadow(color: Color.black.opacity(0.02), radius: 8, x: 0, y: 4)
                    }
                }
            }
        }
    }
}

struct MuscleMemoryStepView: View {
    let task: DrillTask
    @ObservedObject var viewModel: VocabularyViewModel
    var isFocused: FocusState<Bool>.Binding
    
    var body: some View {
        VStack(spacing: 0) {
            StepBadge(title: "Bước 2: Gõ từ vựng")
            
            Text(task.word.meaning)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.bottom, 12)
            
            Text("Hãy gõ từ tiếng Anh tương ứng")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
                .padding(.bottom, 40)
            
            TextField("", text: $viewModel.currentInput)
                .placeholder(when: viewModel.currentInput.isEmpty) {
                    Text("Nhập từ...").foregroundColor(Color.App.textSecondary.opacity(0.5))
                }
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color.App.vocabulary)
                .multilineTextAlignment(.center)
                .padding(20)
                .background(Color.App.surface)
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "#E5E5EA"), lineWidth: 1))
                .focused(isFocused)
                .onAppear {
                    isFocused.wrappedValue = true
                }
        }
    }
}

struct DictationStepView: View {
    let task: DrillTask
    @ObservedObject var viewModel: VocabularyViewModel
    var isFocused: FocusState<Bool>.Binding
    
    var body: some View {
        VStack(spacing: 0) {
            StepBadge(title: "Bước 3: Nghe chép chính tả")
            
            Spacer().frame(height: 20)
            
            Button(action: {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
                viewModel.playAudio(word: task.word.word)
            }) {
                ZStack {
                    Circle()
                        .fill(Color.App.vocabulary.opacity(0.1))
                        .frame(width: 100, height: 100)
                    
                    Circle()
                        .fill(Color.App.vocabulary)
                        .frame(width: 72, height: 72)
                        .shadow(color: Color.App.vocabulary.opacity(0.3), radius: 10, x: 0, y: 6)
                    
                    Image(systemName: "speaker.wave.3.fill")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .padding(.bottom, 24)
            .onAppear {
                viewModel.playAudio(word: task.word.word)
            }
            
            Text("Chạm để nghe")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
                .padding(.bottom, 40)
            
            TextField("", text: $viewModel.currentInput)
                .placeholder(when: viewModel.currentInput.isEmpty) {
                    Text("Bạn nghe được từ gì?").foregroundColor(Color.App.textSecondary.opacity(0.5))
                }
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color.App.vocabulary)
                .multilineTextAlignment(.center)
                .padding(20)
                .background(Color.App.surface)
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "#E5E5EA"), lineWidth: 1))
                .focused(isFocused)
                .onAppear {
                    isFocused.wrappedValue = true
                }
        }
    }
}

struct ContextStepView: View {
    let task: DrillTask
    @ObservedObject var viewModel: VocabularyViewModel
    var isFocused: FocusState<Bool>.Binding
    
    var body: some View {
        VStack(spacing: 0) {
            StepBadge(title: "Bước 4: Ngữ cảnh")
            
            let sentence = task.word.exampleSentence ?? ""
            let blanked = viewModel.getContextBlankedSentence(sentence: sentence, targetWord: task.word.word)
            
            // Sentence highlighting
            Text(blanked.replacingOccurrences(of: "___", with: "______"))
                .font(.system(size: 20, weight: .medium))
                .lineSpacing(8)
                .foregroundColor(Color.App.textPrimary)
                .padding(24)
                .background(Color.App.surface)
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "#E5E5EA"), lineWidth: 1))
                .padding(.bottom, 32)
            
            TextField("", text: $viewModel.currentInput)
                .placeholder(when: viewModel.currentInput.isEmpty) {
                    Text("Điền vào chỗ trống").foregroundColor(Color.App.textSecondary.opacity(0.5))
                }
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color.App.vocabulary)
                .multilineTextAlignment(.center)
                .padding(20)
                .background(Color.App.surface)
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "#E5E5EA"), lineWidth: 1))
                .focused(isFocused)
                .onAppear {
                    isFocused.wrappedValue = true
                }
                
            Text("Gợi ý: \(task.word.meaning)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
                .padding(.top, 16)
        }
    }
}

struct StepBadge: View {
    let title: String
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .textCase(.uppercase)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.App.vocabulary.opacity(0.1))
                .foregroundColor(Color.App.vocabulary)
                .cornerRadius(8)
            Spacer()
        }
        .padding(.bottom, 24)
    }
}

struct FailStateView: View {
    let task: DrillTask
    let input: String
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(Color.App.accentRed)
            
            Text("Chưa chính xác")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
            
            VStack(spacing: 8) {
                Text("Đáp án đúng là:")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
                Text(task.word.word)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                Text(task.word.meaning)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(.vertical, 24)
            .padding(.horizontal, 40)
            .background(Color.App.surface)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
            
            Spacer()
            
            Button(action: onContinue) {
                Text("Đã hiểu")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.App.accentRed)
                    .cornerRadius(16)
                    .shadow(color: Color.App.accentRed.opacity(0.3), radius: 10, x: 0, y: 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(Color.App.background.ignoresSafeArea())
    }
}

struct SessionCompleteView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 80))
                .foregroundColor(Color.App.vocabulary)
            
            Text("Hoàn thành!")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
            
            Text("Bạn đã hoàn thành phiên ôn tập từ vựng hôm nay.")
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
                    .background(Color.App.vocabulary)
                    .cornerRadius(16)
                    .shadow(color: Color.App.vocabulary.opacity(0.3), radius: 10, x: 0, y: 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(Color.App.background.ignoresSafeArea())
    }
}

// Helper extension for Placeholder text in SwiftUI since iOS 13 lacked it standard for textfields
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .center,
        @ViewBuilder placeholder: () -> Content) -> some View {
        
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}
