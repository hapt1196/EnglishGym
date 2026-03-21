import Foundation
import SwiftData
import os.log

/// Service tập trung xử lý mọi logic ghi nhận tiến độ.
/// Các ViewModel chỉ cần gọi method của service thay vì tự implement.
@MainActor
final class ProgressTrackingService {
    
    static let shared = ProgressTrackingService()
    private let logger = Logger(subsystem: "com.englishgym", category: "ProgressTracking")
    
    private init() {}
    
    // MARK: - Review Event Logging
    
    /// Ghi nhận 1 câu trả lời của user (granular nhất).
    func logReviewEvent(
        modelContext: ModelContext,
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
        let event = ReviewEvent(
            skillName: skillName,
            lessonId: lessonId,
            itemId: itemId,
            stepType: stepType,
            isCorrect: isCorrect,
            userAnswer: userAnswer,
            correctAnswer: correctAnswer,
            responseTimeMs: responseTimeMs,
            score: score
        )
        modelContext.insert(event)
        logger.debug("📝 ReviewEvent: \(skillName)/\(stepType) item=\(itemId) correct=\(isCorrect)")
    }
    
    // MARK: - Session Completion
    
    /// Hoàn thành 1 session → tổng hợp thành SkillRecord + update DailyLog + UserProfile.
    func completeSession(
        modelContext: ModelContext,
        skillName: String,
        lessonId: String,
        score: Double,
        timeSpentInSeconds: Int,
        totalQuestions: Int,
        correctAnswers: Int,
        attempt: Int = 1
    ) {
        // 1. Tính XP
        let xp = calculateXP(score: score, modelContext: modelContext)
        
        // 2. Ghi SkillRecord
        let record = SkillRecord(
            skillName: skillName,
            lessonId: lessonId,
            score: score,
            timeSpentInSeconds: timeSpentInSeconds,
            xpEarned: xp,
            totalQuestions: totalQuestions,
            correctAnswers: correctAnswers,
            attempt: attempt
        )
        modelContext.insert(record)
        logger.info("✅ SkillRecord: \(skillName) score=\(score) xp=\(xp)")
        
        // 3. Update DailyLog
        let dailyLog = getOrCreateDailyLog(modelContext: modelContext)
        dailyLog.totalSessions += 1
        dailyLog.totalXP += xp
        dailyLog.totalTimeSeconds += timeSpentInSeconds
        dailyLog.totalReviews += totalQuestions
        dailyLog.totalCorrect += correctAnswers
        dailyLog.recalculateAccuracy()
        
        if !dailyLog.skillsPracticed.contains(skillName) {
            dailyLog.skillsPracticed.append(skillName)
        }
        
        // 4. Update UserProfile
        let profile = getOrCreateUserProfile(modelContext: modelContext)
        profile.totalXP += xp
        profile.totalSessionsCompleted += 1
        profile.totalTimeSpentSeconds += timeSpentInSeconds
        profile.lifetimeReviews += totalQuestions
        profile.lifetimeCorrect += correctAnswers
        profile.recalculateAccuracy()
        profile.recalculateLevel()
        
        // 5. Update Streak
        updateStreak(modelContext: modelContext, profile: profile)
        
        // 6. Save
        do {
            try modelContext.save()
            logger.info("💾 Session saved: DailyLog sessions=\(dailyLog.totalSessions) UserProfile xp=\(profile.totalXP) streak=\(profile.currentStreak)")
        } catch {
            logger.error("❌ Save failed: \(error.localizedDescription)")
        }
    }
    
    // MARK: - XP Calculation
    
    /// Base 10 XP + bonus cho score cao + streak bonus.
    func calculateXP(score: Double, modelContext: ModelContext) -> Int {
        var xp = 10 // Base XP
        
        if score >= 90 {
            xp += 5 // Bonus for high score
        }
        if score >= 100 {
            xp += 10 // Bonus for perfect
        }
        
        // Streak bonus: +1 per streak day, cap at 7
        let profile = getOrCreateUserProfile(modelContext: modelContext)
        let streakBonus = min(profile.currentStreak, 7)
        xp += streakBonus
        
        return xp
    }
    
    // MARK: - DailyLog Management
    
