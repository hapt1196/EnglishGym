import Foundation
import os.log

/// Dùng `ScreenLogger` để log tên màn hình khi bật lên.
/// Ví dụ: `ScreenLogger.log("HomeView")`
/// Output: `[ScreenLogger] 📱 Appeared: HomeView`
enum ScreenLogger {
    private static let logger = Logger(subsystem: "com.englishgym.app", category: "Screen")

    static func log(_ screenName: String, details: String? = nil) {
        if let details {
            logger.notice("📱 Appeared: \(screenName) — \(details)")
        } else {
            logger.notice("📱 Appeared: \(screenName)")
        }
    }
}
