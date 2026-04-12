# Settings Module Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Xây dựng màn hình Settings với 2 tính năng: chuyển ngôn ngữ (EN/VI) và nhắc nhở học tập hàng ngày qua local notification.

**Architecture:** Dùng `@Observable SettingsViewModel` quản lý state, `LocalizationManager` singleton với JSON-based dictionary để hỗ trợ 2 ngôn ngữ, `NotificationService` quản lý `UNUserNotificationCenter`. Preferences được lưu vào `UserProfile` (SwiftData) và `UserDefaults` (locale string). Settings UI gắn trực tiếp vào tab hiện có trong `MainTabView`.

**Tech Stack:** SwiftUI, SwiftData, UserNotifications, JSON bundle resources, native iOS `\.locale` environment value.

---

## File Map

> **Root:** `/Users/MAC/Desktop/ProjectEnglihs/English All-skills Gym/English All-skills Gym/`

| File | Action |
|---|---|
| `Resources/Localization/LocalizationManager.swift` | Create |
| `Resources/Localization/en.json` | Create |
| `Resources/Localization/vi.json` | Create |
| `Services/NotificationService.swift` | Create |
| `ViewModels/SettingsViewModel.swift` | Create |
| `Views/Settings/SettingsView.swift` | Create |
| `Models/DailyLogSchema.swift` | Modify (thêm fields vào `UserProfile`) |
| `Views/Home/MainTabView.swift` | Modify (thay stub, inject env) |
| `Core/EnglishGymApp.swift` | Modify (inject `\.locale`) |
| `English-All-skills-Gym-Info.plist` | Modify (thêm usage description) |

---

## Task 1: Thêm reminder fields vào UserProfile (SwiftData)

**File:** `Models/DailyLogSchema.swift:83-84` (sau `dailyGoalXP`)

- [ ] **Step 1: Thêm 2 fields vào `UserProfile`**

Sau dòng `var dailyGoalXP: Int = 30`, thêm:

```swift
    // MARK: Reminder Settings
    /// Bật/tắt nhắc nhở học tập hàng ngày
    var reminderEnabled: Bool = false
    /// Thời gian nhắc nhở (chỉ giờ:phút, ngày mặc định không dùng)
    var reminderTime: Date = Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date()) ?? Date()
```

- [ ] **Step 2: Commit**

```bash
git add "English All-skills Gym/Models/DailyLogSchema.swift"
git commit -m "feat(settings): add reminderEnabled and reminderTime fields to UserProfile"
```

---

## Task 2: Tạo LocalizationManager

**File:** `Resources/Localization/LocalizationManager.swift` (create new)

- [ ] **Step 1: Tạo file**

```swift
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
```

- [ ] **Step 2: Commit**

```bash
git add "English All-skills Gym/Resources/Localization/LocalizationManager.swift"
git commit -m "feat(settings): add LocalizationManager with JSON-based i18n"
```

---

## Task 3: Tạo en.json và vi.json

**Files:** `Resources/Localization/en.json` và `Resources/Localization/vi.json` (create new)

- [ ] **Step 1: Tạo `en.json`**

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

- [ ] **Step 2: Tạo `vi.json`**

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

- [ ] **Step 3: Commit**

```bash
git add "English All-skills Gym/Resources/Localization/en.json" "English All-skills Gym/Resources/Localization/vi.json"
git commit -m "feat(settings): add English and Vietnamese localization strings"
```

---

## Task 4: Tạo NotificationService

**File:** `Services/NotificationService.swift` (create new)

- [ ] **Step 1: Tạo file**

```swift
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
```

- [ ] **Step 2: Commit**

```bash
git add "English All-skills Gym/Services/NotificationService.swift"
git commit -m "feat(settings): add NotificationService for daily study reminders"
```

---

## Task 5: Tạo SettingsViewModel

**File:** `ViewModels/SettingsViewModel.swift` (create new)

- [ ] **Step 1: Tạo file**

```swift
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
        try? modelContext.fetch(UserProfile.fetchRequest()).first
    }

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    private func saveContext() {
        try? modelContext.save()
    }
}
```

- [ ] **Step 2: Commit**

```bash
git add "English All-skills Gym/ViewModels/SettingsViewModel.swift"
git commit -m "feat(settings): add SettingsViewModel with reminder and language state"
```

---

## Task 6: Tạo SettingsView (UI chính)

**File:** `Views/Settings/SettingsView.swift` (create new)

- [ ] **Step 1: Tạo file**

