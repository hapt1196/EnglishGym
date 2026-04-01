# Vocabulary Meaning Review — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:subagent-driven-development` (recommended) or `superpowers:executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Tách Meaning Review thành màn hình riêng, thay bước flip-card recognition bằng card xem nghĩa (Know/DK), tách SM-2 ra service, sửa bug fail-path.

**Architecture:** `VocabSRSService` chứa SM-2 thuần, `VocabularyViewModel` chỉ gọi service. `MeaningReviewStepView` dùng chung cho cả drill và standalone. `VocabDeckDashboardView` thêm nút "Xem nghĩa" mở `MeaningReviewView`.

**Tech Stack:** SwiftUI, SwiftData, @Observable, @MainActor

---

## File Map

| File | Action |
|---|---|
| `English All-skills Gym/Scoring/VocabSRSService.swift` | **CREATE** — SM-2 service |
| `English All-skills Gym/ViewModels/VocabularyViewModel.swift` | **MODIFY** — dùng VocabSRSService, đổi `.recognition` → `.meaningReview` |
| `English All-skills Gym/Views/Vocabulary/MeaningReviewStepView.swift` | **CREATE** — card xem nghĩa (reuse drill + standalone) |
| `English All-skills Gym/Views/Vocabulary/MeaningReviewView.swift` | **CREATE** — standalone container cho luồng B |
| `English All-skills Gym/Views/Vocabulary/VocabDeckDashboardView.swift` | **MODIFY** — thêm nút "Xem nghĩa" |
| `English All-skills Gym/Views/Vocabulary/VocabularyPracticeView.swift` | **MODIFY** — route `.meaningReview` → `MeaningReviewStepView` |
| `English All-skills Gym/Views/Vocabulary/VocabFlipCardStepView.swift` | **DELETE** |

---

## Task 1: VocabSRSService — Extract SM-2

**Files:**
- Create: `English All-skills Gym/Scoring/VocabSRSService.swift`
- Modify: `English All-skills Gym/ViewModels/VocabularyViewModel.swift` (lines 181–225)
- Reference: `docs/superpowers/specs/2026-04-01-vocabulary-meaning-review-design.md`

### Step 1: Create VocabSRSService.swift

```swift
// English All-skills Gym/Scoring/VocabSRSService.swift

import Foundation
import SwiftData

@MainActor
final class VocabSRSService {
    static let shared = VocabSRSService()

    private init() {}

    /// Updates FlashcardState using SM-2 algorithm.
    /// - Parameters:
    ///   - state: the FlashcardState to update (fetched or newly created)
    ///   - isCorrect: true = pass (Know), false = fail (Don't Know)
    ///   - modelContext: needed to insert new state if not yet persisted
    ///   - lessonId: deck/lesson id for new states
    func updateState(_ state: FlashcardState, isCorrect: Bool) {
        state.totalReviews += 1
        state.lastReviewDate = Date()

        if isCorrect {
            state.totalCorrect += 1
            state.successfulReps += 1
            state.repetition += 1

            switch state.repetition {
            case 1:
                state.interval = 1
            case 2:
                state.interval = 3
            default:
                state.interval = Int(Double(state.interval) * state.easeFactor)
            }
            state.easeFactor = min(2.5, state.easeFactor + 0.15)
        } else {
            // Fail: reset repetition as well (fixes bug)
            state.repetition = 0
            state.successfulReps = 0
            state.interval = 1
            state.easeFactor = max(1.3, state.easeFactor - 0.20)
        }
    }

    /// Applies graduation logic and schedules next review date.
    /// Call after updateState.
    func finalizeState(_ state: FlashcardState, masteryThreshold: Int) {
        state.updateStatus(masteryThreshold: masteryThreshold)
        state.nextReviewDate = Calendar.current.date(
            byAdding: .day,
            value: state.interval,
            to: Date()
        ) ?? Date()
    }

    /// Gets or creates FlashcardState for a wordId within a lesson.
    func getOrCreateState(
        wordId: String,
        lessonId: String,
        modelContext: ModelContext
    ) -> FlashcardState {
        let descriptor = FetchDescriptor<FlashcardState>(
            predicate: #Predicate { $0.wordId == wordId }
        )
        let states = try? modelContext.fetch(descriptor)

        if let existing = states?.first {
            return existing
        }

        let newState = FlashcardState(wordId: wordId, deckId: lessonId)
        newState.firstLearnedDate = Date()
        modelContext.insert(newState)
        return newState
    }
}
```

