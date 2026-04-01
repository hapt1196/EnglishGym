# Spec: Tách Meaning Review thành bước riêng trong Vocabulary Module

## 1. Mục tiêu

Tách biệt việc xem nghĩa/ví dụ khỏi nghiệp vụ drill. Tạo trải nghiệm xem nhanh thân thiện (không phải quiz, chỉ lướt card + Know/DK), đồng thời đơn giản hóa drill flow bằng cách bỏ bước flip-card recognition. SM-2 vẫn hoạt động ở cả hai chế độ.

---

## 2. Hai luồng độc lập

### Luồng A — Drill bài bản (giữ nguyên logic, thay bước 1)

```
MeaningReviewStepView  (bước 1 — THAY THẾ VocabFlipCardStepView)
    ↓ (sau mỗi step)
VocabSpellingStepView (muscleMemory — bước 2)
    ↓
VocabSpellingStepView (dictation — bước 3)
    ↓ (nếu có exampleSentence)
VocabSpellingStepView (context — bước 4)
```

- Entry: nút **"Bắt đầu học"** trên `VocabDeckDashboardView`
- Mỗi step đều gọi `VocabSRSService.updateState(isCorrect: Bool)`
- Nếu **Know**: `isCorrect = true` → tăng bậc SM-2
- Nếu **Don't Know**: `isCorrect = false` → reset SM-2

### Luồng B — Xem nghĩa nhanh (MỚI)

```
VocabDeckDashboardView
    └── Nút "Xem nghĩa" → MeaningReviewView (standalone)
                              ├── Hiển thị từng từ theo queue
                              ├── Know / Don't Know
                              └── Auto-advance sau 500ms
```

- Entry: nút **"Xem nghĩa"** trên `VocabDeckDashboardView`
- **Không** có spelling/dictation/context
- Mỗi từ: Know → pass SM-2, DK → fail SM-2
- Queue: due words → new words, shuffled

---

## 3. Thiết kế màn hình

### 3.1 MeaningReviewStepView (bước 1 của drill)

Bố cục dọc, giống screenshot mẫu người dùng cung cấp:

```
┌──────────────────────────────────┐
│  Step 1 of 4          1 / 12    │  ← VocabStepProgress (màu nhạt)
│  ─────────────────────────────  │
│                                  │
│        Effervescent              │  ← word, font lớn nhất
│        /ˌef.əˈves.ənt/         │  ← IPA, màu phụ
│                                  │
│   ✨ Vui vẻ, hào hứng, tràn đầy │  ← meaning, font to
│     năng lượng                   │
│                                  │
│   "Life is effervescent with    │  ← example (nếu có)
│    laughter and good friends."  │
│                                  │
│  ┌────────────┐  ┌────────────┐ │
│  │  Know ✓    │  │Don't Know ✗│ │  ← 2 nút, màu xanh / đỏ
│  └────────────┘  └────────────┘ │
└──────────────────────────────────┘
```

- Nút **Know**: background xanh lá `#22C55E`, icon ✓
- Nút **Don't Know**: background đỏ `#EF4444`, icon ✗
- **Auto-advance**: sau khi tap, 500ms delay rồi nhảy từ mới
- **Không** có animation flip — card tĩnh, chỉ thay đổi màu feedback nhẹ
- Nếu word không có `exampleSentence`: ẩn phần example, layout vẫn căn giữa

### 3.2 MeaningReviewView (standalone — luồng B)

Cùng layout `MeaningReviewStepView`, thêm:

```
┌──────────────────────────────────┐
│  ✕                    3 / 20   │  ← nút đóng + progress
│  ─────────────────────────────  │
│                                  │
│        [từ tương tự MeaningReviewStepView]  │
│                                  │
│  ┌────────────┐  ┌────────────┐ │
│  │  Know ✓    │  │Don't Know ✗│ │
│  └────────────┘  └────────────┘ │
│                                  │
│  ─────── Hoàn thành ───────     │  ← khi hết queue
└──────────────────────────────────┘
```

- Header có nút `X` để thoát về Dashboard
- Progress hiển thị `currentIndex / totalWords`
- Khi hết queue → màn hình hoàn thành đơn giản với số từ đã xem

### 3.3 VocabDeckDashboardView — thay đổi

Thêm nút "Xem nghĩa":

```
┌──────────────────────────────────┐
│  Today's Deck              →    │
│  ─────────────────────────────  │
│  🔥 Streak: 5 days              │
│  📚 12 từ cần ôn • 3 từ mới     │
│                                  │
│  ┌──────────────────────────────────┐
│  │  Bắt đầu học (12 từ)             │  ← nút primary
│  └──────────────────────────────────┘
│  ┌──────────────────────────────────┐
│  │  Xem nghĩa nhanh (12 từ)         │  ← nút secondary MỚI
│  └──────────────────────────────────┘
│                                  │
│  Recently Learned                │
│  ...                             │
└──────────────────────────────────┘
```

