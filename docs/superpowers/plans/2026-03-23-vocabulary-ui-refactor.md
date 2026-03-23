# Vocabulary UI Refactor — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Refactor all 3 Vocabulary module views (`VocabDeckDashboardView`, `VocabularyPracticeView`, `VocabWordListView`) to the "Cognitive Sanctuary" design system. Create shared component library first.

**Architecture:** 4-file change: create `VocabComponents.swift` (6 shared components), then refactor 3 views. `VocabularyViewModel` is untouched. Design tokens all pre-defined in `AppColors.swift`.

**Tech Stack:** SwiftUI, SwiftData, `@Observable`, `@FocusState`, `.ultraThinMaterial`

**Base directory:** `/Users/MAC/Desktop/ProjectEnglihs/English All-skills Gym/English All-skills Gym`

---

## File Map

| File | Action | Responsibility |
|------|--------|----------------|
| `Views/Vocabulary/VocabComponents.swift` | **Create** | 6 shared components |
| `Views/Vocabulary/VocabularyPracticeView.swift` | **Update** | Full UI rewrite using components |
| `Views/Vocabulary/VocabDeckDashboardView.swift` | **Update** | Style updates using components |
| `Views/Vocabulary/VocabWordListView.swift` | **Update** | Style updates using components |
| `ViewModels/VocabularyViewModel.swift` | No change | — |

---

## Task 1: Create VocabComponents.swift

**File:** `Views/Vocabulary/VocabComponents.swift` (create from scratch)

**Refs:** `AppColors.swift`, spec §2

- [ ] **Step 1: Write VocabNavBar**

```swift
import SwiftUI

// MARK: - VocabNavBar

struct VocabNavBar: View {
    let title: String
    var showBackButton: Bool = false
    var onBack: (() -> Void)? = nil
    var showSettings: Bool = false
    var onSettings: (() -> Void)? = nil

    var body: some View {
        ZStack {
            // Glassmorphism: material blur over tinted background
            Color.Surface.base.opacity(0.80)
            Rectangle()
                .fill(.ultraThinMaterial)

            HStack {
                if showBackButton {
                    Button(action: { onBack?() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text(title)
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(Color.App.textPrimary)
                    }
                    .buttonStyle(.plain)
                } else {
                    HStack(spacing: Spacing.sm) {
                        // Avatar circle
                        Circle()
                            .fill(Color.Surface.containerHigh)
                            .frame(width: 40, height: 40)
                            .overlay {
                                Image(systemName: "person.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color.App.textSecondary)
                            }

                        Text(title)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)
                    }
                }

                Spacer()

                if showSettings {
                    Button(action: { onSettings?() }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color.App.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
        }
        .frame(height: 56)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.App.outlineVariant)
                .frame(height: 0.5)
        }
    }
}
```

- [ ] **Step 2: Write VocabStepProgress**

```swift
// MARK: - VocabStepProgress

struct VocabStepProgress: View {
    let currentStep: Int
    let totalSteps: Int
    let stepName: String

    private var progress: CGFloat {
        guard totalSteps > 0 else { return 0 }
        return CGFloat(currentStep - 1) / CGFloat(totalSteps)
    }

    var body: some View {
        VStack(spacing: Spacing.xs) {
            HStack {
                Text("Step \(currentStep) of \(totalSteps)")
                    .font(.labelMD)
                    .foregroundColor(Color.App.vocabulary)
                    .textCase(.uppercase)
                Spacer()
                Text(stepName)
                    .font(.labelMD)
                    .foregroundColor(Color.App.textSecondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.Surface.containerHigh)
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.App.vocabulary)
                        .frame(width: geo.size.width * progress, height: 6)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: progress)
                }
            }
            .frame(height: 6)
        }
        .padding(.horizontal, Spacing.lg)
    }
}
```

- [ ] **Step 3: Write VocabPrimaryButton**

