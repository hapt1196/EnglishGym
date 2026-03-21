import SwiftUI
import SwiftData
import Combine

enum GrammarWorkoutStep: Int, CaseIterable {
    case theory = 0
    case errorCorrection = 1
    case sentenceBuilding = 2
    case transformation = 3
    case result = 4
}

/// Quản lý toàn bộ luồng Workout 4 bước cho 1 Grammar Topic.
@MainActor
class GrammarTopicViewModel: ObservableObject {
    let topic: GrammarTopic
    let deck: GrammarDeck
    private let modelContext: ModelContext
    private let progressService = ProgressTrackingService.shared

    // MARK: - Step tracking
    @Published var currentStep: GrammarWorkoutStep = .theory

    // MARK: - Step 1: Error Correction
    @Published var ecIndex: Int = 0
    @Published var ecTappedIndex: Int? = nil
    @Published var ecTypedReplacement: String = ""
    @Published var ecShowResult: Bool = false
    @Published var ecLastCorrect: Bool = false
    @Published var ecCorrectCount: Int = 0

    // MARK: - Step 3: Transformation
    @Published var trIndex: Int = 0
    @Published var trInput: String = ""
    @Published var trShowResult: Bool = false
    @Published var trLastCorrect: Bool = false
    @Published var trCorrectCount: Int = 0

    // MARK: - Session score
    @Published var stepScores: [Int] = [0, 0, 0, 0]
    
    // Session tracking
    private var sessionStartTime: Date = Date()
    private var totalQuestions: Int = 0
    private var correctAnswers: Int = 0

    init(topic: GrammarTopic, deck: GrammarDeck, modelContext: ModelContext) {
        self.topic = topic
        self.deck = deck
        self.modelContext = modelContext
        self.sessionStartTime = Date()
    }

    // MARK: - Step 0: Theory done
    func completeTheory() {
        stepScores[0] = 10
        withAnimation(.easeInOut(duration: 0.35)) {
            currentStep = .errorCorrection
        }
    }

    // MARK: - Step 1: Error Correction

    var currentEC: ErrorCorrectionExercise? {
        guard ecIndex < topic.exercises.errorCorrections.count else { return nil }
        return topic.exercises.errorCorrections[ecIndex]
    }

    func submitErrorCorrection() {
        guard let ex = currentEC else { return }
        let correct = GrammarScorer.checkErrorCorrection(
            tappedWordIndex: ecTappedIndex ?? -1,
            typedReplacement: ecTypedReplacement,
            exercise: ex
        )
        ecLastCorrect = correct
        if correct { ecCorrectCount += 1 }
        ecShowResult = true
        
        // Track
        totalQuestions += 1
        if correct { correctAnswers += 1 }
        progressService.logReviewEvent(
            modelContext: modelContext,
            skillName: "Grammar",
            lessonId: topic.id,
            itemId: ex.id,
            stepType: "errorCorrection",
            isCorrect: correct,
            userAnswer: ecTypedReplacement,
            correctAnswer: ex.correctWord
        )
    }

    func nextErrorCorrection() {
        ecShowResult = false
        ecTappedIndex = nil
        ecTypedReplacement = ""
        if ecIndex < topic.exercises.errorCorrections.count - 1 {
            ecIndex += 1
        } else {
            let total = topic.exercises.errorCorrections.count
            stepScores[1] = GrammarScorer.calculateStepScores(
                theoryCompleted: true,
                ecCorrect: ecCorrectCount, ecTotal: total,
                sbCorrect: 0, sbTotal: 1,
                trCorrect: 0, trTotal: 1
            )[1]
            withAnimation(.easeInOut(duration: 0.35)) {
                currentStep = .sentenceBuilding
            }
        }
    }

    // MARK: - Step 2: Sentence Building (score set by SentenceBuildViewModel callback)

    func completeSentenceBuilding(correct: Int, total: Int) {
        stepScores[2] = total > 0 ? Int(Double(correct) / Double(total) * 30) : 0
        withAnimation(.easeInOut(duration: 0.35)) {
            currentStep = .transformation
        }
    }

    // MARK: - Step 3: Transformation

    var currentTR: TransformationExercise? {
        guard trIndex < topic.exercises.transformations.count else { return nil }
        return topic.exercises.transformations[trIndex]
    }

    func submitTransformation() {
        guard let ex = currentTR else { return }
        let correct = GrammarScorer.checkTransformation(input: trInput, exercise: ex)
        trLastCorrect = correct
        if correct { trCorrectCount += 1 }
        trShowResult = true
        
        // Track
        totalQuestions += 1
        if correct { correctAnswers += 1 }
        progressService.logReviewEvent(
            modelContext: modelContext,
            skillName: "Grammar",
            lessonId: topic.id,
            itemId: ex.id,
            stepType: "transformation",
            isCorrect: correct,
            userAnswer: trInput,
            correctAnswer: ex.acceptedAnswers.first ?? ""
        )
    }

    func nextTransformation() {
        trShowResult = false
        trInput = ""
        if trIndex < topic.exercises.transformations.count - 1 {
            trIndex += 1
        } else {
            let total = topic.exercises.transformations.count
            stepScores[3] = GrammarScorer.calculateStepScores(
                theoryCompleted: true,
                ecCorrect: 0, ecTotal: 1,
                sbCorrect: 0, sbTotal: 1,
                trCorrect: trCorrectCount, trTotal: total
            )[3]
            saveProgress()
            withAnimation(.easeInOut(duration: 0.35)) {
                currentStep = .result
            }
        }
    }

    // MARK: - Persistence

    private func saveProgress() {
        let targetTopicId = topic.id
        let descriptor = FetchDescriptor<GrammarTopicProgress>(
            predicate: #Predicate { $0.topicId == targetTopicId }
        )
        let existing = try? modelContext.fetch(descriptor)
        let progress: GrammarTopicProgress
        if let found = existing?.first {
            progress = found
        } else {
            progress = GrammarTopicProgress(topicId: topic.id, deckId: deck.id)
            modelContext.insert(progress)
        }
        progress.record(stepScores: stepScores)
        try? modelContext.save()
        
        // Ghi SkillRecord + DailyLog + UserProfile
        let timeSpent = Int(Date().timeIntervalSince(sessionStartTime))
        progressService.completeSession(
            modelContext: modelContext,
            skillName: "Grammar",
            lessonId: topic.id,
            score: Double(totalScore),
            timeSpentInSeconds: timeSpent,
            totalQuestions: totalQuestions,
            correctAnswers: correctAnswers
        )
    }

    var totalScore: Int { stepScores.reduce(0, +) }
}
