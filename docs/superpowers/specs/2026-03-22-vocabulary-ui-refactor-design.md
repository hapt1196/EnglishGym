# Vocabulary UI Refactor — Design Specification

## 1. Overview & Goals

Refactor to the "Cognitive Sanctuary" design system across all 3 Vocabulary module screens:
`VocabDeckDashboardView`, `VocabularyPracticeView`, `VocabWordListView`.

**Design system tokens** (already implemented in `AppColors.swift`):
- Vocabulary skill color: `Color.App.vocabulary` (`#FFCC00`)
- Surface hierarchy: `Color.Surface.base` → `Color.Surface.containerLow` → `Color.Surface.card`
- Typography: `Font.headlineLG`, `Font.bodyLG`, `Font.labelMD`... (always use design tokens, never raw `.system()`)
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
- Left: back chevron icon + title text (both in same tap area) OR avatar circle (40×40) + title text — determined by `showBackButton` Bool
- Right: Settings icon (`gearshape.fill`, `Color.App.textSecondary`) if `showSettings == true`, else hidden
- Border top: `Color.App.outlineVariant` (ghost border rule)
- Safe area handling: respects top safe area; content below nav bar starts below safe area

```swift
struct VocabNavBar: View {
    let title: String
    var showBackButton: Bool = false
    var onBack: (() -> Void)? = nil
    var showSettings: Bool = false
    var onSettings: (() -> Void)? = nil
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
- Text: white, `Font.labelLG`, bold
- Corner radius: `CornerRadius.xl` (24pt)
- Shadow: `AppShadow.floating`
- Icon: SF Symbol rendered on the **left** of the title
- Active: scale 0.95, 200ms spring
- `isEnabled: Bool` — when false, 50% opacity, no tap action

```swift
struct VocabPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var isEnabled: Bool = true
    let action: () -> Void
}
```

### VocabSecondaryButton

Secondary action button — subtle surface style.
- Background: `Color.Surface.containerHigh`
- Text: `Color.App.textPrimary`, `Font.labelLG`, semibold
- Corner radius: `CornerRadius.xl`
- Icon: left-aligned, `Font.labelLG` size

```swift
struct VocabSecondaryButton: View {
    let title: String
    let icon: String
    var isEnabled: Bool = true
    let action: () -> Void
}
```

### VocabStatBadge

Small metric card for asymmetric bento clusters (Word Root, Mastery).
- Background: `Color.Surface.containerLow`
- Corner radius: `CornerRadius.lg` (16pt)
- Label: `Font.labelSM`, uppercase, `Color.App.textSecondary`
- Value: `Font.bodyMD`, semibold — italic if `style == .root`, normal otherwise

```swift
struct VocabStatBadge: View {
    let label: String
    let value: String
    var style: Style = .normal

    enum Style { case root, normal }
}
```

### VocabGlassInput

Premium text input field — no-line design.
- Background: `Color.Surface.card`
- Padding: 24pt
- Font: `Font.titleLG`, `Color.App.textPrimary`
- Placeholder: `Color.App.textSecondary.opacity(0.5)`
- No persistent border — rely on tonal shift (white on `#f3f3f8`)
- Focus ring: on focus, draw a 4pt rounded-rectangle stroke overlay in `Color.App.vocabulary.opacity(0.10)` using `@FocusState` + `@State var isFocused: Bool`. Do NOT use `.focusEffect(.highlight)` — that applies a system accent-color highlight, not the vocabulary color.
- Hint button overlay (right side): `Color.Surface.containerLow` circle with `lightbulb` icon, `hintAction` shows the word's meaning
- Keyboard config (caller sets via `.keyboardType`, `.textInputAutocapitalization`, `.submitLabel`)

```swift
struct VocabGlassInput: View {
    @Binding var text: String
    let placeholder: String
    @Bindable var isFocused: FocusState<Bool>.Binding
    var hintAction: (() -> Void)? = nil
    // Caller sets keyboardType, autocapitalization, submitLabel
}
```

---

## 3. VocabularyPracticeView — Refactor

**File:** `Views/Vocabulary/VocabularyPracticeView.swift`

### Step Architecture

The `VocabularyViewModel` generates 4 task types per word: `.recognition`, `.muscleMemory`, `.dictation`, `.context`. These are rendered by **4 separate inline step views** (not a single unified layout). This preserves the distinct interaction pattern of each step.

