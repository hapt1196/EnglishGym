import Foundation
import SwiftData
import Combine

/// Home screen data — bound với @State trong HomeView.
/// ✅ Converted: ObservableObject → @Observable (Priority 1)
///
/// **Lý do đổi:**
/// - Guidelines yêu cầu dùng `@Observable` macro (iOS 17+) thay cho `ObservableObject`
/// - `ProgressTrackingService` dùng `Logger`, không cần Combine publishers
@Observable @MainActor
final class HomeViewModel {

    // MARK: - Published State

    var dailyGoalProgress: Double = 0.0
    var trainedMinutesToday: Int = 0
    var currentStreak: Int = 0
    var currentLevel: Int = 1

    // MARK: - Dependencies

    private let modelContext: ModelContext
    private let progressService = ProgressTrackingService.shared

    // MARK: - Init

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchDailyProgress()
    }

    // MARK: - Data Loading

    func fetchDailyProgress() {
        let dailyLog = progressService.getOrCreateDailyLog(modelContext: modelContext)
        let totalSeconds = dailyLog.totalTimeSeconds
        self.trainedMinutesToday = totalSeconds / 60

        let profile = progressService.getOrCreateUserProfile(modelContext: modelContext)
        self.currentStreak = profile.currentStreak
        self.currentLevel = profile.level

        let goalMinutes = Double(profile.dailyGoalMinutes)
        self.dailyGoalProgress = goalMinutes > 0 ? min(Double(trainedMinutesToday) / goalMinutes, 1.0) : 0.0
    }
}
