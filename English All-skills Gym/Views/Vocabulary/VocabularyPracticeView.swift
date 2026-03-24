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

    var body: some View {
        ZStack {
            Color.Surface.base.ignoresSafeArea()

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
                    // Top nav bar + progress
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

                    // Content
                    if viewModel.isShowingFailContent {
                        failStateContent(task: task)
                    } else {
                        stepContent(task: task)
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

    // MARK: - Step routing

    @ViewBuilder
    private func stepContent(task: DrillTask) -> some View {
        if task.step == .recognition {
            VocabFlipCardStepView(
                task: task,
                onKnow: { viewModel.submitAnswer(isCorrect: true) },
                onDontKnow: { viewModel.submitAnswer(isCorrect: false) }
            )
        } else {
            VocabSpellingStepView(
                task: task,
                viewModel: viewModel,
                isFocused: $isInputFocused
            )
            .safeAreaInset(edge: .bottom) {
                VStack {
                    VocabPrimaryButton(
                        title: "Check",
                        icon: "done_all",
                        isEnabled: !viewModel.currentInput.isEmpty,
                        action: checkAnswer
                    )
                    .padding(.horizontal, Spacing.lg)
                    .padding(.bottom, Spacing.lg)
                }
                .background(Color.Surface.base)
            }
        }
    }

    // MARK: - Fail state

    @ViewBuilder
    private func failStateContent(task: DrillTask) -> some View {
        VStack {
            Spacer()
            FailStateView(
                task: task,
                input: viewModel.currentInput,
                onContinue: {
                    viewModel.acknowledgeFailAndContinue()
                    isInputFocused = false
                }
            )
        }
    }

    // MARK: - Helpers

    private func stepDisplayName(for step: DrillStep) -> String {
        switch step {
        case .recognition: return "Recognition"
        case .muscleMemory: return "Muscle Memory"
        case .dictation:    return "Dictation"
        case .context:      return "Context"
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

// MARK: - FailStateView

struct FailStateView: View {
    let task: DrillTask
    let input: String
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(Color.App.error)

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
            .foregroundStyle(Color.App.error)
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
        }
        .padding(.top, Spacing.xl)
        .background(Color.Surface.base.ignoresSafeArea())
    }
}

// MARK: - SessionCompleteView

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