| Step | View | Interaction |
|------|------|-------------|
| `.recognition` | `RecognitionStepView` | Multiple-choice buttons (tap, no text input) |
| `.muscleMemory` | `MuscleMemoryStepView` | `VocabGlassInput` → type the word |
| `.dictation` | `DictationStepView` | `VocabGlassInput` + TTS audio → type what you hear |
| `.context` | `ContextStepView` | `VocabGlassInput` → fill the blank |

### Layout Structure (shared outer shell for all steps)

```
VocabNavBar (title: "Vocabulary", showBackButton: true, onBack: { dismiss() })
VocabStepProgress (currentStep: viewModel.currentIndex + 1, totalSteps: viewModel.queue.count, stepName)
ScrollView + VStack(spacing: Spacing.xl)
  [Step-specific content — see step views below]
VocabPrimaryButton ("Kiểm tra") ← sticky bottom (hidden on recognition step)
```

### RecognitionStepView (inline)

- Part-of-speech pill: `Color.App.vocabulary.opacity(0.15)` bg, `Color.App.vocabulary` text, `Font.labelSM`, uppercase, rounded-full
- Word text: `Font.headlineLG`, `Color.App.textPrimary`
- IPA: `Font.system(size: 16, design: .monospaced)`, `Color.App.textSecondary`
- Hint text: `lightbulb.fill` icon + italic meaning hint, `Color.App.textSecondary`
- 4 answer buttons: `Color.Surface.card` bg, `CornerRadius.lg`, shadow `AppShadow.small`
  - On tap: haptic feedback (`.impact(style: .light)`), immediately call `viewModel.submitAnswer()`
  - Correct answer highlighted green, wrong answer highlighted red, then auto-advance

### MuscleMemoryStepView (inline)

- Meaning text: `Font.headlineMD`, `Color.App.textPrimary`
- `VocabGlassInput` bound to `viewModel.currentInput`
  - `.textInputAutocapitalization(.never)`, `.autocorrectionDisabled()`
  - On appear: `isFocused = true`
- `VocabPrimaryButton` "Kiểm tra": shown only when `!viewModel.currentInput.isEmpty`

### DictationStepView (inline)

- Speaker button: large circle (100pt outer ring `vocabulary.opacity(0.1)`, 72pt inner circle `Color.App.vocabulary`), `speaker.wave.3.fill` icon 32pt white
  - Tapping plays TTS + haptic `.impact(style: .medium)`
  - **Audio auto-plays on `onAppear`** (no user action needed)
- `VocabGlassInput` bound to `viewModel.currentInput`
  - `.keyboardType(.asciiCapable)`, `.textInputAutocapitalization(.never)`, `.autocorrectionDisabled()`
  - `.submitLabel(.done)`

### ContextStepView (inline)

- Sentence display: `VocabContextCard` (see below)
- `VocabGlassInput` bound to `viewModel.currentInput`
- Hint: `Text("Gợi ý: \(task.word.meaning)")`, `Font.bodySM`, `Color.App.textSecondary`

### VocabContextCard (inline)

- Background: `Color.Surface.containerLow`
- Corner radius: `CornerRadius.xl`
- Padding: 24pt
- Quote icon: `format_quote` SF Symbol, `Color.App.textSecondary`, 10% opacity, top-right corner
- Sentence text: `Font.titleLG`, `Color.App.textPrimary`, underlined blank in `Color.App.vocabulary.opacity(0.3)`

### Fail State Overlay (FailStateView)

**Keep as separate overlay screen**, update styling only:
- Background: `Color.Surface.base`
- Icon: `xmark.circle.fill`, `Color.App.accentRed`, 80pt
- "Chưa chính xác" title: `Font.headlineMD`, `Color.App.textPrimary`
- "Correct answer" card: `Color.Surface.containerLow`, `CornerRadius.xl`, padding 24pt
  - Word: `Font.headlineLG`, `Color.App.textPrimary`
  - Meaning: `Font.bodyMD`, `Color.App.textSecondary`
- Continue button: `VocabPrimaryButton` tinted `Color.App.accentRed` (via custom foreground), text "Đã hiểu"
  - Note: use `.foregroundStyle(Color.App.accentRed)` on the button — do NOT use `Color.App.error` which is the Grammar red

### Session Complete Overlay (SessionCompleteView)

**Keep as separate overlay screen**, update styling only:
- Icon: `checkmark.seal.fill`, `Color.App.vocabulary`, 80pt
- "Hoàn thành!" title: `Font.headlineMD`
- Subtitle: `Font.bodyMD`, `Color.App.textSecondary`
- Button: `VocabPrimaryButton` "Trở về" dismisses

