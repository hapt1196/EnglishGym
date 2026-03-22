# Vocabulary UI Refactor — Design Specification

## 1. Overview & Goals

Refactor to the "Cognitive Sanctuary" design system across all 3 Vocabulary module screens:
`VocabDeckDashboardView`, `VocabularyPracticeView`, `VocabWordListView`.

**Design system tokens** (already implemented in `AppColors.swift`):
- Vocabulary skill color: `#FFCC00`
- Surface hierarchy: `Surface.base` → `Surface.containerLow` → `Surface.card`
- Typography: `Font.headlineLG`, `Font.bodyLG`, `Font.labelMD`...
- Spacing: `Spacing.xs` through `Spacing.xxxl` (8pt grid)
- CornerRadius: `CornerRadius.xl = 24` for main cards
- Shadow: `AppShadow.floating` for CTAs, `AppShadow.card` for cards

**What stays the same:**
- `VocabularyViewModel` logic (4-step SM-2 drill, queue generation, scoring)
- SwiftData models and seeding
- Navigation entry points
- Fail state overlay (separate screen) — just style update
- Session complete overlay — just style update

---

## 2. Shared Component Library

**File:** `Views/Vocabulary/VocabComponents.swift`

### VocabNavBar

Top navigation bar with glassmorphism effect.
- Background: `Color.Surface.base.opacity(0.80)` with `.ultraThinMaterial` blur overlay
- Left: User avatar circle (40×40, `Surface.containerHigh` bg) + bold title text
- Right: Settings icon (`gearshape.fill`, `textSecondary`)
- Border top: `outlineVariant` at 10% opacity (ghost border rule)
- Safe area handling: respects top safe area

```swift
struct VocabNavBar: View {
    let title: String
    var avatarImageName: String? = nil
    var showSettings: Bool = true
    var onBack: (() -> Void)? = nil
}
```

### VocabStepProgress

Session progress indicator — "Step N of Total" with animated bar.
- Top label: "Step N of Total" in `labelMD`, uppercase, skill color
- Bottom label: step name (e.g. "Muscle Memory") in `labelMD`, `textSecondary`
- Progress bar: `Surface.containerHigh` track, skill color fill, 6pt height, rounded
- Animation: spring on progress change

```swift
struct VocabStepProgress: View {
    let currentStep: Int
    let totalSteps: Int
    let stepName: String
}
```

### VocabPrimaryButton

Main CTA button — vocabulary yellow with gradient and floating shadow.
- Background: `Color.App.vocabulary`
- Text: white, `labelLG`, bold
- Corner radius: `CornerRadius.xl` (24pt)
- Shadow: `AppShadow.floating`
- Icon: SF Symbol (right side or left)
- Active: scale 0.95, 200ms spring

```swift
struct VocabPrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
}
```

### VocabSecondaryButton

Secondary action button — subtle surface style.
- Background: `Surface.containerHigh`
- Text: `onSurface`, `labelLG`, semibold
- Corner radius: `CornerRadius.xl`
- Icon: left-aligned

```swift
struct VocabSecondaryButton: View {
    let title: String
    let icon: String
    let action: () -> Void
}
```

### VocabStatBadge

Small metric card for asymmetric bento clusters (Word Root, Mastery).
- Background: `Surface.containerLow`
- Corner radius: `CornerRadius.lg` (16pt)
- Label: `labelSM`, uppercase, `outline` color
- Value: `bodyMD`, semibold, italic for root, normal for mastery

```swift
struct VocabStatBadge: View {
    let label: String
    let value: String
}
```

### VocabGlassInput

Premium text input field — no-line design.
- Background: `Surface.card`
- Padding: 24pt (5 units)
- Font: `Font.system(size: 20, weight: .semibold)`, `textPrimary`
- Placeholder: `textSecondary` opacity 50%
- No border — rely on tonal shift (white on `#f3f3f8`)
- Focus ring: 4pt `vocabulary.opacity(0.10)` via `.focusEffect(.highlight)`
- Hint button overlay (right side, `Surface.containerLow` circle)

```swift
struct VocabGlassInput: View {
    @Binding var text: String
    let placeholder: String
    var hintAction: (() -> Void)? = nil
}
```

---

## 3. VocabularyPracticeView — Refactor

**File:** `Views/Vocabulary/VocabularyPracticeView.swift`

### Layout Structure

```
VocabNavBar (title: "Vocabulary", showBack: true)
VocabStepProgress (currentStep, totalSteps, stepName)
ScrollView
  VStack(spacing: Spacing.xl)
    VocabWordCard (word, partOfSpeech, hint)
    VocabGlassInput (text bound to viewModel.currentInput)
    VocabSecondaryButton ("Listen", "speaker.wave.3.fill")
    HStack (VocabStatBadge × 2)
VocabPrimaryButton ("Check", "done_all")  ← sticky bottom
```

### VocabWordCard (inline, not in VocabComponents)

Editorial definition block — not a separate file.
- Part-of-speech pill: `primaryFixed` bg, `onPrimaryFixed` text, `labelSM`, uppercase, rounded-full
- Word definition: `headlineLG`, `textPrimary`, tight tracking
- Hint line: `lightbulb.fill` icon + italic text, `textSecondary`
- No card background — text sits directly on page background
- Corner radius: none

