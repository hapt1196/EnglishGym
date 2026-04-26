
# Settings Module Design — 2026-04-09

## 1. Overview

Xây dựng màn hình **Settings** cho ứng dụng English All-skills Gym với 2 tính năng chính:

1. **Ngôn ngữ hiển thị** — chuyển đổi giữa tiếng Anh và tiếng Việt cho toàn bộ nhãn trên app.
2. **Nhắc nhở học tập** — bật/tắt notification với time picker tuỳ chỉnh giờ nhắc.

---

## 2. Architecture

```
SettingsView (SwiftUI)
       │
       ▼
SettingsViewModel (@Observable)          ← state + business logic
       │
       ├──► LocalizationManager.shared    ← đọc/ghi ngôn ngữ
       ├──► NotificationService.shared     ← xin quyền & lên lịch notification
       └──► UserProfile (SwiftData)        ← lưu trữ preferences (locale, reminderEnabled, reminderTime)
```

**Storage:**
- `selectedLanguage: String` — `"en"` hoặc `"vi"`, lưu trong `UserProfile`
- `reminderEnabled: Bool` — lưu trong `UserProfile`
- `reminderTime: Date` — lưu trong `UserProfile` (chỉ giờ:phút)

**Language change:** Khi user chọn ngôn ngữ → cập nhật `LocalizationManager.shared.currentLocale` + `UserProfile.selectedLanguage` → SwiftUI tự reactive re-render tất cả views.

---

## 3. Localization System

### File Structure

```
Resources/
└── Localization/
    ├── LocalizationManager.swift     ← @Observable singleton, load locale từ UserDefaults
    ├── en.json                        ← { "settings.title": "Settings", ... }
    └── vi.json                        ← { "settings.title": "Cài đặt", ... }
```

### How It Works

- Dùng SwiftUI native **custom `\.locale` environment value**.
- `LocalizationManager` là `@Observable` class, holds `currentLocale: Locale`.
- Khi locale thay đổi → SwiftUI environment cập nhật → tất cả `Text("key")` tự resolve lại.
- Fallback: nếu key không có trong JSON → return key gốc (không crash).
- Khởi tạo từ `UserDefaults.standard.string(forKey: "locale")` → default `"vi"` (vì app hiện tại mix VN/EN).

### LocalizationManager.swift

```swift
@Observable
final class LocalizationManager {
    static let shared = LocalizationManager()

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

    func t(_ key: String) -> String {
        // Load từ JSON bundle tương ứng với currentLocale.identifier
        // Fallback: return key
    }
}
```

### SwiftUI Integration

```swift
// EnglishGymApp.swift — truyền locale vào environment
MainTabView()
    .environment(\.locale, LocalizationManager.shared.currentLocale)
```

Dùng `Text("settings.title")` trong SwiftUI — SwiftUI sẽ tự resolve qua custom Bundle.

---

## 4. Settings Screen UI

### Layout

```
SettingsView
├── Header: "Cài đặt" / "Settings" (large title, .displayMD)
│
├── Section 1: "Ngôn ngữ" / "Language"
│   └── ListRow → Picker (segmented hoặc navigation row)
│       ├── "English"  → selectedLanguage = "en"
│       └── "Tiếng Việt" → selectedLanguage = "vi"
│
└── Section 2: "Nhắc nhở" / "Reminders"
    ├── ListRow → Toggle("Nhắc nhở học tập hàng ngày", isOn: $reminderEnabled)
    │   └── Khi enable → NotificationService.requestAndSchedule()
    └── ListRow → DatePicker("Thời gian nhắc", ...)
        └── Chỉ hiện khi reminderEnabled == true (animation: .easeInOut)
```

### Design Tokens

| Element | Token |
|---|---|
| Background | `Color.Surface.base` |
| Section card | `Color.Surface.card` + `.cardStyle()` |
| Section header | `Font.titleSM` + `Color.App.textSecondary` |
| Row title | `Font.bodyMD` + `Color.App.textPrimary` |
| Corner radius | `CornerRadius.md` (12pt) |
| Spacing | `Spacing.md` (16pt) |

---

## 5. NotificationService

