import Foundation
import SwiftUI
import Combine

/// State machine cho Drag & Drop step (Sentence Building).
/// ✅ Converted: ObservableObject → @Observable (Priority 1)
@Observable @MainActor
final class SentenceBuildViewModel {

    struct WordToken: Identifiable, Equatable {
        let id = UUID()
        let text: String
    }

    // MARK: - State

    var bankTokens: [WordToken] = []
    var answerTokens: [WordToken] = []
    var isDragging: Bool = false
    var showResult: Bool = false
    var isCorrect: Bool = false

    private(set) var exercise: SentenceBuildingExercise
    private var correctCount: Int = 0
    private var totalCount: Int = 0

    // MARK: - Callback

    var onAllDone: ((Int, Int) -> Void)?

    // MARK: - Private

    private var exercises: [SentenceBuildingExercise]
    private var currentExerciseIndex: Int = 0

    // MARK: - Init

    init(exercises: [SentenceBuildingExercise]) {
        self.exercises = exercises
        self.exercise = exercises[0]
        self.totalCount = exercises.count
        loadCurrentExercise()
    }

    // MARK: - Setup

    private func loadCurrentExercise() {
        let ex = exercises[currentExerciseIndex]
        self.exercise = ex
        bankTokens = ex.correctSentence
            .split(separator: " ")
            .map { WordToken(text: String($0)) }
            .shuffled()
        answerTokens = []
        showResult = false
        isCorrect = false
    }

    // MARK: - Token Actions

    func moveToAnswer(_ token: WordToken) {
        guard let idx = bankTokens.firstIndex(where: { $0.id == token.id }) else { return }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            bankTokens.remove(at: idx)
            answerTokens.append(token)
        }
    }

    func returnToBank(_ token: WordToken) {
        guard let idx = answerTokens.firstIndex(where: { $0.id == token.id }) else { return }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            answerTokens.remove(at: idx)
            bankTokens.append(token)
        }
    }

    func insertIntoAnswer(_ token: WordToken, at targetIndex: Int) {
        guard let bankIdx = bankTokens.firstIndex(where: { $0.id == token.id }) else { return }
        withAnimation(.spring(response: 0.22, dampingFraction: 0.78)) {
            bankTokens.remove(at: bankIdx)
            let safeIndex = min(targetIndex, answerTokens.count)
            answerTokens.insert(token, at: safeIndex)
        }
    }

    // MARK: - Submission

    func checkAnswer() {
        let correct = GrammarScorer.checkSentenceBuilding(
            arrangedTokens: answerTokens.map(\.text),
            exercise: exercise
        )
        isCorrect = correct
        if correct { correctCount += 1 }
        withAnimation(.spring()) { showResult = true }
    }

    func next() {
        if currentExerciseIndex < exercises.count - 1 {
            currentExerciseIndex += 1
            loadCurrentExercise()
        } else {
            onAllDone?(correctCount, totalCount)
        }
    }

    var canCheck: Bool { answerTokens.count > 0 && bankTokens.isEmpty }
}