    /// Lấy hoặc tạo DailyLog cho ngày hôm nay.
    func getOrCreateDailyLog(modelContext: ModelContext) -> DailyLog {
        let today = Calendar.current.startOfDay(for: Date())
        
        let descriptor = FetchDescriptor<DailyLog>(
            predicate: #Predicate { $0.date == today }
        )
        
        if let existing = try? modelContext.fetch(descriptor).first {
            return existing
        }
        
        let newLog = DailyLog(date: today)
        modelContext.insert(newLog)
        logger.info("📅 Created new DailyLog for \(today)")
        return newLog
    }
    
    // MARK: - UserProfile Management
    
    /// Lấy hoặc tạo singleton UserProfile.
    func getOrCreateUserProfile(modelContext: ModelContext) -> UserProfile {
        let descriptor = FetchDescriptor<UserProfile>()
        
        if let existing = try? modelContext.fetch(descriptor).first {
            return existing
        }
        
        let profile = UserProfile()
        modelContext.insert(profile)
        logger.info("👤 Created new UserProfile")
        return profile
    }
    
    // MARK: - Streak Logic
    
    /// Tính và cập nhật streak.
    private func updateStreak(modelContext: ModelContext, profile: UserProfile) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else { return }
        
        let descriptor = FetchDescriptor<DailyLog>(
            predicate: #Predicate { $0.date == yesterday }
        )
        
        let yesterdayLog = try? modelContext.fetch(descriptor).first
        
        // Lấy DailyLog hôm nay để check session count trước lần này
        let todayDescriptor = FetchDescriptor<DailyLog>(
            predicate: #Predicate { $0.date == today }
        )
        let todayLog = try? modelContext.fetch(todayDescriptor).first
        let todaySessions = todayLog?.totalSessions ?? 0
        
        // Chỉ tăng streak khi đây là session ĐẦU TIÊN trong ngày (sessions vừa được ++ thành 1)
        if todaySessions == 1 {
            if let ydLog = yesterdayLog, ydLog.totalSessions > 0 {
                // Hôm qua có luyện → tiếp tục streak
                profile.currentStreak += 1
            } else if profile.freezeCardsRemaining > 0 {
                // Hôm qua không luyện nhưng có freeze card → dùng freeze
                profile.freezeCardsRemaining -= 1
                profile.currentStreak += 1
                logger.info("❄️ Used freeze card. Remaining: \(profile.freezeCardsRemaining)")
            } else {
                // Reset streak
                profile.currentStreak = 1
            }
            
            // Update longest streak
            if profile.currentStreak > profile.longestStreak {
                profile.longestStreak = profile.currentStreak
            }
            
            // Award freeze card every 7-day streak
            if profile.currentStreak > 0 && profile.currentStreak % 7 == 0 {
                profile.freezeCardsRemaining += 1
                logger.info("🎁 Earned freeze card at \(profile.currentStreak)-day streak!")
            }
        }
    }
    
    // MARK: - Query Helpers
    
    /// Lấy điểm trung bình cho 1 kỹ năng (dùng vẽ Radar Chart).
    func averageScore(for skillName: String, modelContext: ModelContext) -> Double {
        let descriptor = FetchDescriptor<SkillRecord>(
            predicate: #Predicate { $0.skillName == skillName }
        )
        
        let records = (try? modelContext.fetch(descriptor)) ?? []
        guard !records.isEmpty else { return 0 }
        
        let total = records.reduce(0.0) { $0 + $1.score }
        return total / Double(records.count)
    }
    
    /// Đếm streak hiện tại từ DailyLog (backup calculation).
    func calculateStreakFromLogs(modelContext: ModelContext) -> Int {
        let descriptor = FetchDescriptor<DailyLog>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        let calendar = Calendar.current
        var streak = 0
        var expectedDate = calendar.startOfDay(for: Date())
        
        for log in logs {
            let logDate = calendar.startOfDay(for: log.date)
            if logDate == expectedDate && log.totalSessions > 0 {
                streak += 1
                expectedDate = calendar.date(byAdding: .day, value: -1, to: expectedDate) ?? expectedDate
            } else if logDate == expectedDate && log.totalSessions == 0 {
                break // Ngày này không luyện → dừng streak
            } else if logDate < expectedDate {
                break // Thiếu ngày → dừng streak
            }
        }
        
        return streak
    }
}
