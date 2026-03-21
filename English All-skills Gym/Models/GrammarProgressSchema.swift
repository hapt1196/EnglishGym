import Foundation
import SwiftData

/// Lưu tiến độ hoàn thành của một Grammar Topic (per-user, persistent).
/// Pattern giống FlashcardState của Vocab module.
@Model
final class GrammarTopicProgress {
    var topicId: String        // khớp GrammarTopic.id
    var deckId: String         // khớp GrammarDeck.id
    var isCompleted: Bool      // đã vượt >= 70 điểm chưa
    var bestScore: Int         // 0–100
    var attemptsCount: Int
    var lastAttemptDate: Date
    /// Điểm từng bước: [step0_theory, step1_error, step2_build, step3_transform]
    var stepScores: [Int]

    init(topicId: String, deckId: String) {
        self.topicId = topicId
        self.deckId = deckId
        self.isCompleted = false
        self.bestScore = 0
        self.attemptsCount = 0
        self.lastAttemptDate = Date()
        self.stepScores = [0, 0, 0, 0]
    }

    /// Tổng điểm tất cả bước (max 100)
    var totalScore: Int { stepScores.reduce(0, +) }

    /// Cập nhật sau một phiên luyện tập
    func record(stepScores scores: [Int]) {
        precondition(scores.count == 4, "stepScores phải có đúng 4 phần tử")
        self.stepScores = scores
        let total = scores.reduce(0, +)
        if total > bestScore { bestScore = total }
        if total >= 70 { isCompleted = true }
        attemptsCount += 1
        lastAttemptDate = Date()
    }
}