```swift
// MARK: - VocabPrimaryButton

struct VocabPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                }
                Text(title)
                    .font(.labelLG)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.lg - 4)
            .background(Color.App.vocabulary)
            .cornerRadius(CornerRadius.xl)
            .shadow(
                color: AppShadow.floating.color,
                radius: AppShadow.floating.radius,
                x: AppShadow.floating.x,
                y: AppShadow.floating.y
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.5)
    }
}

// MARK: - Scale Button Style

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
```

- [ ] **Step 4: Write VocabSecondaryButton**

```swift
// MARK: - VocabSecondaryButton

struct VocabSecondaryButton: View {
    let title: String
    let icon: String
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.labelLG)
            }
            .foregroundColor(Color.App.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.lg - 4)
            .background(Color.Surface.containerHigh)
            .cornerRadius(CornerRadius.xl)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.5)
    }
}
```

- [ ] **Step 5: Write VocabStatBadge**

```swift
// MARK: - VocabStatBadge

struct VocabStatBadge: View {
    let label: String
    let value: String
    var style: Style = .normal

    enum Style { case root, normal }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(label)
                .font(.labelSM)
                .foregroundColor(Color.App.textSecondary)
                .textCase(.uppercase)

            Text(value)
                .font(.bodyMD)
                .fontWeight(.semibold)
                .italic(style == .root)
                .foregroundColor(Color.App.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.sm)
        .background(Color.Surface.containerLow)
        .cornerRadius(CornerRadius.lg)
    }
}
```

- [ ] **Step 6: Write VocabGlassInput**

```swift
// MARK: - VocabGlassInput

struct VocabGlassInput: View {
    @Binding var text: String
    let placeholder: String
    var isFocused: FocusState<Bool>.Binding  // no @Bindable — Binding<Bool> is not @Observable
    var hintAction: (() -> Void)? = nil

    var body: some View {
        ZStack(alignment: .trailing) {
            TextField("", text: $text)
                .font(.titleLG)
                .foregroundColor(Color.App.textPrimary)
                .padding(Spacing.lg)
                .padding(.trailing, hintAction != nil ? 56 : Spacing.lg)
                .background(Color.Surface.card)
                .cornerRadius(CornerRadius.xl)
                .overlay(alignment: .center) {
                    if isFocused.wrappedValue {
                        RoundedRectangle(cornerRadius: CornerRadius.xl)
                            .stroke(Color.App.vocabulary.opacity(0.10), lineWidth: 4)
                    }
                }
                .overlay(alignment: .leading) {
                    if text.isEmpty {
                        Text(placeholder)
                            .font(.titleLG)
                            .foregroundColor(Color.App.textSecondary.opacity(0.5))
                            .padding(.leading, Spacing.lg + 4)
                            .allowsHitTesting(false)
                    }
                }

            if hintAction != nil {
                Button(action: { hintAction?() }) {
                    ZStack {
                        Circle()
                            .fill(Color.Surface.containerLow)
                            .frame(width: 40, height: 40)

                        Image(systemName: "lightbulb")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.App.textSecondary)
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                .padding(.trailing, Spacing.sm)
            }
        }
    }
}
```

- [ ] **Step 7: Verify build compiles**

Run: `xcodebuild -project "English All-skills Gym.xcodeproj" -scheme "English All-skills Gym" -configuration Debug build -destination 'platform=iOS Simulator,name=iPhone 16' 2>&1 | grep -E "(error:|warning:.*VocabComponents|BUILD)" | head -20`

Expected: No VocabComponents errors. Warnings acceptable.

- [ ] **Step 8: Commit**

```bash
git add "Views/Vocabulary/VocabComponents.swift"
git commit -m "feat(vocab): add VocabComponents shared library — 6 reusable components

VocabNavBar: glassmorphism top bar with backdrop blur
VocabStepProgress: Step N of Total progress indicator
VocabPrimaryButton: vocabulary yellow CTA with floating shadow
VocabSecondaryButton: subtle surface-style button
VocabStatBadge: bento metric card for root/mastery stats
VocabGlassInput: no-line input with vocabulary focus ring

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>"
```

