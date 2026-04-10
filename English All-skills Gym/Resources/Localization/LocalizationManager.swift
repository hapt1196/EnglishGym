import Foundation
import SwiftUI

/// Singleton quản lý ngôn ngữ hiện tại của ứng dụng.
/// Lưu trạng thái vào UserDefaults, strings được embed trực tiếp trong code.
@Observable
final class LocalizationManager {
    static let shared = LocalizationManager()

    /// Ngôn ngữ hiện tại: "en" hoặc "vi"
    var currentLocale: Locale = Locale(identifier: "vi") {
        didSet {
            UserDefaults.standard.set(currentLocale.identifier, forKey: "locale")
        }
    }

    private init() {
        if let saved = UserDefaults.standard.string(forKey: "locale"),
           saved == "en" || saved == "vi" {
            currentLocale = Locale(identifier: saved)
        }
    }

    /// Translate a key (e.g. "settings.title") → localized string
    func t(_ key: String) -> String {
        let localeId = currentLocale.identifier // "en" or "vi"
        switch localeId {
        case "en": return enStrings[key] ?? key
        default:   return viStrings[key] ?? key
        }
    }

    // MARK: - Embedded Strings

    private let enStrings: [String: String] = [
        "settings.title":           "Settings",
        "settings.language":        "Display Language",
        "settings.language.en":     "English",
        "settings.language.vi":     "Tiếng Việt",
        "settings.reminders":       "Reminders",
        "settings.reminders.toggle": "Daily Study Reminder",
        "settings.reminders.time":  "Reminder Time",
        "reminder.title":           "Let's Practice!",
        "reminder.body":            "Keep your streak alive — practice English today."
    ]

    private let viStrings: [String: String] = [
        "settings.title":           "Cài đặt",
        "settings.language":        "Ngôn ngữ hiển thị",
        "settings.language.en":     "English",
        "settings.language.vi":     "Tiếng Việt",
        "settings.reminders":       "Nhắc nhở",
        "settings.reminders.toggle": "Nhắc nhở học tập hàng ngày",
        "settings.reminders.time":  "Thời gian nhắc",
        "reminder.title":           "Hãy luyện tập nào!",
        "reminder.body":            "Giữ streak bằng cách học tiếng Anh hôm nay."
    ]
}

// MARK: - SwiftUI Environment Key

private struct LocaleKey: EnvironmentKey {
    static let defaultValue: Locale = Locale(identifier: "vi")
}

extension EnvironmentValues {
    var appLocale: Locale {
        get { self[LocaleKey.self] }
        set { self[LocaleKey.self] = newValue }
    }
}

// MARK: - Localized Text View

/// Wrapper ViewModifier để dùng LocalizationManager trong SwiftUI.
/// Usage: Text("settings.title").localized()
struct LocalizedKey: ViewModifier {
    let key: String

    func body(content: Content) -> some View {
        Text(LocalizationManager.shared.t(key))
    }
}

extension View {
    /// Áp dụng localized string cho key
    /// Usage: Text("settings.title").localized()
    func localized(_ key: String) -> some View {
        modifier(LocalizedKey(key: key))
    }

    /// Áp dụng appLocale environment từ LocalizationManager
    func withAppLocale() -> some View {
        environment(\.appLocale, LocalizationManager.shared.currentLocale)
    }
}
