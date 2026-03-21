import Foundation
import SwiftData

/// Ghi nhận TỪNG câu trả lời của user.
/// Đây là dữ liệu thô chi tiết nhất — dùng để phân tích lỗi, accuracy trend, "Year in Review".
@Model
final class ReviewEvent {
    var id: UUID = UUID()
    var timestamp: Date = Date()
    
    /// Kỹ năng: "Speaking", "Listening", "Reading", "Writing", "Grammar", "Vocabulary"
    var skillName: String = ""
    
    /// ID bài học từ JSON (Lesson.id hoặc GrammarTopic.id)
    var lessonId: String = ""
    
    /// ID item cụ thể (wordId, exercise id, stage item id)
    var itemId: String = ""
    
    /// Loại bước: "recognition", "muscleMemory", "dictation", "context",
    /// "errorCorrection", "sentenceBuilding", "transformation",
    /// "word", "chunk", "sentence", "monologue"
    var stepType: String = ""
    
    /// Kết quả: đúng hay sai
    var isCorrect: Bool = false
    
    /// Câu trả lời của user (để phân tích lỗi sai phổ biến)
    var userAnswer: String = ""
    
    /// Đáp án đúng
    var correctAnswer: String = ""
    
    /// Thời gian phản hồi tính bằng milliseconds
    var responseTimeMs: Int = 0
    
    /// Điểm chi tiết (0.0–1.0), dùng cho Speaking accuracy
    var score: Double = 0.0
    
    init(
        skillName: String,
        lessonId: String,
        itemId: String,
        stepType: String,
        isCorrect: Bool,
        userAnswer: String = "",
        correctAnswer: String = "",
        responseTimeMs: Int = 0,
        score: Double = 0.0
    ) {
        self.id = UUID()
        self.timestamp = Date()
        self.skillName = skillName
        self.lessonId = lessonId
        self.itemId = itemId
        self.stepType = stepType
        self.isCorrect = isCorrect
        self.userAnswer = userAnswer
        self.correctAnswer = correctAnswer
        self.responseTimeMs = responseTimeMs
        self.score = score
    }
}