---

## Task 2: Refactor VocabularyPracticeView

**File:** `Views/Vocabulary/VocabularyPracticeView.swift` (replace existing)

**Refs:** spec §3, current `VocabularyPracticeView.swift`, `VocabComponents.swift`

- [ ] **Step 1: Add helper function at top of file**

```swift
private func stepDisplayName(for step: DrillStep) -> String {
    switch step {
    case .recognition: return "Recognition"
    case .muscleMemory: return "Muscle Memory"
    case .dictation:    return "Dictation"
    case .context:      return "Context"
    }
}
```

- [ ] **Step 2: Replace outer shell — NavBar + StepProgress**

Replace the old `HStack` nav bar + progress bar block with:

```swift
VocabNavBar(
    title: "Vocabulary",
    showBackButton: true,
    onBack: { dismiss() }
)

VocabStepProgress(
    currentStep: viewModel.currentIndex + 1,
    totalSteps: viewModel.queue.count,
    stepName: stepDisplayName(for: task.step)
)
.padding(.top, Spacing.sm)
```

- [ ] **Step 3: Replace RecognitionStepView body**

Replace existing `RecognitionStepView` struct body with:
- Part-of-speech pill: `Color.App.vocabulary.opacity(0.15)` bg, `Color.App.vocabulary` text, `.labelSM`, rounded-full
- Word text: `.headlineLG`, `.textPrimary`
- IPA: `.system(size: 16, design: .monospaced)`, `.textSecondary`
- Hint: `lightbulb.fill` + italic meaning, `.textSecondary`
- 4 answer buttons: `.Surface.card`, `.lg` radius, `AppShadow.small` — on tap haptic + `submitAnswer(isCorrect:)`

```swift
struct RecognitionStepView: View {
    let task: DrillTask
    let viewModel: VocabularyViewModel

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // Part-of-speech pill
            Text(task.word.partOfSpeech ?? "Word")
                .font(.labelSM)
                .foregroundColor(Color.App.vocabulary)
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, Spacing.xxs)
                .background(Color.App.vocabulary.opacity(0.15))
                .clipShape(Capsule())

            Text(task.word.word)
                .font(.headlineLG)
                .foregroundColor(Color.App.textPrimary)

            Text(task.word.ipa)
                .font(.system(size: 16, design: .monospaced))
                .foregroundColor(Color.App.textSecondary)

            // Hint
            HStack(spacing: Spacing.xs) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14, weight: .semibold))
                Text(task.word.meaning)
                    .font(.bodySM)
                    .italic()
            }
            .foregroundColor(Color.App.textSecondary)

            // Answer buttons
            VStack(spacing: Spacing.sm) {
                let options = [task.word.meaning, "độc đáo, hiếm có", "cổ xưa, lỗi thời", "phức tạp, khó hiểu"].shuffled()
                ForEach(options, id: \.self) { option in
                    Button {
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.impactOccurred()
                        viewModel.submitAnswer(isCorrect: option == task.word.meaning)
                    } label: {
                        Text(option)
                            .font(.bodyMD)
                            .fontWeight(.semibold)
                            .foregroundColor(Color.App.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(Spacing.md)
                            .background(Color.Surface.card)
                            .cornerRadius(CornerRadius.lg)
                            .shadow(
                                color: AppShadow.small.color,
                                radius: AppShadow.small.radius,
                                x: AppShadow.small.x,
                                y: AppShadow.small.y
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.top, Spacing.xl)
    }
}
```

- [ ] **Step 4: Replace MuscleMemoryStepView body**

Replace existing struct body with `VocabGlassInput`:

```swift
struct MuscleMemoryStepView: View {
    let task: DrillTask
    @Bindable var viewModel: VocabularyViewModel
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Text(task.word.meaning)
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)
                .multilineTextAlignment(.center)

            VocabGlassInput(
                text: $viewModel.currentInput,
                placeholder: "Nhập từ...",
                isFocused: isFocused
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .onAppear { isFocused.wrappedValue = true }
        }
        .padding(.top, Spacing.xl)
    }
}
```