### VocabContextCard (inline)

Context sentence display.
- Background: `Surface.containerLow`
- Corner radius: `CornerRadius.xl`
- Padding: 24pt
- Quote icon: `format_quote` SF Symbol, `textSecondary`, 10% opacity, top-right corner
- Sentence text: `Font.titleLG`, `textPrimary`, with underlined blank `underline + vocabulary/30 color`
- Font size: 20pt (Body-LG equivalent)

### Input + Button Row

- `VocabGlassInput` bound to `viewModel.currentInput`
- Hint button overlay: circle, `lightbulb` icon, shows meaning as hint
- `VocabSecondaryButton` "Listen" plays TTS
- `VocabPrimaryButton` "Check" — only shown when input is non-empty

### Fail State

**Keep as overlay (separate view)**, just update styling:
- Icon: `xmark.circle.fill`, `Color.App.error`, 80pt
- Card: `Surface.card`, `CornerRadius.xl`, shadow `AppShadow.card`
- "Correct answer" card: `Surface.containerLow`, `CornerRadius.xl`
- Continue button: `VocabPrimaryButton` with `Color.App.error`

### Session Complete

**Keep as overlay**, just update styling:
- Icon: `checkmark.seal.fill`, `vocabulary` yellow, 80pt
- `VocabPrimaryButton` "Return" dismisses

---

## 4. VocabDeckDashboardView — Refactor

**File:** `Views/Vocabulary/VocabDeckDashboardView.swift`

### Layout Structure

```
VocabNavBar (title: "Vocabulary", showBack: true)
ScrollView
  VStack(alignment: .leading, spacing: Spacing.xl)
    Title block: "BỘ TỪ VỰNG" + lesson title
    WorkoutPerformanceCard (style updated)
    VocabularyInventoryPreview (style updated)
Spacer bottom
VocabPrimaryButton "Bắt đầu Ôn tập" — sticky bottom
```

### WorkoutPerformanceCard — Style Updates

- Card: `Surface.card`, `CornerRadius.xl`, shadow `AppShadow.card`
- Mastered ring: `vocabulary` color track on `Surface.containerHigh`
- StateMetric sub-cards: `Surface.containerLow` bg, `CornerRadius.md`, no divider lines
- Title "TIẾN ĐỘ TỪ VỰNG": `labelSM`, uppercase, `textSecondary`
- Metric values: `vocabulary` color for mastered count

### VocabularyInventoryPreview — Style Updates

- Section: no divider lines, use `Spacing.md` vertical gaps
- WordRowItem: white `Surface.card`, `CornerRadius.lg`, no bottom border
- "Xem tất cả" link: `vocabulary` accent color

### Start Button

`VocabPrimaryButton` with "play.circle.fill" icon + "Bắt đầu Ôn tập" + subtitle "N từ cần học hôm nay"
Shadow: `AppShadow.floating` using `vocabulary.opacity(0.30)`

---

## 5. VocabWordListView — Refactor

**File:** `Views/Vocabulary/VocabWordListView.swift`

### Layout Structure

```
VocabNavBar (title: "Inventory", showBack: true)
ScrollView
  VStack(spacing: Spacing.md)
    Search bar: glassmorphism style, `Surface.containerLow`
    "N words" + Sort label
    LazyVStack(spacing: Spacing.sm)
      WordListItem × N
```

### Search Bar — New Style

- Background: `Surface.containerLow`, `CornerRadius.lg`
- No 1px border
- Icon: `magnifyingglass`, `textSecondary`
- Placeholder text: "Search words or meanings", `textSecondary`

### WordListItem — Style Updates

- Background: `Surface.card`, `CornerRadius.lg`
- No bottom divider line — items separated by `Spacing.sm` gap
- Word text: `headlineMD` (24pt, bold), `textPrimary`
- IPA + meaning: `bodySM`, `textSecondary`
- Speaker button: `vocabularyContainer` bg, `vocabulary` icon

---

## 6. Design Rules Applied

- **No 1px solid borders** — use tonal surface shifts instead
- **24px corner radius** for all main containers
- **No pure black text** — use `Color.App.textPrimary` (`#1a1c1f`)
- **No divider lines** between list items — use vertical spacing
- **Left-aligned headers**, right-aligned metadata
- **Generous white space** — `Spacing.xl` minimum between sections
- **SF Symbols** with `.semibold` weight for icons
- **Shadow**: diffuse, low opacity — `AppShadow.floating` for CTAs

---

## 7. Files Summary

| File | Action | Change |
|------|--------|--------|
| `Views/Vocabulary/VocabComponents.swift` | **Create** | 6 shared components |
| `Views/Vocabulary/VocabularyPracticeView.swift` | **Update** | Full UI rewrite |
| `Views/Vocabulary/VocabDeckDashboardView.swift` | **Update** | Style updates |
| `Views/Vocabulary/VocabWordListView.swift` | **Update** | Style updates |
| `ViewModels/VocabularyViewModel.swift` | No change | — |
| `Resources/Colors/AppColors.swift` | No change | Already has all tokens |
