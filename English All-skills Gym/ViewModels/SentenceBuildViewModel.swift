import SwiftUI
import Combine

/// State machine cho Drag & Drop step (Sentence Building).
/// Tách riêng để View được lightweight, dễ test.
@MainActor
class SentenceBuildViewModel: ObservableObject {

    struct WordToken: Identifiable, Equatable {
        let id: UUID = UUID()
        let text: String
    }

    // MARK: - State
    @Published var bankTokens: [WordToken] = []     // Từ chưa đặt (nguồn)
    @Published var answerTokens: [WordToken] = []   // Từ đã xếp (đáp án)
    @Published var isDragging: Bool = false
    @Published var showResult: Bool = false
    @Published var isCorrect: Bool = false

    private(set) var exercise: SentenceBuildingExercise
    private var correctCount: Int = 0
    private var totalCount: Int = 0

    // Callback về GrammarTopicViewModel khi xong tất cả exercises
    var onAllDone: ((Int, Int) -> Void)?

    private var exercises: [SentenceBuildingExercise]
    private var currentExerciseIndex: Int = 0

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
        // Shuffle tokens từ câu đúng
        bankTokens = ex.correctSentence
            .split(separator: " ")
            .map { WordToken(text: String($0)) }
            .shuffled()
        answerTokens = []
        showResult = false
        isCorrect = false
    }

    // MARK: - Token actions

    /// Di chuyển token từ bank vào answer (thêm vào cuối)
    func moveToAnswer(_ token: WordToken) {
        guard let idx = bankTokens.firstIndex(where: { $0.id == token.id }) else { return }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            bankTokens.remove(at: idx)
            answerTokens.append(token)
        }
    }

    /// Trả token từ answer về bank
    func returnToBank(_ token: WordToken) {
        guard let idx = answerTokens.firstIndex(where: { $0.id == token.id }) else { return }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            answerTokens.remove(at: idx)
            bankTokens.append(token)
        }
    }

    /// Insert token tại vị trí cụ thể trong answer row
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
