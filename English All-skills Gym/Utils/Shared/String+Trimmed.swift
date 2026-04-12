import Foundation

// MARK: - String Extension: Trimmed
//
// REASON: Trước đây `trimmed` được copy-paste trong
// WritingDrillViewModel và ListeningDrillViewModel (2 nơi).
// Giờ tập trung tại đây để tuân thủ DRY principle.

extension String {
    /// Trả về chuỗi đã loại bỏ whitespace & newline ở 2 đầu.
    /// - Complexity: O(n) theo độ dài chuỗi
    /// - Example: `"  hello world  \n".trimmed` → `"hello world"`
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Translate một localization key string → localized string.
    /// Shorthand cho LocalizationManager.shared.t(self).
    /// - Example: `"settings.title".localized()` → "Settings" hoặc "Cài đặt"
    func localized() -> String {
        LocalizationManager.shared.t(self)
    }
}
