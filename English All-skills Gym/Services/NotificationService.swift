import Foundation
import UserNotifications

/// Quản lý local notification cho daily study reminder.
@MainActor
final class NotificationService {
    static let shared = NotificationService()

    private let notificationIdentifier = "daily_reminder"

    private init() {}

    /// Xin quyền notification và lên lịch gửi notification hàng ngày vào `time`.
    /// Nếu user từ chối quyền → fail silently (toggle vẫn bật, không crash).
    func requestAndSchedule(time: Date) async {
        let center = UNUserNotificationCenter.current()

        // Xin quyền: alert + sound + badge
        let granted = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
        guard granted == true else { return }

        // Xoá notification cũ trước khi thêm mới
        center.removePendingNotificationRequests(withIdentifiers: [notificationIdentifier])

        // Nội dung notification
        let content = UNMutableNotificationContent()
        content.title = LocalizationManager.shared.t("reminder.title")
        content.body  = LocalizationManager.shared.t("reminder.body")
        content.sound = .default

        // Trigger hàng ngày vào giờ:phút đã chọn
        let components = Calendar.current.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let request = UNNotificationRequest(
            identifier: notificationIdentifier,
            content: content,
            trigger: trigger
        )
        try? await center.add(request)
    }

    /// Huỷ notification reminder đã lên lịch.
    func cancelReminder() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [notificationIdentifier])
    }
}
