import Foundation
import SwiftData
import Combine
/// Lưu trữ điểm số mỗi session luyện tập — dùng cho Line Chart, Radar Chart.
@Model
final class SkillRecord {
    var id: UUID
    var skillName: String // "Speaking", "Listening", "Reading", "Writing", "Grammar", "Vocabulary"
    var lessonId: String
    var score: Double // 0.0 – 100.0
    var dateCompleted: Date
    var timeSpentInSeconds: Int
    
    // Analytics fields
    var xpEarned: Int
    var totalQuestions: Int
    var correctAnswers: Int
    var accuracy: Double // correctAnswers / totalQuestions (0.0 – 1.0)
    var attempt: Int // Lần thứ mấy làm bài này
    
    init(
        skillName: String,
        lessonId: String,
        score: Double,
        timeSpentInSeconds: Int = 0,
        xpEarned: Int = 0,
        totalQuestions: Int = 0,
        correctAnswers: Int = 0,
        attempt: Int = 1
    ) {
        self.id = UUID()
        self.skillName = skillName
        self.lessonId = lessonId
        self.score = score
        self.dateCompleted = Date()
        self.timeSpentInSeconds = timeSpentInSeconds
        self.xpEarned = xpEarned
        self.totalQuestions = totalQuestions
        self.correctAnswers = correctAnswers
        self.accuracy = totalQuestions > 0 ? Double(correctAnswers) / Double(totalQuestions) : 0.0
        self.attempt = attempt
    }
}

/// Lưu trữ trạng thái Flashcard cho Vocabulary — thuật toán SRS (SM-2).
/// Card states: "new" → "learning" → "young" → "mature" → "mastered"
@Model
final class FlashcardState {
    var wordId: String
    var deckId: String // Thuộc deck nào
    var repetition: Int
    var interval: Int // Ngày
    var easeFactor: Double
    var nextReviewDate: Date
    
    // Core SRS Tracking
    var successfulReps: Int
    /// "new" → "learning" (interval<3) → "young" (3–21) → "mature" (>21) → "mastered"
    var status: String
    
    // Anki-style Analytics
    var totalReviews: Int     // Tổng lần review (cả đúng lẫn sai)
    var totalCorrect: Int     // Tổng lần đúng → retention = totalCorrect/totalReviews
    var lastReviewDate: Date? // Lần review gần nhất
    var firstLearnedDate: Date? // Ngày học lần đầu
    
    init(wordId: String, deckId: String = "") {
        self.wordId = wordId
        self.deckId = deckId
        self.repetition = 0
        self.interval = 1
        self.easeFactor = 2.5
        self.nextReviewDate = Date()
        self.successfulReps = 0
        self.status = "new"
        self.totalReviews = 0
        self.totalCorrect = 0
        self.lastReviewDate = nil
        self.firstLearnedDate = nil
    }
    
    /// Tỷ lệ ghi nhớ (Retention Rate)
    var retentionRate: Double {
        totalReviews > 0 ? Double(totalCorrect) / Double(totalReviews) : 0.0
    }
    
    /// Cập nhật status dựa trên interval hiện tại
    func updateStatus(masteryThreshold: Int) {
        if successfulReps >= masteryThreshold {
            status = "mastered"
        } else if interval > 21 {
            status = "mature"
        } else if interval >= 3 {
            status = "young"
        } else if totalReviews > 0 {
            status = "learning"
        } else {
            status = "new"
        }
    }
}
