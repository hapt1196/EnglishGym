import Foundation
import SwiftData
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    @Published var dailyGoalProgress: Double = 0.0
    @Published var trainedMinutesToday: Int = 0
    @Published var currentStreak: Int = 0
    @Published var currentLevel: Int = 1
    
    // Dependencies
    private let modelContext: ModelContext
    private let progressService = ProgressTrackingService.shared
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchDailyProgress()
    }
    
    func fetchDailyProgress() {
        // Load from DailyLog
        let dailyLog = progressService.getOrCreateDailyLog(modelContext: modelContext)
        let totalSeconds = dailyLog.totalTimeSeconds
        self.trainedMinutesToday = totalSeconds / 60
        
        // Load from UserProfile
        let profile = progressService.getOrCreateUserProfile(modelContext: modelContext)
        self.currentStreak = profile.currentStreak
        self.currentLevel = profile.level
        
        let goalMinutes = Double(profile.dailyGoalMinutes)
        self.dailyGoalProgress = goalMinutes > 0 ? min(Double(trainedMinutesToday) / goalMinutes, 1.0) : 0.0
    }
}

