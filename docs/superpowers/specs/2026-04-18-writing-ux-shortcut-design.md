# Writing UX Shortcut — Design Spec

**Date:** 2026-04-18
**Status:** Draft
**Author:** Claude

---

## 1. Problem

Luồng vào bài tập Writing quá dài:

```
Home → SkillCategoriesView → WritingModuleEntryView → WritingTopicDetailView → WritingDrillView
  (5 màn hình từ Home, trong khi Vocabulary chỉ 2)
```

Đặc biệt:
- `SkillCategoriesView` cho Writing chỉ chứa **1 card duy nhất** → không cần thiết
- `WritingTopicDetailView` lặp lại thông tin đã có → gộp được

---

## 2. Goals

1. Giảm luồng từ **5 → 3 thao tác** (Home → Module → Drill)
2. Thêm **Quick Start 1-tap** cho người muốn luyện nhanh
3. Không phá vỡ luồng module khác

---

## 3. Changes

### 3.1 `HomeView.swift` — Điều hướng Writing trực tiếp

**Trước:**
```swift
NavigationLink(destination: SkillCategoriesView(skill: .writing))
```

**Sau:**
```swift
NavigationLink(destination: WritingModuleEntryView())
```

→ Xóa bước `SkillCategoriesView` với Writing.

### 3.2 `WritingModuleEntryView.swift` — Gộp Topic + Exercise

Thay đổi:

**(a) Quick Start Button** — gắn ngay trên danh sách topic cards

- Nút lớn màu Writing, góc trên danh sách
- Tap → nhảy thẳng vào bài tập đầu tiên của topic đầu tiên
- Text: `"writing.quickStart".localized()` = "Bắt đầu ngay"

**(b) Topic cards mở rộng** — khi tap, hiện exercises inline

- Thay `NavigationLink(destination: WritingTopicDetailView(...))`
- Bằng `NavigationLink(destination: ExerciseListView(topic: topic))`
  - Hoặc gộp exercise list trực tiếp trong `WritingModuleEntryView` bằng `@State` để toggle

**(c) Xóa `WritingTopicDetailView.swift`**

- File không còn cần thiết sau khi gộp

**(d) `WritingDataSeedingService`**

- Giữ nguyên, vẫn cung cấp `loadTopics()` và `loadExercise(id:)`

### 3.3 Navigation Flow Mới

```
Home (6 skill cards)
  └─ WritingModuleEntryView
      ├─ [Quick Start] → WritingDrillView (bài đầu)
      └─ Topic Card tap → ExerciseListView (inline expansion)
          └─ Exercise tap → WritingDrillView
```

---

## 4. Components

### 4.1 QuickStartButton
- `Text("writing.quickStart".localized())`
- Font: `.headline`, màu trắng trên nền `Color.App.writing`
- Icon: `play.fill`
- Padding: `16pt vertical`
- Corner radius: `16pt`
- Shadow nhẹ

### 4.2 ExerciseListView (tái sử dụng từ WritingTopicDetailView)
- Hiện tại: `ExerciseRowView` đã có trong `WritingTopicDetailView`
- Cần extract ra thành component độc lập
- Props: `topic: WritingTopic`, `colorHex: String`, `onSelect: (WritingExercise) -> Void`

### 4.3 WritingTopicCard (cải tiến)
- Thêm icon chevron cho biết card có thể mở rộng
- Khi tapped → expand/collapse exercise list ngay bên dưới
- Animation: `.animation(.spring, value: isExpanded)`

---

## 5. Implementation Notes

- `WritingTopicDetailView.swift` → **xóa** sau khi migrate xong
- `WritingModuleEntryView` cần thêm `@State private var expandedTopicID: String?`
- Thêm localization key: `"writing.quickStart" = "Bắt đầu ngay"`
- Không thay đổi `WritingDrillView`, `WritingDrillViewModel`, data models
- Các module khác (Listening, Reading, etc.) **không bị ảnh hưởng**

---

## 6. Out of Scope

- Thay đổi luồng Listening / Reading / Vocabulary
- Thêm tính năng "Continue last exercise" (có thể làm sau)
- Thay đổi data model hoặc seeding logic
