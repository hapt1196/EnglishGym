# Plan: Dark Mode / Light Mode Support

## Problem
Màu sắc trong `AppColors.swift` được hardcode HEX cố định, không thay đổi theo dark/light mode. Khi bật dark mode, nền và chữ không đọc được.

## Changes

### 1. AppColors.swift — Sửa Color.Surface và Color.App

**Trước:**
```swift
extension Color {
    struct Surface {
        static let base = Color(hex: "#f9f9fe")
        static let containerLow = Color(hex: "#f3f3f8")
        static let card = Color.white
        static let containerHigh = Color(hex: "#ececf2")
        static let glass = Color.white.opacity(0.80)
    }
}

extension Color.App {
    static let textPrimary = Color(hex: "#1a1c1f")
    static let textSecondary = Color(hex: "#636366")
    static let textTertiary = Color(hex: "#8e8e93")
    static let background = Color.Surface.base
    static let surface = Color.Surface.card
    // ...
}
```

**Sau:**
```swift
extension Color {
    struct Surface {
        static let base = Color(uiColor: .systemBackground)
        static let containerLow = Color(uiColor: .secondarySystemBackground)
        static let card = Color(uiColor: .secondarySystemGroupedBackground)
        static let containerHigh = Color(uiColor: .tertiarySystemBackground)
        static let glass = Color(uiColor: .systemBackground).opacity(0.80)
    }
}

extension Color.App {
    static let textPrimary = Color(uiColor: .label)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    static let textTertiary = Color(uiColor: .tertiaryLabel)
    static let background = Color.Surface.base
    static let surface = Color.Surface.card
    // Giữ nguyên skill colors (speaking, listening, reading, writing, grammar, vocabulary)
    // Giữ nguyên accent colors (success, warning, error, info)
    // Giữ nguyên flashcard state colors
    // Giữ nguyên neutral colors
}
```

### 2. CardStyle Modifier

Sửa `CardStyle` modifier sử dụng `Color.App.surface` thay vì hardcode:

**Trước:**
```swift
func body(content: Content) -> some View {
    content
        .padding(padding)
        .background(Color.App.surface)  // Không tự đổi theo dark mode
        .cornerRadius(radius)
        // ...
}
```

**Sau:**
```swift
func body(content: Content) -> some View {
    content
        .padding(padding)
        .background(Color.Surface.card)  // Tự động đổi theo dark mode
        .cornerRadius(radius)
        // ...
}
```

### 3. AppShadow

Sửa shadow opacity cho dark mode:

**Trước:**
```swift
struct AppShadow {
    static let card = (color: Color.black.opacity(0.04), radius: CGFloat(12), x: CGFloat(0), y: CGFloat(8))
    static let small = (color: Color.black.opacity(0.03), radius: CGFloat(8), x: CGFloat(0), y: CGFloat(4))
    static let floating = (color: Color.black.opacity(0.06), radius: CGFloat(32), x: CGFloat(0), y: CGFloat(12))
}
```

**Sau:**
```swift
struct AppShadow {
    static let card = (color: Color.black.opacity(0.08), radius: CGFloat(12), x: CGFloat(0), y: CGFloat(8))
    static let small = (color: Color.black.opacity(0.06), radius: CGFloat(8), x: CGFloat(0), y: CGFloat(4))
    static let floating = (color: Color.black.opacity(0.12), radius: CGFloat(32), x: CGFloat(0), y: CGFloat(12))
}
```

### 4. foregroundColor → foregroundStyle

Theo Swift best practices, nên dùng `.foregroundStyle()` thay vì `.foregroundColor()`.

**Ưu tiên P2 — Có thể làm sau nếu cần.**

---

## Files Affected
- `English All-skills Gym/Resources/Colors/AppColors.swift`

## Không cần sửa
- Skill colors (speaking, listening, reading, writing, grammar, vocabulary) — đây là màu thương hiệu, giữ nguyên
- Accent colors (success, warning, error, info) — giữ nguyên vì là màu trạng thái
- Flashcard state colors — giữ nguyên