- [ ] **Step 5: Replace DictationStepView body**

Replace with speaker button + `VocabGlassInput`:

```swift
struct DictationStepView: View {
    let task: DrillTask
    @Bindable var viewModel: VocabularyViewModel
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // Speaker button
            Button {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
                viewModel.playAudio(word: task.word.word)
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.App.vocabulary.opacity(0.1))
                        .frame(width: 100, height: 100)

                    Circle()
                        .fill(Color.App.vocabulary)
                        .frame(width: 72, height: 72)
                        .shadow(color: Color.App.vocabulary.opacity(0.3), radius: 10, x: 0, y: 6)

                    Image(systemName: "speaker.wave.3.fill")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .onAppear { viewModel.playAudio(word: task.word.word) }

            Text("Chạm để nghe")
                .font(.labelMD)
                .foregroundColor(Color.App.textSecondary)

            VocabGlassInput(
                text: $viewModel.currentInput,
                placeholder: "Bạn nghe được từ gì?",
                isFocused: isFocused
            )
            .keyboardType(.asciiCapable)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .onAppear { isFocused.wrappedValue = true }
        }
        .padding(.top, Spacing.xl)
    }
}
```

- [ ] **Step 6: Replace ContextStepView body**

Replace with `VocabContextCard` + `VocabGlassInput`:

```swift
struct VocabContextCard: View {
    let sentence: String

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Text(sentence)
                .font(.titleLG)
                .foregroundColor(Color.App.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "format_quote")
                .font(.system(size: 64, weight: .bold))
                .foregroundColor(Color.App.textSecondary.opacity(0.1))
                .offset(x: 8, y: -8)
        }
        .padding(Spacing.lg)
        .background(Color.Surface.containerLow)
        .cornerRadius(CornerRadius.xl)
    }
}

struct ContextStepView: View {
    let task: DrillTask
    @Bindable var viewModel: VocabularyViewModel
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        VStack(spacing: Spacing.lg) {
            let blanked = viewModel.getContextBlankedSentence(
                sentence: task.word.exampleSentence ?? "",
                targetWord: task.word.word
            )

            VocabContextCard(sentence: blanked.replacingOccurrences(of: "___", with: "______"))

            VocabGlassInput(
                text: $viewModel.currentInput,
                placeholder: "Điền vào chỗ trống",
                isFocused: isFocused
            )

            Text("Gợi ý: \(task.word.meaning)")
                .font(.bodySM)
                .foregroundColor(Color.App.textSecondary)
        }
        .padding(.top, Spacing.xl)
    }
}
```

- [ ] **Step 7: Update FailStateView styling**

Replace existing `FailStateView` body:
- Card bg: `Color.Surface.card`, `CornerRadius.xl`, `AppShadow.card`
- Icon: `xmark.circle.fill`, 80pt, `Color.App.accentRed`
- "Chưa chính xác": `.headlineMD`
- Correct answer card: `Color.Surface.containerLow`, `CornerRadius.xl`, padding 24pt
- Word: `.headlineLG`, Meaning: `.bodyMD`
- Button: `VocabPrimaryButton` with `.foregroundStyle(Color.App.accentRed)`, text "Đã hiểu"

- [ ] **Step 8: Update SessionCompleteView styling**

Replace existing `SessionCompleteView` body:
- Icon: `checkmark.seal.fill`, 80pt, `Color.App.vocabulary`
- "Hoàn thành!": `.headlineMD`
- Subtitle: `.bodyMD`, `.textSecondary`
- Button: `VocabPrimaryButton`, text "Trở về"

- [ ] **Step 9: Update loading state**

Ensure existing loading state uses `Font.bodyMD` + `Color.App.textSecondary`.

- [ ] **Step 10: Verify build compiles**