### Step 2: Verify file created

Run: `ls -la "English All-skills Gym/Scoring/VocabSRSService.swift"`
Expected: file exists

### Step 3: Modify VocabularyViewModel — replace updateFlashcardState

In `English All-skills Gym/ViewModels/VocabularyViewModel.swift`, replace the entire `updateFlashcardState(for:passed:)` method (lines 181–225) with:

```swift
private func updateFlashcardState(for wordId: String, passed: Bool) {
    let srs = VocabSRSService.shared
    let state = srs.getOrCreateState(wordId: wordId, lessonId: lesson.id, modelContext: modelContext)

    srs.updateState(state, isCorrect: passed)

    let profile = progressService.getOrCreateUserProfile(modelContext: modelContext)
    let threshold = profile.masteryThreshold

    if passed && state.successfulReps >= threshold {
        profile.totalWordsLearned += 1
    }

    srs.finalizeState(state, masteryThreshold: threshold)
}
```

### Step 4: Change `.recognition` to `.meaningReview` in DrillStep enum

In `English All-skills Gym/ViewModels/VocabularyViewModel.swift` line 14:

```swift
enum DrillStep: String {
    case meaningReview   // was: recognition
    case muscleMemory
    case dictation
    case context
}
```

### Step 5: Update generateQueue to use `.meaningReview`

In `English All-skills Gym/ViewModels/VocabularyViewModel.swift` line 83:

```swift
allTasks.append(DrillTask(word: word, step: .meaningReview))
```

### Step 6: Commit

```bash
git add "English All-skills Gym/Scoring/VocabSRSService.swift" \
        "English All-skills Gym/ViewModels/VocabularyViewModel.swift"
git commit -m "$(cat <<'EOF'
feat: extract SM-2 into VocabSRSService and fix fail-path bug

- VocabSRSService.updateState() now handles all SM-2 logic
- Fail path now correctly resets repetition (was a bug)
- DrillStep renamed .recognition → .meaningReview
- VocabularyViewModel delegates to service

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 2: MeaningReviewStepView — card xem nghĩa (reuse cho drill + standalone)

**Files:**
- Create: `English All-skills Gym/Views/Vocabulary/MeaningReviewStepView.swift`
- Reference: screenshot layout trong spec

### Step 1: Create MeaningReviewStepView.swift

```swift
// English All-skills Gym/Views/Vocabulary/MeaningReviewStepView.swift

import SwiftUI

