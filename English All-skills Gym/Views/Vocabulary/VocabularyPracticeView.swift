import SwiftUI
import SwiftData

struct VocabularyPracticeView: View {
    let lesson: Lesson
    let modelContext: ModelContext

    @State private var viewModel: VocabularyViewModel
    @Environment(\.dismiss) private var dismiss

    @FocusState private var isInputFocused: Bool

    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        self.modelContext = modelContext
        _viewModel = State(initialValue: VocabularyViewModel(lesson: lesson, modelContext: modelContext))
    }

    // MARK: - Step 1: Helper function
    private func stepDisplayName(for step: DrillStep) -> String {
        switch step {
        case .recognition: return "Recognition"
        case .muscleMemory: return "Muscle Memory"
        case .dictation:    return "Dictation"
        case .context:      return "Context"
        }
    }

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            if viewModel.queue.isEmpty && !viewModel.isFinished {
                VStack(spacing: 16) {
                    ProgressView()
                    Text("Đang tải dữ liệu...")
                        .font(.bodyMD)
                        .foregroundColor(Color.App.textSecondary)
                }
            } else if viewModel.isFinished {
                SessionCompleteView()
            } else if let task = viewModel.currentTask {
                VStack(spacing: 0) {
                    // MARK: - Step 2: VocabNavBar + VocabStepProgress
                    VocabNavBar(
                        title: "Vocabulary",
                        showBackButton: true,
                        onBack: { dismiss() }
                    )

                    VocabStepProgress(
                        currentStep: viewModel.currentIndex + 1,
                        totalSteps: viewModel.queue.count,
                        stepName: stepDisplayName(for: task.step)
                    )
                    .padding(.top, Spacing.sm)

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
                            .padding(.horizontal, Spacing.lg)
                        }

                        Spacer()

                        // Check Button
                        if task.step != .recognition {
                            VocabPrimaryButton(title: "Kiểm tra") {
                                checkAnswer()
                            }
                            .padding(.horizontal, Spacing.lg)
                            .padding(.bottom, Spacing.lg)
                        }
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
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
            isInputFocused = false
        }
    }
}

// MARK: - Step 3: RecognitionStepView

struct RecognitionStepView: View {
    let task: DrillTask
    let viewModel: VocabularyViewModel

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // Part-of-speech pill
            Text("Word")
                .font(.labelSM)
                .foregroundColor(Color.App.vocabulary)
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, Spacing.xxs)
                .background(Color.App.vocabulary.opacity(0.15))
                .clipShape(Capsule())

            Text(task.word.word)
                .font(.headlineLG)
                .foregroundColor(Color.App.textPrimary)

            Text(task.word.ipa)
                .font(.system(size: 16, design: .monospaced))
                .foregroundColor(Color.App.textSecondary)

            // Hint
            HStack(spacing: Spacing.xs) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14, weight: .semibold))
                Text(task.word.meaning)
                    .font(.bodySM)
                    .italic()
            }
            .foregroundColor(Color.App.textSecondary)

            // Answer buttons
            VStack(spacing: Spacing.sm) {
                let options = [task.word.meaning, "độc đáo, hiếm có", "cổ xưa, lỗi thời", "phức tạp, khó hiểu"].shuffled()
                ForEach(options, id: \.self) { option in
                    Button {
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.impactOccurred()
                        viewModel.submitAnswer(isCorrect: option == task.word.meaning)
                    } label: {
                        Text(option)
                            .font(.bodyMD)
                            .fontWeight(.semibold)
                            .foregroundColor(Color.App.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(Spacing.md)
                            .background(Color.Surface.card)
                            .cornerRadius(CornerRadius.lg)
                            .shadow(
                                color: AppShadow.small.color,
                                radius: AppShadow.small.radius,
                                x: AppShadow.small.x,
                                y: AppShadow.small.y
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.top, Spacing.xl)
    }
}

// MARK: - Step 4: MuscleMemoryStepView

struct MuscleMemoryStepView: View {
    let task: DrillTask
    @Bindable var viewModel: VocabularyViewModel
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Text(task.word.meaning)
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)
                .multilineTextAlignment(.center)

            VocabGlassInput(
                text: $viewModel.currentInput,
                placeholder: "Nhập từ...",
                isFocused: isFocused
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .onAppear { isFocused.wrappedValue = true }
        }
        .padding(.top, Spacing.xl)
    }
}

// MARK: - Step 5: DictationStepView

struct DictationStepView: View {
    let task: DrillTask
    @Bindable var viewModel: VocabularyViewModel
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // Speaker button
            Button {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
                viewModel.playAudio(word: task.word.word)
            } label: {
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
            .buttonStyle(.plain)
            .onAppear { viewModel.playAudio(word: task.word.word) }

            Text("Chạm để nghe")
                .font(.labelMD)
                .foregroundColor(Color.App.textSecondary)

            VocabGlassInput(
                text: $viewModel.currentInput,
                placeholder: "Bạn nghe được từ gì?",
                isFocused: isFocused
            )
            .keyboardType(.asciiCapable)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .onAppear { isFocused.wrappedValue = true }
        }
        .padding(.top, Spacing.xl)
    }
}

// MARK: - Step 6: VocabContextCard + ContextStepView

struct VocabContextCard: View {
    let sentence: String

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Text(sentence)
                .font(.titleLG)
                .foregroundColor(Color.App.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "format_quote")
                .font(.system(size: 64, weight: .bold))
                .foregroundColor(Color.App.textSecondary.opacity(0.1))
                .offset(x: 8, y: -8)
        }
        .padding(Spacing.lg)
        .background(Color.Surface.containerLow)
        .cornerRadius(CornerRadius.xl)
    }
}

struct ContextStepView: View {
    let task: DrillTask
    @Bindable var viewModel: VocabularyViewModel
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        VStack(spacing: Spacing.lg) {
            let blanked = viewModel.getContextBlankedSentence(
                sentence: task.word.exampleSentence ?? "",
                targetWord: task.word.word
            )

            VocabContextCard(sentence: blanked.replacingOccurrences(of: "___", with: "______"))

            VocabGlassInput(
                text: $viewModel.currentInput,
                placeholder: "Điền vào chỗ trống",
                isFocused: isFocused
            )

            Text("Gợi ý: \(task.word.meaning)")
                .font(.bodySM)
                .foregroundColor(Color.App.textSecondary)
        }
        .padding(.top, Spacing.xl)
    }
}

// MARK: - Step 7: FailStateView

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
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)

            VStack(spacing: 8) {
                Text("Đáp án đúng là:")
                    .font(.bodySM)
                    .foregroundColor(Color.App.textSecondary)
                Text(task.word.word)
                    .font(.headlineLG)
                    .foregroundColor(Color.App.textPrimary)
                Text(task.word.meaning)
                    .font(.bodyMD)
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(Color.Surface.containerLow)
            .cornerRadius(CornerRadius.xl)

            Spacer()

            VocabPrimaryButton(title: "Đã hiểu") {
                onContinue()
            }
            .foregroundStyle(Color.App.accentRed)
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.Surface.base.ignoresSafeArea())
    }
}

// MARK: - Step 8: SessionCompleteView

struct SessionCompleteView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 80))
                .foregroundColor(Color.App.vocabulary)

            Text("Hoàn thành!")
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)

            Text("Bạn đã hoàn thành phiên ôn tập từ vựng hôm nay.")
                .font(.bodyMD)
                .foregroundColor(Color.App.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()

            VocabPrimaryButton(title: "Trở về") {
                dismiss()
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.Surface.base.ignoresSafeArea())
    }
}
