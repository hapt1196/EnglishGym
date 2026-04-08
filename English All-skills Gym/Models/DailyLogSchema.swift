import Foundation
import SwiftData

// MARK: - DailyLog — Nhật ký hàng ngày (cho Heatmap + Streak)

/// Mỗi ngày user luyện tập = 1 record. Dùng cho GitHub-style heatmap và streak tracking.
@Model
final class DailyLog {
    /// Ngày (normalize về 00:00:00)
    var date: Date = Date()
    
    /// Số session hoàn thành trong ngày
    var totalSessions: Int = 0
    
    /// XP kiếm được trong ngày
    var totalXP: Int = 0
    
    /// Tổng thời gian luyện trong ngày (giây)
    var totalTimeSeconds: Int = 0
    
    /// Kỹ năng đã luyện: ["Speaking", "Vocabulary"]
    var skillsPracticed: [String] = []
    
    /// Tổng câu trả lời trong ngày (từ ReviewEvent)
    var totalReviews: Int = 0
    
    /// Tổng câu đúng trong ngày
    var totalCorrect: Int = 0
    
    /// Accuracy trung bình trong ngày
    var dailyAccuracy: Double = 0.0
    
    init(date: Date = Date()) {
        self.date = Calendar.current.startOfDay(for: date)
        self.totalSessions = 0
        self.totalXP = 0
        self.totalTimeSeconds = 0
        self.skillsPracticed = []
        self.totalReviews = 0
        self.totalCorrect = 0
        self.dailyAccuracy = 0.0
    }
    
    /// Cập nhật accuracy từ totalCorrect và totalReviews
    func recalculateAccuracy() {
        dailyAccuracy = totalReviews > 0
            ? Double(totalCorrect) / Double(totalReviews)
            : 0.0
    }
}

// MARK: - UserProfile — Hồ sơ tổng hợp (Singleton)

/// Chỉ có 1 record duy nhất. Lưu trạng thái tổng hợp lâu dài + settings.
@Model
final class UserProfile {
    // MARK: Engagement
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var totalXP: Int = 0
    var level: Int = 1
    var freezeCardsRemaining: Int = 0
    var joinDate: Date = Date()
    
    // MARK: Lifetime Statistics
    var totalWordsLearned: Int = 0
    var totalSessionsCompleted: Int = 0
    var totalTimeSpentSeconds: Int = 0
    var lifetimeAccuracy: Double = 0.0
    /// Tổng câu đúng mọi thời đại (dùng để tính lifetimeAccuracy incrementally)
    var lifetimeCorrect: Int = 0
    /// Tổng câu trả lời mọi thời đại
    var lifetimeReviews: Int = 0
    
    // MARK: Settings (thay thế UserDefaults)
    /// Ngưỡng tốt nghiệp từ vựng: 3/5/7 vòng pass liên tiếp
    var masteryThreshold: Int = 5
    /// Số từ mới tối đa mỗi ngày
    var dailyNewWordsLimit: Int = 20
    /// Mục tiêu luyện tập (phút/ngày)
    var dailyGoalMinutes: Int = 15
    /// Mục tiêu XP/ngày: 10(Casual), 30(Regular), 50(Serious)
    var dailyGoalXP: Int = 30

    // MARK: Reminder Settings
    /// Bật/tắt nhắc nhở học tập hàng ngày
    var reminderEnabled: Bool = false
    /// Thời gian nhắc nhở (chỉ giờ:phút, ngày mặc định không dùng)
    var reminderTime: Date = Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date()) ?? Date()

    init() {
        self.joinDate = Date()
    }
    
    /// Tính level từ totalXP: Level = floor(sqrt(totalXP / 50)) + 1
    func recalculateLevel() {
        level = Int(sqrt(Double(totalXP) / 50.0)) + 1
    }
    
    /// Cập nhật lifetimeAccuracy từ correct/reviews
    func recalculateAccuracy() {
        lifetimeAccuracy = lifetimeReviews > 0
            ? Double(lifetimeCorrect) / Double(lifetimeReviews)
            : 0.0
    }
}