```swift
import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SettingsViewModel?

    var body: some View {
        ZStack {
            Color.Surface.base.ignoresSafeArea()

            if let vm = viewModel {
                ScrollView {
                    VStack(spacing: Spacing.lg) {
                        // Header
                        Text("settings.title")
                            .localized("settings.title")
                            .font(.displayMD)
                            .foregroundColor(Color.App.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, Spacing.lg)
                            .padding(.top, Spacing.xxl)

                        // Section 1: Language
                        SettingsSectionView(titleKey: "settings.language") {
                            Picker("", selection: Binding(
                                get: { vm.selectedLanguage },
                                set: { vm.selectedLanguage = $0 }
                            )) {
                                Text("settings.language.en").localized("settings.language.en")
                                    .tag("en")
                                Text("settings.language.vi").localized("settings.language.vi")
                                    .tag("vi")
                            }
                            .pickerStyle(.segmented)
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.sm)
                        }

                        // Section 2: Reminders
                        SettingsSectionView(titleKey: "settings.reminders") {
                            VStack(spacing: 0) {
                                // Toggle row
                                HStack {
                                    Text("settings.reminders.toggle")
                                        .localized("settings.reminders.toggle")
                                        .font(.bodyMD)
                                        .foregroundColor(Color.App.textPrimary)

                                    Spacer()

                                    Toggle("", isOn: Binding(
                                        get: { vm.reminderEnabled },
                                        set: { vm.reminderEnabled = $0 }
                                    ))
                                    .labelsHidden()
                                    .tint(Color.App.speaking)
                                }
                                .padding(.horizontal, Spacing.md)
                                .padding(.vertical, Spacing.md)

                                // Time picker (chỉ hiện khi enabled)
                                if vm.reminderEnabled {
                                    Divider()
                                        .padding(.horizontal, Spacing.md)

                                    HStack {
                                        Text("settings.reminders.time")
                                            .localized("settings.reminders.time")
                                            .font(.bodyMD)
                                            .foregroundColor(Color.App.textPrimary)

                                        Spacer()

                                        DatePicker(
                                            "",
                                            selection: Binding(
                                                get: { vm.reminderTime },
                                                set: { vm.reminderTime = $0 }
                                            ),
                                            displayedComponents: .hourAndMinute
                                        )
                                        .labelsHidden()
                                        .tint(Color.App.speaking)
                                    }
                                    .padding(.horizontal, Spacing.md)
                                    .padding(.vertical, Spacing.md)
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                                }
                            }
                        }

                        Spacer(minLength: Spacing.xxl)
                    }
                    .padding(.horizontal, Spacing.md)
                }
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = SettingsViewModel(modelContext: modelContext)
            }
            ScreenLogger.log("SettingsView")
        }
    }
}

// MARK: - Settings Section Card

/// Wrapper card cho mỗi section trong Settings.
struct SettingsSectionView<Content: View>: View {
    let titleKey: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(titleKey)
                .localized(titleKey)
                .font(.titleSM)
                .foregroundColor(Color.App.textSecondary)
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.md)

            VStack(spacing: 0) {
                content()
            }
            .background(Color.Surface.card)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.md))
            .cardStyle()
        }
    }
}
```

- [ ] **Step 2: Commit**

```bash
git add "English All-skills Gym/Views/Settings/SettingsView.swift"
git commit -m "feat(settings): add SettingsView with language picker and reminder toggle"
```

---

## Task 7: Cập nhật MainTabView

**File:** `Views/Home/MainTabView.swift`

Thay thế stub `SettingsView` (dòng 40–63) bằng real view.

- [ ] **Step 1: Thay stub SettingsView trong MainTabView**

Thay toàn bộ struct `SettingsView` (dòng 40–63) bằng:

```swift
struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SettingsViewModel?

    var body: some View {
        RealSettingsView(viewModel: viewModel ?? SettingsViewModel(modelContext: modelContext))
            .onAppear {
                if viewModel == nil {
                    viewModel = SettingsViewModel(modelContext: modelContext)
                }
            }
    }
}
```

- [ ] **Step 2: Đổi tên stub cũ thành `RealSettingsView`**

Trong file `Views/Settings/SettingsView.swift`, đổi `struct SettingsView` → `struct RealSettingsView`. Giữ nguyên phần `Preview` của `SettingsView` trong `MainTabView.swift` hoặc xoá nó.

- [ ] **Step 3: Commit**

```bash
git add "English All-skills Gym/Views/Home/MainTabView.swift" "English All-skills Gym/Views/Settings/SettingsView.swift"
git commit -m "refactor(settings): integrate real SettingsView into MainTabView"
```

---

## Task 8: Cập nhật EnglishGymApp.swift (inject locale env)

**File:** `Core/EnglishGymApp.swift`

- [ ] **Step 1: Thêm `.withAppLocale()` vào MainTabView trong body**

Thay:
```swift
WindowGroup {
    MainTabView()
}
```

Bằng:
```swift
WindowGroup {
    MainTabView()
        .withAppLocale()
}
```

- [ ] **Step 2: Commit**

```bash
git add "English All-skills Gym/Core/EnglishGymApp.swift"
git commit -m "feat(settings): inject appLocale environment from LocalizationManager"
```

---

## Task 9: Cập nhật Info.plist (thêm usage description)

**File:** `English-All-skills-Gym-Info.plist` (nằm ngoài thư mục nguồn)

- [ ] **Step 1: Thêm usage description**

Thay:
```xml
<dict/>
```

Bằng:
```xml
<dict>
    <key>NSUserNotificationsUsageDescription</key>
    <string>English Gym sử dụng thông báo để nhắc bạn luyện tập tiếng Anh mỗi ngày.</string>
</dict>
```

- [ ] **Step 2: Commit**

```bash
git add "English-All-skills-Gym-Info.plist"
git commit -m "feat(settings): add NSUserNotificationsUsageDescription to Info.plist"
```

---

## Task 10: Verify Build

- [ ] **Step 1: Chạy build**

```bash
cd "/Users/MAC/Desktop/ProjectEnglihs/English All-skills Gym"
xcodebuild -project "English All-skills Gym.xcodeproj" \
  -scheme "English All-skills Gym" \
  -configuration Debug build 2>&1 | tail -30
```

Expected: **BUILD SUCCEEDED**

Nếu lỗi liên quan đến file path hoặc resource bundle, cần kiểm tra lại cách Xcode nhận diện JSON files trong subdirectory. Có thể cần add vào project.pbxproj nếu không tự động nhận.

---

## Task 11: Final Review Checklist

- [ ] Chạy app trên simulator → tab Settings hiển thị đúng
- [ ] Chuyển ngôn ngữ EN → UI label thay đổi
- [ ] Chuyển ngôn ngữ VI → UI label thay đổi
- [ ] Bật toggle reminder → hệ thống xin permission → notification được schedule
- [ ] Tắt toggle reminder → notification bị huỷ
- [ ] Đổi time picker khi enabled → notification reschedule đúng giờ mới
