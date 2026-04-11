// English All-skills Gym/Views/Vocabulary/MeaningReviewView.swift

import SwiftUI
import SwiftData

struct MeaningReviewView: View {
    let lesson: Lesson
    let modelContext: ModelContext

    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: MeaningReviewViewModel

    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        self.modelContext = modelContext
        _viewModel = State(initialValue: MeaningReviewViewModel(lesson: lesson, modelContext: modelContext))
    }

    var body: some View {
        ZStack {
            Color.Surface.base.ignoresSafeArea()

            if viewModel.isFinished {
                completionView
            } else if let task = viewModel.currentTask {
                VStack(spacing: 0) {
                    // Header with close button + progress
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color.App.textSecondary)
                                .frame(width: 32, height: 32)
                                .background(Color.Surface.containerLow)
                                .clipShape(Circle())
                        }

                        Spacer()

                        Text("\(viewModel.currentIndex + 1) \(LocalizationManager.shared.t("vocab.of")) \(viewModel.totalCount)")
                            .font(.labelMD)
                            .foregroundColor(Color.App.textSecondary)
                    }
                    .padding(.horizontal, Spacing.lg)

                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.Surface.containerHigh)
                                .frame(height: 6)

                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.App.vocabulary)
                                .frame(width: geo.size.width * viewModel.progress, height: 6)
                                .animation(.spring(response: 0.4), value: viewModel.progress)
                        }
                    }
                    .frame(height: 6)
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.sm)

                    // Card
                    MeaningReviewStepView(
                        task: task,
                        onKnow: { viewModel.submit(isCorrect: true) },
                        onDontKnow: { viewModel.submit(isCorrect: false) }
                    )

                    Spacer()
                }
            } else {
                emptyState
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .onAppear { ScreenLogger.log("MeaningReviewView", details: lesson.title) }
    }

    private var completionView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 80))
                .foregroundColor(Color.App.vocabulary)

            Text(LocalizationManager.shared.t("vocab.complete"))
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)

            (Text(LocalizationManager.shared.t("vocab.completedCount")) + Text(" \(viewModel.totalCount) ") + Text(LocalizationManager.shared.t("vocab.words")))
                .font(.bodyMD)
                .foregroundColor(Color.App.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()

            VocabPrimaryButton(title: LocalizationManager.shared.t("vocab.returnBtn")) {
                dismiss()
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "book.closed.fill")
                .font(.system(size: 64))
                .foregroundColor(Color.App.vocabulary)

            Text(LocalizationManager.shared.t("vocab.noWords"))
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)

            Text(LocalizationManager.shared.t("vocab.addNewWords"))
                .font(.bodyMD)
                .foregroundColor(Color.App.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()

            VocabPrimaryButton(title: LocalizationManager.shared.t("vocab.returnBtn")) {
                dismiss()
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
        }
    }
}

// MARK: - MeaningReviewViewModel

@Observable @MainActor
final class MeaningReviewViewModel {
    var queue: [DrillTask] = []
    var currentIndex: Int = 0
    var isFinished: Bool = false
    var isAutoAdvancing: Bool = false

    private let lesson: Lesson
    private let modelContext: ModelContext

    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        self.modelContext = modelContext
        generateQueue()
    }

    var currentTask: DrillTask? {
        guard currentIndex < queue.count else { return nil }
        return queue[currentIndex]
    }

    var totalCount: Int { queue.count }

    var progress: CGFloat {
        guard totalCount > 0 else { return 0 }
        return CGFloat(currentIndex + 1) / CGFloat(totalCount)
    }

    private func generateQueue() {
        let profile = ProgressTrackingService.shared.getOrCreateUserProfile(modelContext: modelContext)
        let newWordsLimit = profile.dailyNewWordsLimit
        guard let allWords = lesson.content.vocabulary else { return }

        let dueWords = fetchDueWords()
        let newWordsList = fetchNewWords(allWords: allWords, limit: newWordsLimit)
        let wordsForSession = (dueWords + newWordsList).shuffled()

        queue = wordsForSession.map { word in
            DrillTask(word: word, step: .meaningReview)
        }
    }

    func submit(isCorrect: Bool) {
        guard !isAutoAdvancing else { return }
        guard let task = currentTask else { return }

        isAutoAdvancing = true

        let srs = VocabSRSService.shared
        let state = srs.getOrCreateState(wordId: task.word.id, lessonId: lesson.id, modelContext: modelContext)
        srs.updateState(state, isCorrect: isCorrect)

        let profile = ProgressTrackingService.shared.getOrCreateUserProfile(modelContext: modelContext)
        if isCorrect && state.successfulReps >= profile.masteryThreshold {
            profile.totalWordsLearned += 1
        }
        srs.finalizeState(state, masteryThreshold: profile.masteryThreshold)

        // Auto-advance after 500ms
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.advance()
            self?.isAutoAdvancing = false
        }
    }

    private func advance() {
        if currentIndex < queue.count - 1 {
            withAnimation(.spring()) {
                currentIndex += 1
            }
        } else {
            withAnimation(.easeInOut) {
                isFinished = true
            }
        }
    }

    private func fetchDueWords() -> [VocabularyItem] {
        let now = Date()
        let descriptor = FetchDescriptor<FlashcardState>(
            predicate: #Predicate { $0.repetition > 0 && $0.nextReviewDate <= now }
        )
        let dueStates = (try? modelContext.fetch(descriptor)) ?? []
        let dueIds = Set(dueStates.filter { $0.status != "mastered" }.map { $0.wordId })
        return lesson.content.vocabulary?.filter { dueIds.contains($0.id) } ?? []
    }

    private func fetchNewWords(allWords: [VocabularyItem], limit: Int) -> [VocabularyItem] {
        let descriptor = FetchDescriptor<FlashcardState>()
        let allStates = (try? modelContext.fetch(descriptor)) ?? []
        let knownIds = Set(allStates.map { $0.wordId })
        let newWords = allWords.filter { !knownIds.contains($0.id) }
        return Array(newWords.prefix(limit))
    }
}
