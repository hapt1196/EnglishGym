import SwiftUI
import SwiftData
import Combine
import NaturalLanguage

/// State enum thay thế boolean flags
enum SessionPhase: Equatable {
    case question
    case fail
    case complete
}

enum DrillStep: String {
    case recognition
    case muscleMemory
    case dictation
    case context
}

struct DrillTask: Identifiable {
    let id = UUID()
    let word: VocabularyItem
    let step: DrillStep
}

struct DailyWordSessionResult {
    var hasFailedAnyStep = false
    var stepsCompleted = 0
    var totalSteps = 0
    var correctSteps = 0
}

@Observable @MainActor
final class VocabularyViewModel {

    // MARK: - State

    var currentIndex: Int = 0
    var phase: SessionPhase = .question
    var queue: [DrillTask] = []
    var currentInput: String = ""

    var sessionResults: [String: DailyWordSessionResult] = [:]

    // Computed properties for backward compat with views
    var isFinished: Bool { phase == .complete }
    var isShowingFailContent: Bool { phase == .fail }

    private let modelContext: ModelContext
    private let lesson: Lesson
    private let progressService: ProgressTrackingService

    // MARK: - Timing

    private var sessionStartTime: Date = Date()
    private var stepStartTime: Date = Date()

    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        self.modelContext = modelContext
        self.progressService = ProgressTrackingService.shared
    }

    var currentTask: DrillTask? {
        guard currentIndex < queue.count else { return nil }
        return queue[currentIndex]
    }

    func generateQueue() {
        let profile = progressService.getOrCreateUserProfile(modelContext: modelContext)
        let newWordsLimit = profile.dailyNewWordsLimit
        guard let allWords = lesson.content.vocabulary else { return }

        let dueWords = fetchDueWords()
        let newWordsList = fetchNewWords(allWords: allWords, limit: newWordsLimit)

        let wordsForSession = (dueWords + newWordsList).shuffled()

        var allTasks: [DrillTask] = []
        for word in wordsForSession {
            sessionResults[word.id] = DailyWordSessionResult()

            allTasks.append(DrillTask(word: word, step: .recognition))
            allTasks.append(DrillTask(word: word, step: .muscleMemory))
            allTasks.append(DrillTask(word: word, step: .dictation))
            if word.exampleSentence != nil {
                allTasks.append(DrillTask(word: word, step: .context))
            }
        }

        queue = allTasks
        currentIndex = 0
        phase = .question
        currentInput = ""
        sessionStartTime = Date()
        stepStartTime = Date()
    }

    // MARK: - Core Action

    func submitAnswer(isCorrect: Bool, userAnswer: String = "", correctAnswer: String = "") {
        guard let task = currentTask else { return }

        let responseTimeMs = Int(Date().timeIntervalSince(stepStartTime) * 1000)

        progressService.logReviewEvent(
            modelContext: modelContext,
            skillName: "Vocabulary",
            lessonId: lesson.id,
            itemId: task.word.id,
            stepType: task.step.rawValue,
            isCorrect: isCorrect,
            userAnswer: userAnswer,
            correctAnswer: correctAnswer,
            responseTimeMs: responseTimeMs
        )

        sessionResults[task.word.id]?.totalSteps += 1

        if isCorrect {
            sessionResults[task.word.id]?.stepsCompleted += 1
            sessionResults[task.word.id]?.correctSteps += 1
            moveToNextTask()
        } else {
            sessionResults[task.word.id]?.hasFailedAnyStep = true
            withAnimation(.spring()) {
                phase = .fail
            }
        }
    }

    func acknowledgeFailAndContinue() {
        phase = .question
        moveToNextTask()
    }

    private func moveToNextTask() {
        currentInput = ""
        stepStartTime = Date()

        if currentIndex < queue.count - 1 {
            withAnimation(.spring()) {
                currentIndex += 1
            }
        } else {
            finishSession()
        }
    }

    private func finishSession() {
        let timeSpent = Int(Date().timeIntervalSince(sessionStartTime))

        var totalQuestions = 0
        var correctAnswers = 0

        for (wordId, result) in sessionResults {
            totalQuestions += result.totalSteps
            correctAnswers += result.correctSteps
            updateFlashcardState(for: wordId, passed: !result.hasFailedAnyStep)
        }

        let score = totalQuestions > 0
            ? (Double(correctAnswers) / Double(totalQuestions)) * 100.0
            : 0.0

        progressService.completeSession(
            modelContext: modelContext,
            skillName: "Vocabulary",
            lessonId: lesson.id,
            score: score,
            timeSpentInSeconds: timeSpent,
            totalQuestions: totalQuestions,
            correctAnswers: correctAnswers
        )

        withAnimation(.easeInOut) {
            phase = .complete
        }
    }

    private func updateFlashcardState(for wordId: String, passed: Bool) {
        let descriptor = FetchDescriptor<FlashcardState>(predicate: #Predicate { $0.wordId == wordId })
        let states = try? modelContext.fetch(descriptor)

        let state: FlashcardState
        if let existing = states?.first {
            state = existing
        } else {
            state = FlashcardState(wordId: wordId, deckId: lesson.id)
            state.firstLearnedDate = Date()
            modelContext.insert(state)
        }

        state.totalReviews += 1
        state.lastReviewDate = Date()
        if passed { state.totalCorrect += 1 }

        let profile = progressService.getOrCreateUserProfile(modelContext: modelContext)
        let threshold = profile.masteryThreshold

        if passed {
            state.successfulReps += 1

            if state.repetition == 0 {
                state.interval = 1
            } else if state.repetition == 1 {
                state.interval = 3
            } else {
                state.interval = Int(Double(state.interval) * state.easeFactor)
            }
            state.easeFactor = min(2.5, state.easeFactor + 0.15)
            state.repetition += 1

            if state.successfulReps >= threshold {
                profile.totalWordsLearned += 1
            }
        } else {
            state.successfulReps = 0
            state.interval = 1
            state.easeFactor = max(1.3, state.easeFactor - 0.20)
        }

        state.updateStatus(masteryThreshold: threshold)
        state.nextReviewDate = Calendar.current.date(byAdding: .day, value: state.interval, to: Date()) ?? Date()
    }

    // MARK: - Helpers

    private func fetchDueWords() -> [VocabularyItem] {
        let now = Date()
        let descriptor = FetchDescriptor<FlashcardState>(
            predicate: #Predicate { $0.repetition > 0 && $0.nextReviewDate <= now }
        )
        let dueStates = (try? modelContext.fetch(descriptor)) ?? []
        let dueStateIds = Set(dueStates.filter { $0.status != "mastered" }.map { $0.wordId })
        return lesson.content.vocabulary?.filter { dueStateIds.contains($0.id) } ?? []
    }

    private func fetchNewWords(allWords: [VocabularyItem], limit: Int) -> [VocabularyItem] {
        let descriptor = FetchDescriptor<FlashcardState>()
        let allStates = (try? modelContext.fetch(descriptor)) ?? []
        let knownIds = Set(allStates.map { $0.wordId })
        let newWords = allWords.filter { !knownIds.contains($0.id) }
        return Array(newWords.prefix(limit))
    }

    func playAudio(word: String) {
        TextToSpeechService.shared.speak(word, speed: .slow)
    }

    func getContextBlankedSentence(sentence: String, targetWord: String) -> String {
        let tagger = NLTagger(tagSchemes: [.lemma])
        tagger.string = sentence

        var hiddenSentence = sentence
        let options: NLTagger.Options = [.omitWhitespace, .omitPunctuation]

        tagger.enumerateTags(in: sentence.startIndex..<sentence.endIndex, unit: .word, scheme: .lemma, options: options) { tag, tokenRange in
            let lemma = tag?.rawValue.lowercased() ?? String(sentence[tokenRange]).lowercased()

            if lemma == targetWord.lowercased() {
                let blank = String(repeating: "_", count: sentence[tokenRange].count)
                hiddenSentence.replaceSubrange(tokenRange, with: blank)
            }
            return true
        }
        return hiddenSentence
    }
}