```swift
@MainActor
final class NotificationService {
    static let shared = NotificationService()

    func requestAndSchedule(time: Date) async {
        let center = UNUserNotificationCenter.current()
        let granted = try? await center.requestAuthorization(options: [.alert, .sound, .badge])

        guard granted == true else { return }

        center.removePendingNotificationRequests(withIdentifiers: ["daily_reminder"])

        let content = UNMutableNotificationContent()
        content.title = LocalizationManager.shared.t("reminder.title")
        content.body  = LocalizationManager.shared.t("reminder.body")
        content.sound = .default

        let components = Calendar.current.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let request = UNNotificationRequest(
            identifier: "daily_reminder",
            content: content,
            trigger: trigger
        )
        try? await center.add(request)
    }

    func cancelReminder() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["daily_reminder"])
    }
}
```

### Trigger Logic

| Action | Result |
|---|---|
| `reminderEnabled = true` | Gọi `requestAndSchedule(time: reminderTime)` |
| `reminderEnabled = false` | Gọi `cancelReminder()` |
| `reminderTime` thay đổi (khi enabled) | Gọi `requestAndSchedule(time: newTime)` |

### Info.plist

```xml
<key>NSUserNotificationsUsageDescription</key>
<string>English Gym sử dụng thông báo để nhắc bạn luyện tập tiếng Anh mỗi ngày.</string>
```

---

## 6. Sample Strings

### en.json

```json
{
  "settings.title": "Settings",
  "settings.language": "Display Language",
  "settings.language.en": "English",
  "settings.language.vi": "Tiếng Việt",
  "settings.reminders": "Reminders",
  "settings.reminders.toggle": "Daily Study Reminder",
  "settings.reminders.time": "Reminder Time",
  "reminder.title": "Let's Practice!",
  "reminder.body": "Keep your streak alive — practice English today."
}
```

### vi.json

```json
{
  "settings.title": "Cài đặt",
  "settings.language": "Ngôn ngữ hiển thị",
  "settings.language.en": "English",
  "settings.language.vi": "Tiếng Việt",
  "settings.reminders": "Nhắc nhở",
  "settings.reminders.toggle": "Nhắc nhở học tập hàng ngày",
  "settings.reminders.time": "Thời gian nhắc",
  "reminder.title": "Hãy luyện tập nào!",
  "reminder.body": "Giữ streak bằng cách học tiếng Anh hôm nay."
}
```

---

## 7. Files to Create / Modify

| File | Action | Mô tả |
|---|---|---|
| `Resources/Localization/LocalizationManager.swift` | Create | @Observable singleton, đọc/ghi locale |
| `Resources/Localization/en.json` | Create | Dictionary tiếng Anh |
| `Resources/Localization/vi.json` | Create | Dictionary tiếng Việt |
| `Views/Settings/SettingsView.swift` | Create | UI chính Settings screen |
| `ViewModels/SettingsViewModel.swift` | Create | State + business logic |
| `Services/NotificationService.swift` | Create | Notification scheduling |
| `Models/DailyLogSchema.swift` | Modify | Thêm `reminderEnabled`, `reminderTime` vào `UserProfile` |
| `Views/Home/MainTabView.swift` | Modify | Thay stub SettingsView bằng real view + inject locale env |
| `Core/EnglishGymApp.swift` | Modify | Inject `\.locale` environment |
| `Info.plist` | Modify | Thêm NSUserNotificationsUsageDescription |

---

## 8. Error Handling

- **Notification permission denied:** `requestAndSchedule` fail silently — toggle vẫn bật nhưng notification không gửi. Không crash, không error banner.
- **App killed / restarted:** Notification vẫn hoạt động vì iOS OS-level scheduling, không phụ thuộc app process.
- **Missing JSON key:** Fallback về key gốc → developer dễ debug.
- **Invalid saved locale:** Default về `"vi"`.

---

## 9. Design Checkpoints

- [ ] Settings screen hiển thị đúng trên cả 2 ngôn ngữ
- [ ] Chuyển ngôn ngữ → toàn bộ app re-render đúng ngôn ngữ mới
- [ ] Toggle bật → xin permission + schedule notification thành công
- [ ] Toggle tắt → cancel notification
- [ ] Đổi time picker → re-schedule notification
- [ ] Tắt máy / restart → notification vẫn nhắc đúng giờ
- [ ] Permission denied → graceful degradation (toggle bật, no crash)
