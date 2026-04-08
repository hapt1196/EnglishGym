import Foundation
import SwiftUI

/// Singleton quản lý ngôn ngữ hiện tại của ứng dụng.
/// Lưu trạng thái vào UserDefaults, load JSON bundle theo locale.
@Observable
final class LocalizationManager {
    static let shared = LocalizationManager()

    /// Ngôn ngữ hiện tại: "en" hoặc "vi"
    var currentLocale: Locale = Locale(identifier: "vi") {
        didSet {
            UserDefaults.standard.set(currentLocale.identifier, forKey: "locale")
        }
    }

    private var _stringCache: [String: [String: String]] = [:]

    private init() {
        // Load saved locale hoặc default vi
        if let saved = UserDefaults.standard.string(forKey: "locale"),
           saved == "en" || saved == "vi" {
            currentLocale = Locale(identifier: saved)
        }
        loadStrings(for: "en")
        loadStrings(for: "vi")
    }

    /// Translate a key (e.g. "settings.title") → localized string
    func t(_ key: String) -> String {
        let localeId = currentLocale.identifier // "en" or "vi"
        return _stringCache[localeId]?[key] ?? key
    }

    private func loadStrings(for localeId: String) {
        guard let url = Bundle.main.url(forResource: localeId, withExtension: "json", subdirectory: "Localization"),
              let data = try? Data(contentsOf: url),
              let strings = try? JSONDecoder().decode([String: String].self, from: data) else {
            _stringCache[localeId] = [:]
            return
        }
        _stringCache[localeId] = strings
    }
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