Run: `xcodebuild ... 2>&1 | grep -E "error:|warning:.*VocabularyPractice|BUILD" | head -30`

- [ ] **Step 11: Commit**

```bash
git add "Views/Vocabulary/VocabularyPracticeView.swift"
git commit -m "feat(vocab): refactor VocabularyPracticeView to Cognitive Sanctuary design

- VocabNavBar + VocabStepProgress shell
- RecognitionStepView: updated styling with part-of-speech pill
- MuscleMemoryStepView: VocabGlassInput, no-line design
- DictationStepView: speaker button + VocabGlassInput
- ContextStepView: VocabContextCard + VocabGlassInput
- FailStateView + SessionCompleteView: updated styling
- StepBadge removed (replaced by VocabStepProgress)
- No 1px borders, no divider lines

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>"
```

---

## Task 3: Refactor VocabDeckDashboardView

**File:** `Views/Vocabulary/VocabDeckDashboardView.swift` (update existing)

**Refs:** spec §4, current `VocabDeckDashboardView.swift`, `VocabComponents.swift`

- [ ] **Step 1: Replace nav bar with VocabNavBar**

Remove the old custom `HStack` nav bar. Replace with:

```swift
VocabNavBar(
    title: "Vocabulary",
    showBackButton: true,
    onBack: { dismiss() }
)
```

- [ ] **Step 2: Update WorkoutPerformanceCard styling**

In-place edits to existing `WorkoutPerformanceCard`:
- Outer card: `CornerRadius.xl` (was 20 → change to 24), `AppShadow.card` (was `black.opacity(0.03)` → use shadow tuple)
- Progress ring track: `Color.Surface.containerHigh` (was `black.opacity(0.05)`)
- StateMetric cards: `.background(Color.Surface.containerLow)` (was `.background(Color.App.background)`)
- Remove `overlay(alignment: .bottom)` divider line between metric items
- Title "TIẾN ĐỘ TỪ VỰNG": `.labelSM` uppercase

- [ ] **Step 3: Remove WordRowItem divider lines**

In `VocabDeckDashboardView`'s `WordRowItem`, remove the `.overlay(alignment: .bottom)` that draws a 1px divider line. Items are separated by `Spacing.sm` gap in the `LazyVStack` instead.

- [ ] **Step 4: Update VocabularyInventoryPreview styling**

- `WordRowItem` wrapping cards: `Color.Surface.card`, `CornerRadius.lg` (was 16 → 16 ✓ already correct)
- "Xem tất cả": `.foregroundColor(Color.App.vocabulary)` (was `accentBlue`)

- [ ] **Step 5: Replace start button with VocabPrimaryButton + subtitle VStack**

Replace the `NavigationLink` wrapper with:

```swift
VStack(spacing: Spacing.xs) {
    VocabPrimaryButton(
        title: "Bắt đầu Ôn tập",
        icon: "play.circle.fill",
        action: {
            // navigate to VocabularyPracticeView
        }
    )

    Text(dueCount == 0 ? "Tất cả từ đã thuộc!" : "\(dueCount) từ cần học hôm nay")
        .font(.system(size: 13, weight: .medium))
        .foregroundColor(Color.App.textSecondary)
        .opacity(0.8)
}
.padding(.horizontal, Spacing.lg)
.padding(.bottom, 30)
```

Note: `VocabPrimaryButton` doesn't support subtitle — subtitle lives in a separate `Text` below the button inside this `VStack`.

- [ ] **Step 6: Verify build compiles**

Run: `xcodebuild ... 2>&1 | grep -E "error:|warning:.*VocabDeckDashboard|BUILD" | head -20`

- [ ] **Step 7: Commit**

