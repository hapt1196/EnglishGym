import SwiftUI
import SwiftData
import Combine

/// ViewModel cho màn Dashboard — đọc dữ liệu tổng hợp từ SwiftData.
@Observable
@MainActor
final class DashboardViewModel {

    // MARK: - User Profile

    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var totalXP: Int = 0
    var level: Int = 1
    var freezeCards: Int = 0
    var lifetimeAccuracy: Double = 0.0
    var totalSessionsCompleted: Int = 0
    var totalWordsLearned: Int = 0
    var totalTimeSpentMinutes: Int = 0

    // MARK: - Daily

    var todaySessions: Int = 0
    var todayXP: Int = 0
    var todayAccuracy: Double = 0.0
    var todayTimeMinutes: Int = 0
    var dailyGoalXP: Int = 30
    var dailyGoalProgress: Double = 0.0

    // MARK: - Skill Averages

    var skillAverages: [SkillAverage] = []

    struct SkillAverage: Identifiable {
        let id = UUID()
        let name: String
        let score: Double
        let color: String
    }

    // MARK: - Vocab Stats

    var vocabNew: Int = 0
    var vocabLearning: Int = 0
    var vocabYoung: Int = 0
    var vocabMature: Int = 0
    var vocabMastered: Int = 0
    var vocabRetention: Double = 0.0

    // MARK: - Recent Sessions

    var recentSessions: [RecentSession] = []

    struct RecentSession: Identifiable {
        let id = UUID()
        let skillName: String
        let score: Double
        let xp: Int
        let date: Date
    }

    private let modelContext: ModelContext
    private let progressService: ProgressTrackingService

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.progressService = ProgressTrackingService.shared
        loadAll()
    }

    func loadAll() {
        loadProfile()
        loadDailyStats()
        loadSkillAverages()
        loadVocabStats()
        loadRecentSessions()
    }

    private func loadProfile() {
        let profile = progressService.getOrCreateUserProfile(modelContext: modelContext)
        currentStreak = profile.currentStreak
        longestStreak = profile.longestStreak
        totalXP = profile.totalXP
        level = profile.level
        freezeCards = profile.freezeCardsRemaining
        lifetimeAccuracy = profile.lifetimeAccuracy
        totalSessionsCompleted = profile.totalSessionsCompleted
        totalWordsLearned = profile.totalWordsLearned
        totalTimeSpentMinutes = profile.totalTimeSpentSeconds / 60
        dailyGoalXP = profile.dailyGoalXP
    }

    private func loadDailyStats() {
        let log = progressService.getOrCreateDailyLog(modelContext: modelContext)
        todaySessions = log.totalSessions
        todayXP = log.totalXP
        todayAccuracy = log.dailyAccuracy
        todayTimeMinutes = log.totalTimeSeconds / 60
        dailyGoalProgress = dailyGoalXP > 0 ? min(Double(todayXP) / Double(dailyGoalXP), 1.0) : 0.0
    }

    private func loadSkillAverages() {
        let skills: [(name: String, color: String)] = [
            ("Speaking", "#007AFF"),
            ("Listening", "#34C759"),
            ("Reading", "#FF9500"),
            ("Writing", "#AF52DE"),
            ("Grammar", "#FF2D55"),
            ("Vocabulary", "#FFCC00")
        ]

        skillAverages = skills.map { name, color in
            let avg = progressService.averageScore(for: name, modelContext: modelContext)
            return SkillAverage(name: name, score: avg, color: color)
        }
    }

    private func loadVocabStats() {
        let descriptor = FetchDescriptor<FlashcardState>()
        let allStates = (try? modelContext.fetch(descriptor)) ?? []

        vocabNew = allStates.filter { $0.status == "new" }.count
        vocabLearning = allStates.filter { $0.status == "learning" }.count
        vocabYoung = allStates.filter { $0.status == "young" }.count
        vocabMature = allStates.filter { $0.status == "mature" }.count
        vocabMastered = allStates.filter { $0.status == "mastered" }.count

        let totalReviews = allStates.reduce(0) { $0 + $1.totalReviews }
        let totalCorrect = allStates.reduce(0) { $0 + $1.totalCorrect }
        vocabRetention = totalReviews > 0 ? Double(totalCorrect) / Double(totalReviews) : 0.0
    }

    private func loadRecentSessions() {
        var descriptor = FetchDescriptor<SkillRecord>(
            sortBy: [SortDescriptor(\.dateCompleted, order: .reverse)]
        )
        descriptor.fetchLimit = 10

        let records = (try? modelContext.fetch(descriptor)) ?? []
        recentSessions = records.map {
            RecentSession(skillName: $0.skillName, score: $0.score, xp: $0.xpEarned, date: $0.dateCompleted)
        }
    }

    var xpForNextLevel: Int {
        let nextLevel = level + 1
        return nextLevel * nextLevel * 50
    }

    var levelProgress: Double {
        let currentLevelXP = level * level * 50
        let range = xpForNextLevel - currentLevelXP
        guard range > 0 else { return 0 }
        return min(Double(totalXP - currentLevelXP) / Double(range), 1.0)
    }
}