---

## 4. Kiến trúc code

### 4.1 VocabSRSService — SM-2 tách riêng

```swift
// Utils/Scoring/VocabSRSService.swift

@MainActor
class VocabSRSService {
    static let shared = VocabSRSService()

    func updateState(_ state: FlashcardState, isCorrect: Bool) {
        if isCorrect {
            state.successfulReps += 1
            state.repetition += 1
            switch state.repetition {
            case 1: state.interval = 1
            case 2: state.interval = 3
            default: state.interval = Int(Double(state.interval) * state.easeFactor)
            }
            state.easeFactor = min(2.5, state.easeFactor + 0.15)
        } else {
            // ❌ Fix bug: reset repetition
            state.repetition = 0
            state.successfulReps = 0
            state.interval = 1
            state.easeFactor = max(1.3, state.easeFactor - 0.20)
        }
        state.nextReviewDate = Calendar.current.date(
            byAdding: .day, value: state.interval, to: Date()
        )
        state.totalReviews += 1
        if isCorrect { state.totalCorrect += 1 }
    }
}
```

### 4.2 VocabularyViewModel — thay đổi

- Thêm computed property `meaningReviewQueue: [DrillTask]` — chỉ chứa 1 task mỗi từ (không expand thành nhiều step)
- Thêm `submitMeaningReview(isCorrect: Bool)` — gọi `VocabSRSService.updateState` rồi advance
- Bước 1 drill gọi `meaningReviewStep()` (dùng shared view `MeaningReviewStepView`)
- `VocabularyViewModel` không chứa logic SM-2 nữa

### 4.3 DrillTask model — bổ sung

```swift
struct DrillTask {
    let word: VocabularyItem
    let type: DrillStepType
    // type = .meaningReview | .muscleMemory | .dictation | .context
}
```

### 4.4 Queue generation (giữ nguyên logic, bỏ expand)

```swift
func generateMeaningReviewQueue(lesson: Lesson) -> [DrillTask] {
    // Lấy due words + new words (tối đa dailyNewWordsLimit)
    // Shuffle
    // Map mỗi từ → DrillTask(word: word, type: .meaningReview)
    // KHÔNG expand thành nhiều task
}
```

---

## 5. State Machine mới cho drill

```
VocabularyViewModel.currentStepType:

.idle → .meaningReview → .muscleMemory → .dictation → (.context?) → .completed
                     ↘ (fail DK) ───────────────────────────────────↑
```

Mỗi từ hoàn thành full drill sẽ update SM-2. Từ mới chỉ update khi hoàn thành đủ steps.

---

## 6. Error states & edge cases

| Tình huống | Hành vi |
|---|---|
| Hết queue | Màn hình "Hoàn thành" với summary (số từ đã xem, số Know/DK) |
| Không có từ nào trong lesson | Disabled button với tooltip "Chưa có từ nào" |
| Từ không có exampleSentence | Ẩn phần example, layout vẫn căn giữa |
| Đang auto-advance, user tap nhanh | Debounce 500ms, ignore tap trong khoảng đó |

---

## 7. Files cần thay đổi

| File | Thay đổi |
|---|---|
| `Utils/Scoring/VocabSRSService.swift` | **MỚI** — tách SM-2 ra service |
| `Models/LessonSchema.swift` | Thêm `DrillStepType` enum, sửa `DrillTask` |
| `ViewModels/VocabularyViewModel.swift` | Gọi `VocabSRSService`, thêm meaning review queue, sửa fail path bug |
| `Views/Vocabulary/VocabularyPracticeView.swift` | Dùng `MeaningReviewStepView` làm bước 1 |
| `Views/Vocabulary/MeaningReviewStepView.swift` | **MỚI** — card xem nghĩa (reuse cho cả drill lẫn standalone) |
| `Views/Vocabulary/MeaningReviewView.swift` | **MỚI** — standalone view cho luồng B |
| `Views/Vocabulary/VocabDeckDashboardView.swift` | Thêm nút "Xem nghĩa" |
| `Views/Vocabulary/VocabFlipCardStepView.swift` | **XÓA** — không còn dùng |

---

## 8. Non-goals (không làm trong phiên này)

- 4-choice MCQ recognition (vẫn giữ là flip card / binary cho bước 1 drill)
- Hardcoded sample data cho "Recently Learned"
- Lesson selection UI
- Đánh vần lại sau Don't Know (chỉ reset + next)