struct MeaningReviewStepView: View {
    let task: DrillTask
    let onKnow: () -> Void
    let onDontKnow: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Card phần trên — word + IPA + placeholder
            VStack(spacing: Spacing.md) {
                // Part of speech pill
                if let pos = task.word.partOfSpeech {
                    Text(pos)
                        .font(.labelSM)
                        .foregroundColor(Color.App.reading)
                        .padding(.horizontal, Spacing.sm)
                        .padding(.vertical, Spacing.xxs)
                        .background(Color.App.reading.opacity(0.10))
                        .clipShape(Capsule())
                }

                Text(task.word.word)
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundColor(Color.App.textPrimary)

                Text(task.word.ipa)
                    .font(.system(size: 18, design: .serif))
                    .italic()
                    .foregroundColor(Color.App.textSecondary)

                // Placeholder icon
                ZStack {
                    RoundedRectangle(cornerRadius: CornerRadius.xl)
                        .fill(Color.Surface.containerLow)
                        .frame(width: 96, height: 96)

                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Color.App.vocabulary)
                }
            }
            .padding(Spacing.xl)
            .background(Color.Surface.card)
            .cornerRadius(32)
            .shadow(
                color: Color.App.textPrimary.opacity(0.06),
                radius: 32,
                x: 0,
                y: 12
            )

            // Phần dưới — meaning + example + buttons
            VStack(spacing: 0) {
                // Meaning
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("DEFINITION")
                        .font(.labelSM)
                        .foregroundColor(Color.App.textSecondary)
                        .textCase(.uppercase)

                    Text(task.word.meaning)
                        .font(.titleLG)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.App.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Example
                if let sentence = task.word.exampleSentence {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("EXAMPLE")
                            .font(.labelSM)
                            .foregroundColor(Color.App.textSecondary)
                            .textCase(.uppercase)

                        Text("\"\(sentence)\"")
                            .font(.bodyMD)
                            .foregroundColor(Color.App.textSecondary)
                            .italic()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Buttons
                HStack(spacing: Spacing.sm) {
                    Button(action: onDontKnow) {
                        HStack {
                            Image(systemName: "xmark")
                                .font(.system(size: 18, weight: .semibold))
                            Text("Don't Know")
                                .font(.labelLG)
                        }
                        .foregroundColor(Color.App.error)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.md)
                        .background(Color.App.error.opacity(0.10))
                        .cornerRadius(CornerRadius.lg)
                    }
                    .buttonStyle(ScaleButtonStyle())

                    Button(action: onKnow) {
                        HStack {
                            Image(systemName: "checkmark")
                                .font(.system(size: 18, weight: .semibold))
                            Text("Know")
                                .font(.labelLG)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.md)
                        .background(Color.App.listening)
                        .cornerRadius(CornerRadius.lg)
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }
            .padding(Spacing.lg)
            .background(Color.Surface.containerLow)
            .cornerRadius(CornerRadius.xl)
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.xl)
    }
}
```

**Ghi chú:** Layout giữ nguyên 2 phần (card trên + phần dưới) như screenshot. Nút "Reveal Meaning" đã bị bỏ — meaning hiển thị sẵn. Nếu không có exampleSentence, VStack không hiển thị phần example.

### Step 2: Verify build

Run: `xcodebuild -project "English All-skills Gym.xcodeproj" -scheme "English All-skills Gym" -configuration Debug build 2>&1 | grep -E "(error:|warning: MeaningReviewStepView)" | head -20`
Expected: no errors related to MeaningReviewStepView

### Step 3: Commit

```bash
git add "English All-skills Gym/Views/Vocabulary/MeaningReviewStepView.swift"
git commit -m "feat: add MeaningReviewStepView — card xem nghĩa Know/DK

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>"
```

---

## Task 3: VocabularyPracticeView — route `.meaningReview` sang MeaningReviewStepView

**Files:**
- Modify: `English All-skills Gym/Views/Vocabulary/VocabularyPracticeView.swift` (lines 59–65)

### Step 1: Update stepContent routing

Replace lines 59–65 in `VocabularyPracticeView.swift`:

```swift
// OLD:
if task.step == .recognition {
    VocabFlipCardStepView(
        task: task,
        onKnow: { viewModel.submitAnswer(isCorrect: true) },
        onDontKnow: { viewModel.submitAnswer(isCorrect: false) }
    )
} else {
// NEW:
if task.step == .meaningReview {
    MeaningReviewStepView(
        task: task,
        onKnow: { viewModel.submitAnswer(isCorrect: true) },
        onDontKnow: { viewModel.submitAnswer(isCorrect: false) }
    )
} else {
```

Also update `stepDisplayName(for:)` at line 109:
```swift
// OLD:
case .recognition: return "Recognition"
// NEW:
case .meaningReview: return "Meaning Review"
```

### Step 2: Verify build

Run: `xcodebuild -project "English All-skills Gym.xcodeproj" -scheme "English All-skills Gym" -configuration Debug build 2>&1 | grep -E "(error:|warning: VocabularyPracticeView)" | head -20`
Expected: no errors

### Step 3: Commit

```bash
git add "English All-skills Gym/Views/Vocabulary/VocabularyPracticeView.swift"
git commit -m "refactor: route .meaningReview step to MeaningReviewStepView

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>"
```

---

## Task 4: MeaningReviewView — standalone container cho luồng B (Xem nghĩa)

**Files:**
- Create: `English All-skills Gym/Views/Vocabulary/MeaningReviewView.swift`

### Step 1: Create MeaningReviewView.swift

```swift
// English All-skills Gym/Views/Vocabulary/MeaningReviewView.swift

import SwiftUI
import SwiftData

struct MeaningReviewView: View {
    let lesson: Lesson
    let modelContext: ModelContext

    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: MeaningReviewViewModel

    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        self.modelContext = modelContext
        _viewModel = State(initialValue: MeaningReviewViewModel(lesson: lesson, modelContext: modelContext))
    }

    var body: some View {
        ZStack {
            Color.Surface.base.ignoresSafeArea()

            if viewModel.isFinished {
                completionView
            } else if let task = viewModel.currentTask {
                VStack(spacing: 0) {
                    // Header with close button + progress
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color.App.textSecondary)
                                .frame(width: 32, height: 32)
                                .background(Color.Surface.containerLow)
                                .clipShape(Circle())
                        }

                        Spacer()

                        Text("\(viewModel.currentIndex + 1) / \(viewModel.totalCount)")
                            .font(.labelMD)
                            .foregroundColor(Color.App.textSecondary)
                    }
                    .padding(.horizontal, Spacing.lg)

                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.Surface.containerHigh)
                                .frame(height: 6)

                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.App.vocabulary)
                                .frame(width: geo.size.width * viewModel.progress, height: 6)
                                .animation(.spring(response: 0.4), value: viewModel.progress)
                        }
                    }
                    .frame(height: 6)
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.sm)

                    // Card
                    MeaningReviewStepView(
                        task: task,
                        onKnow: { viewModel.submit(isCorrect: true) },
                        onDontKnow: { viewModel.submit(isCorrect: false) }
                    )

                    Spacer()
                }
            } else {
                emptyState
            }
        }
        .toolbar(.hidden, for: .tabBar)
    }

    private var completionView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 80))
                .foregroundColor(Color.App.vocabulary)

            Text("Hoàn thành!")
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)

            Text("Bạn đã xem \(viewModel.totalCount) từ.")
                .font(.bodyMD)
                .foregroundColor(Color.App.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()

            VocabPrimaryButton(title: "Trở về") {
                dismiss()
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "book.closed.fill")
                .font(.system(size: 64))
                .foregroundColor(Color.App.vocabulary)

            Text("Không có từ nào")
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)

            Text("Hãy thêm từ mới để bắt đầu xem nghĩa.")
                .font(.bodyMD)
                .foregroundColor(Color.App.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()

            VocabPrimaryButton(title: "Trở về") {
                dismiss()
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xl)
        }
    }
}

