import SwiftUI
import SwiftData

struct VocabularyPracticeView: View {
    let lesson: Lesson
    let modelContext: ModelContext

    @State private var viewModel: VocabularyViewModel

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
                    Text(LocalizationManager.shared.t("vocab.loading"))
                        .font(.bodyMD)
                        .foregroundColor(Color.App.textSecondary)
                }
            } else if viewModel.isFinished {
                SessionCompleteView()
            } else if let task = viewModel.currentTask {
                VStack(spacing: 0) {
                    VocabStepProgress(
                        currentStep: viewModel.currentIndex + 1,
                        totalSteps: viewModel.queue.count,
                        stepName: stepDisplayName(for: task.step)
                    )

                    // Content
                    if viewModel.isShowingFailContent {
                        failStateContent(task: task)
                    } else {
                        stepContent(task: task)
                    }
                }
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            ScreenLogger.log("VocabularyPracticeView", details: lesson.title)
            if viewModel.queue.isEmpty {
                viewModel.generateQueue()
            }
        }
    }

    // MARK: - Step routing

    @ViewBuilder
    private func stepContent(task: DrillTask) -> some View {
        if task.step == .meaningReview {
            MeaningReviewStepView(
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
                        title: LocalizationManager.shared.t("vocab.check"),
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
        case .meaningReview: return LocalizationManager.shared.t("vocab.meaningReview")
        case .muscleMemory: return LocalizationManager.shared.t("vocab.muscleMemory")
        case .dictation:    return LocalizationManager.shared.t("vocab.dictation")
        case .context:      return LocalizationManager.shared.t("vocab.context")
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

            Text(LocalizationManager.shared.t("vocab.notAccurate"))
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)

            VStack(spacing: 8) {
                Text(LocalizationManager.shared.t("vocab.correctAnswer"))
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

            VocabPrimaryButton(title: LocalizationManager.shared.t("vocab.gotIt")) {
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

            Text(LocalizationManager.shared.t("vocab.complete"))
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)

            Text(LocalizationManager.shared.t("vocab.sessionComplete"))
                .font(.bodyMD)
                .foregroundColor(Color.App.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()

            VocabPrimaryButton(title: LocalizationManager.shared.t("vocab.returnBtn")) {
                dismiss()
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.Surface.base.ignoresSafeArea())
    }
}