```bash
git add "Views/Vocabulary/VocabDeckDashboardView.swift"
git commit -m "feat(vocab): refactor VocabDeckDashboardView to Cognitive Sanctuary design

- VocabNavBar replaces custom nav HStack
- WorkoutPerformanceCard: CornerRadius.xl, Surface colors, no divider lines
- VocabularyInventoryPreview: vocabulary accent color, no bottom borders
- WordRowItem: no 1px divider lines, Spacing.sm gap separation
- Start button: VocabPrimaryButton + subtitle VStack

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>"
```

---

## Task 4: Refactor VocabWordListView

**File:** `Views/Vocabulary/VocabWordListView.swift` (update existing)

**Refs:** spec §5, current `VocabWordListView.swift`, `VocabComponents.swift`

- [ ] **Step 1: Replace nav bar with VocabNavBar**

Remove the old custom `HStack` nav bar. Replace with:

```swift
VocabNavBar(
    title: "Inventory",
    showBackButton: true,
    onBack: { dismiss() }
)
```

- [ ] **Step 2: Update search bar style**

Replace the existing search bar HStack (black opacity 5%) with:

```swift
HStack(spacing: Spacing.xs) {
    Image(systemName: "magnifyingglass")
        .foregroundColor(Color.App.textSecondary)
    TextField("Search words or meanings", text: $searchText)
        .font(.bodyMD)
}
.padding(Spacing.sm)
.background(Color.Surface.containerLow)
.cornerRadius(CornerRadius.lg)
```

- [ ] **Step 3: Update WordListItem styling**

Replace existing `WordListItem` struct body:
- Remove `.overlay(alignment: .bottom)` divider line
- `Color.Surface.card` bg (was `Color.App.surface` — same value, verify)
- `CornerRadius.lg` (already 16)
- Speaker button: `Color.App.vocabularyContainer` bg, `Color.App.vocabulary` icon
- Tap speaker: `TextToSpeechService.shared.speak(word.word)` + haptic

- [ ] **Step 4: Add sort Menu**

Add `@State private var sortOption = "Newest"` and replace sort label with:

```swift
Menu {
    Button("Newest") { sortOption = "Newest" }
    Button("A – Z")  { sortOption = "A–Z" }
    Button("Z – A")  { sortOption = "Z–A" }
} label: {
    HStack(spacing: 4) {
        Text("Sort: \(sortOption)")
            .font(.system(size: 14, weight: .semibold))
        Image(systemName: "chevron.down")
            .font(.system(size: 12, weight: .bold))
    }
    .foregroundColor(Color.App.vocabulary)
}
```

- [ ] **Step 5: Verify build compiles**

Run: `xcodebuild ... 2>&1 | grep -E "error:|warning:.*VocabWordList|BUILD" | head -20`

- [ ] **Step 6: Commit**

```bash
git add "Views/Vocabulary/VocabWordListView.swift"
git commit -m "feat(vocab): refactor VocabWordListView to Cognitive Sanctuary design

- VocabNavBar replaces custom nav HStack
- Search bar: Surface.containerLow bg, no 1px border
- WordListItem: no divider lines, vocabularyContainer speaker button
- Sort Menu: Newest/A-Z/Z-A options
- Speaker tap: TTS + haptic feedback

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>"
```

---

## Final Verification

- [ ] Run full build: `xcodebuild -project "English All-skills Gym.xcodeproj" -scheme "English All-skills Gym" -configuration Debug build -destination 'platform=iOS Simulator,name=iPhone 16' 2>&1 | grep -E "^.*error:|BUILD (SUCCEEDED|FAILED)"`

Expected: `BUILD SUCCEEDED`, zero errors.

- [ ] Verify no 1px solid borders remain in Vocabulary views (grep for `lineWidth: 1`)

Run: `grep -rn "lineWidth: 1" English\ All-skills\ Gym/Views/Vocabulary/`

Expected: no results in the 4 modified files.

- [ ] Verify all 3 views use `VocabNavBar` (grep for `VocabNavBar`)

Run: `grep -l "VocabNavBar" English\ All-skills\ Gym/Views/Vocabulary/*.swift`

Expected: all 3 practice/dashboard/wordlist files.