// MARK: - MeaningReviewViewModel

@Observable @MainActor
final class MeaningReviewViewModel {
    var queue: [DrillTask] = []
    var currentIndex: Int = 0
    var isFinished: Bool = false

    private let lesson: Lesson
    private let modelContext: ModelContext

    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        self.modelContext = modelContext
        generateQueue()
    }

    var currentTask: DrillTask? {
        guard currentIndex < queue.count else { return nil }
        return queue[currentIndex]
    }

    var totalCount: Int { queue.count }

    var progress: CGFloat {
        guard totalCount > 0 else { return 0 }
        return CGFloat(currentIndex) / CGFloat(totalCount)
    }

    private func generateQueue() {
        let profile = ProgressTrackingService.shared.getOrCreateUserProfile(modelContext: modelContext)
        let newWordsLimit = profile.dailyNewWordsLimit
        guard let allWords = lesson.content.vocabulary else { return }

        let dueWords = fetchDueWords()
        let newWordsList = fetchNewWords(allWords: allWords, limit: newWordsLimit)
        let wordsForSession = (dueWords + newWordsList).shuffled()

        queue = wordsForSession.map { word in
            DrillTask(word: word, step: .meaningReview)
        }
    }

    func submit(isCorrect: Bool) {
        guard let task = currentTask else { return }

        let srs = VocabSRSService.shared
        let state = srs.getOrCreateState(wordId: task.word.id, lessonId: lesson.id, modelContext: modelContext)
        srs.updateState(state, isCorrect: isCorrect)

        let profile = ProgressTrackingService.shared.getOrCreateUserProfile(modelContext: modelContext)
        if isCorrect && state.successfulReps >= profile.masteryThreshold {
            profile.totalWordsLearned += 1
        }
        srs.finalizeState(state, masteryThreshold: profile.masteryThreshold)

        // Auto-advance after 500ms
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.advance()
        }
    }

    private func advance() {
        if currentIndex < queue.count - 1 {
            withAnimation(.spring()) {
                currentIndex += 1
            }
        } else {
            withAnimation(.easeInOut) {
                isFinished = true
            }
        }
    }

    private func fetchDueWords() -> [VocabularyItem] {
        let now = Date()
        let descriptor = FetchDescriptor<FlashcardState>(
            predicate: #Predicate { $0.repetition > 0 && $0.nextReviewDate <= now }
        )
        let dueStates = (try? modelContext.fetch(descriptor)) ?? []
        let dueIds = Set(dueStates.filter { $0.status != "mastered" }.map { $0.wordId })
        return lesson.content.vocabulary?.filter { dueIds.contains($0.id) } ?? []
    }

    private func fetchNewWords(allWords: [VocabularyItem], limit: Int) -> [VocabularyItem] {
        let descriptor = FetchDescriptor<FlashcardState>()
        let allStates = (try? modelContext.fetch(descriptor)) ?? []
        let knownIds = Set(allStates.map { $0.wordId })
        let newWords = allWords.filter { !knownIds.contains($0.id) }
        return Array(newWords.prefix(limit))
    }
}
```

### Step 2: Verify build

Run: `xcodebuild -project "English All-skills Gym.xcodeproj" -scheme "English All-skills Gym" -configuration Debug build 2>&1 | grep -E "error:" | head -20`
Expected: no errors

### Step 3: Commit

```bash
git add "English All-skills Gym/Views/Vocabulary/MeaningReviewView.swift"
git commit -m "feat: add MeaningReviewView — standalone meaning review container