### Empty / Loading States

- **Loading (queue empty, not finished):** Centered `ProgressView()` + "Đang tải dữ liệu..." in `Font.bodyMD`, `Color.App.textSecondary`
- **All mastered (queue empty after generation):** Show `SessionCompleteView` immediately — no special state needed since `isFinished = true` when queue is empty and session is complete

### VocabStepProgress — Step Name Localization

Step name string (e.g. "Muscle Memory") is provided by the **caller** (the view that uses `VocabStepProgress`), not localized inside the component. The caller maps `DrillStep` to a display string:

```swift
func stepDisplayName(for step: DrillStep) -> String {
    switch step {
    case .recognition: return "Recognition"
    case .muscleMemory: return "Muscle Memory"
    case .dictation:    return "Dictation"
    case .context:      return "Context"
    }
}
```

### Implementation Order

Implement files in this order — VocabComponents.swift is a prerequisite for all 3 views:

1. **`VocabComponents.swift`** — shared component library first
2. **`VocabularyPracticeView.swift`** — depends on VocabComponents
3. **`VocabDeckDashboardView.swift`** — depends on VocabComponents
4. **`VocabWordListView.swift`** — depends on VocabComponents

---

## 4. VocabDeckDashboardView — Refactor

**File:** `Views/Vocabulary/VocabDeckDashboardView.swift`

### Layout Structure

```
VocabNavBar (title: "Vocabulary", showBackButton: true, onBack: { dismiss() })
ScrollView
  VStack(alignment: .leading, spacing: Spacing.xl)
    Title block: "BỘ TỪ VỰNG" + lesson title
    WorkoutPerformanceCard (style updated)
    VocabularyInventoryPreview (style updated)
Spacer bottom
VocabStartButton — sticky bottom
```

### WorkoutPerformanceCard — Style Updates

- Card: `Color.Surface.card`, `CornerRadius.xl`, shadow `AppShadow.card`
- Mastered ring: `Color.App.vocabulary` track on `Color.Surface.containerHigh`
- StateMetric sub-cards: `Color.Surface.containerLow` bg, `CornerRadius.md`, no divider lines
- Title "TIẾN ĐỘ TỪ VỰNG": `Font.labelSM`, uppercase, `Color.App.textSecondary`
- Metric values: `Color.App.vocabulary` for mastered count

### VocabularyInventoryPreview — Style Updates

- Section: no divider lines, use `Spacing.md` vertical gaps
- WordRowItem: white `Color.Surface.card`, `CornerRadius.lg`, no bottom border
- "Xem tất cả" link: `Color.App.vocabulary`

### Start Button

`VocabPrimaryButton` with "play.circle.fill" icon + "Bắt đầu Ôn tập" + subtitle.
Subtitle logic:
- **N = 0 (all words mastered):** "Tất cả từ đã thuộc!" — button still enabled
- **N > 0:** "N từ cần học hôm nay"
Shadow: `AppShadow.floating` (black @ 6%) as defined in AppColors.swift — do NOT override with vocabulary color

---

## 5. VocabWordListView — Refactor

**File:** `Views/Vocabulary/VocabWordListView.swift`

### Layout Structure

```
VocabNavBar (title: "Inventory", showBackButton: true, onBack: { dismiss() })
ScrollView
  VStack(spacing: Spacing.md)
    Search bar: glassmorphism style, `Color.Surface.containerLow`
    "N words" + Sort label
    LazyVStack(spacing: Spacing.sm)
      WordListItem × N
```

### Search Bar — New Style

- Background: `Color.Surface.containerLow`, `CornerRadius.lg`
- No 1px border
- Icon: `magnifyingglass`, `Color.App.textSecondary`
- Placeholder text: "Search words or meanings", `Color.App.textSecondary`
- Sort options: "Newest", "A–Z", "Z–A" (default: "Newest"). Sort tap shows a `Menu` or `ActionSheet`.

### WordListItem — Style Updates

- Background: `Color.Surface.card`, `CornerRadius.lg`
- No bottom divider line — items separated by `Spacing.sm` gap
- Word text: `Font.headlineMD`, `Color.App.textPrimary`
- IPA + meaning: `Font.bodySM`, `Color.App.textSecondary`
- Speaker button: `Color.App.vocabularyContainer` bg, `Color.App.vocabulary` icon
- Tapping speaker: plays TTS for that word, haptic `.impact(style: .light)`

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
