import Foundation
import SwiftUI
import SwiftData

/// ViewModel cho Settings screen.
/// Binding 2 chiều: đọc/ghi UserProfile + gọi NotificationService.
@Observable
@MainActor
final class SettingsViewModel {
    private let modelContext: ModelContext

    /// Ngôn ngữ hiện tại: "en" hoặc "vi"
    var selectedLanguage: String {
        get { LocalizationManager.shared.currentLocale.identifier }
        set {
            LocalizationManager.shared.currentLocale = Locale(identifier: newValue)
        }
    }

    /// Bật/tắt nhắc nhở học tập
    var reminderEnabled: Bool {
        get { profile?.reminderEnabled ?? false }
        set {
            profile?.reminderEnabled = newValue
            saveContext()
            Task {
                if newValue {
                    await NotificationService.shared.requestAndSchedule(
                        time: reminderTime
                    )
                } else {
                    NotificationService.shared.cancelReminder()
                }
            }
        }
    }

    /// Thời gian nhắc nhở (Date với giờ:phút)
    var reminderTime: Date {
        get { profile?.reminderTime ?? Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date()) ?? Date() }
        set {
            profile?.reminderTime = newValue
            saveContext()
            // Re-schedule nếu đang enabled
            if reminderEnabled {
                Task {
                    await NotificationService.shared.requestAndSchedule(time: newValue)
                }
            }
        }
    }

    private var profile: UserProfile? {
        let descriptor = FetchDescriptor<UserProfile>()
        return try? modelContext.fetch(descriptor).first
    }

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    private func saveContext() {
        try? modelContext.save()
    }
}