Auto-advance 500ms after Know/DK, SM-2 updates via VocabSRSService.

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>"
```

---

## Task 5: VocabDeckDashboardView — thêm nút "Xem nghĩa"

**Files:**
- Modify: `English All-skills Gym/Views/Vocabulary/VocabDeckDashboardView.swift`

### Step 1: Add navigation state + Meaning Review navigation

In `VocabDeckDashboardView.swift`, add new state (after line 13):

```swift
@State private var navigateToMeaningReview = false
```

Add new navigation destination (after line 47, before the closing brace of NavigationStack):

```swift
.navigationDestination(isPresented: $navigateToMeaningReview) {
    if let lesson = JSONLoader.shared.getLessons(for: "vocab").first {
        MeaningReviewView(lesson: lesson, modelContext: modelContext)
    }
}
```

### Step 2: Add "Xem nghĩa" button to dueTodayCard

In `dueTodayCard`, after the "Start Review" Button (after line 152), add:

```swift
Button {
    navigateToMeaningReview = true
} label: {
    Text("Xem nghĩa")
        .font(.labelLG)
        .foregroundColor(Color.App.listening)
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.sm)
        .background(Color.white)
        .cornerRadius(CornerRadius.lg)
}
.buttonStyle(.plain)
```

### Step 3: Verify build

Run: `xcodebuild -project "English All-skills Gym.xcodeproj" -scheme "English All-skills Gym" -configuration Debug build 2>&1 | grep -E "error:" | head -20`
Expected: no errors

### Step 4: Commit

```bash
git add "English All-skills Gym/Views/Vocabulary/VocabDeckDashboardView.swift"
git commit -m "feat: add 'Xem nghĩa' button to VocabDeckDashboardView

Opens MeaningReviewView standalone meaning review flow.

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>"
```

---

## Task 6: Xóa VocabFlipCardStepView

**Files:**
- Delete: `English All-skills Gym/Views/Vocabulary/VocabFlipCardStepView.swift`

### Step 1: Remove file

Run: `rm "English All-skills Gym/Views/Vocabulary/VocabFlipCardStepView.swift"`

### Step 2: Remove from Xcode project

**Quan trọng:** Xóa file khỏi disk không tự động xóa khỏi Xcode project navigator. Sau khi chạy `rm`, mở Xcode → right-click file `VocabFlipCardStepView.swift` trong project navigator → **Delete** → **Remove Reference** (không chọn Move to Trash).

### Step 3: Verify build (no references remain)

Run: `xcodebuild -project "English All-skills Gym.xcodeproj" -scheme "English All-skills Gym" -configuration Debug build 2>&1 | grep -E "error:" | head -20`
Expected: no errors (VocabFlipCardStepView should not appear in any error)

### Step 3: Commit

```bash
git add -A
git commit -m "refactor: remove VocabFlipCardStepView (replaced by MeaningReviewStepView)

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>"
```

> **Advisory note:**
> `MeaningReviewViewModel` được embed trong `MeaningReviewView.swift` thay vì file riêng — giữ nguyên để tránh tạo file mới không cần thiết. Nếu logic phức tạp thêm, extract ra sau.

---

## Task 7: Final build verification

Run: `xcodebuild -project "English All-skills Gym.xcodeproj" -scheme "English All-skills Gym" -configuration Debug build 2>&1 | tail -5`
Expected: `BUILD SUCCEEDED`

---

## Task Order Summary

| # | Task | Key Change |
|---|---|---|
| 1 | VocabSRSService | Extract SM-2, fix fail-path bug |
| 2 | MeaningReviewStepView | New card view |
| 3 | VocabularyPracticeView | Route `.meaningReview` → new view |
| 4 | MeaningReviewView | Standalone container for luồng B |
| 5 | VocabDeckDashboardView | Add "Xem nghĩa" button |
| 6 | Delete VocabFlipCardStepView | Remove old file |
| 7 | Final build | Verify all tasks together |
