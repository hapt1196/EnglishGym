# English All-Skills Gym — Project Context & Design Specification

## Mục lục
1. [Tổng quan Dự án](#1-tổng-quan-dự-án)
2. [Tech Stack](#2-tech-stack)
3. [Cấu trúc Navigation](#3-cấu-trúc-navigation)
4. [Module Speaking — Chi tiết nghiệp vụ](#4-module-speaking--chi-tiết-nghiệp-vụ)
5. [Module Listening — Chi tiết nghiệp vụ](#5-module-listening--chi-tiết-nghiệp-vụ)
6. [Module Reading — Chi tiết nghiệp vụ](#6-module-reading--chi-tiết-nghiệp-vụ)
7. [Module Writing — Chi tiết nghiệp vụ](#7-module-writing--chi-tiết-nghiệp-vụ)
8. [Module Grammar — Chi tiết nghiệp vụ](#8-module-grammar--chi-tiết-nghiệp-vụ)
9. [Module Vocabulary — Chi tiết nghiệp vụ](#9-module-vocabulary--chi-tiết-nghiệp-vụ)
10. [Dashboard — Chi tiết nghiệp vụ](#10-dashboard--chi-tiết-nghiệp-vụ)
11. [Data Models & Schema](#11-data-models--schema)
12. [Scoring System](#12-scoring-system)
13. [Haptics & Feedback](#13-haptics--feedback)
14. [Permissions & Privacy](#14-permissions--privacy)
15. [UX Design Language](#15-ux-design-language)

---

## 1. Tổng quan Dự án

### Tên dự án
**English All-Skills Gym** — Ứng dụng iOS học tiếng Anh toàn diện

### Mục tiêu
Cung cấp 6 module luyện tập kỹ năng tiếng Anh: Speaking, Listening, Reading, Writing, Grammar, Vocabulary. Mỗi module sử dụng phương pháp giáo dục có căn cứ khoa học (SRS spaced repetition, dictation, shadowing, reading strategies).

### Đặc điểm cốt lõi
- **Zero-server**: Toàn bộ nội dung trong JSON file đi kèm bundle, không backend
- **Local-first**: Dữ liệu người dùng lưu trong SwiftData trên thiết bị
- **Offline-first**: Speech recognition chạy on-device (`SFSpeechRecognizer.requiresOnDeviceRecognition = true`)
- **Solo developer**: Tối ưu chi phí vận hành

### Nền tảng
- iOS 18.6+
- SwiftUI + SwiftData
- Xcode (không dùng CocoaPods/SPM/XcodeGen — files được nhận diện qua PBXFileSystemSynchronizedRootGroup)

### Mô hình phát triển
- `@MainActor` MVVM, lập trình hướng Protocol
- `@Observable` macro (iOS 17+) thay cho `ObservableObject`
- Thứ tự file: **Model → ViewModel → View**

---

## 2. Tech Stack

| Thành phần | Framework |
|---|---|
| UI | SwiftUI |
| Database | SwiftData |
| Speech Recognition | Speech Framework (`SFSpeechRecognizer`) |
| Audio Playback | AVFoundation (`AVAudioEngine`, `AVSpeechSynthesizer`, `AVPlayer`) |
| Charts | Swift Charts |
| Text Analysis | NaturalLanguage Framework |
| Haptics | CoreHaptics |

### Không sử dụng
- Backend / Firebase / Supabase / Backend-as-a-Service
- CocoaPods / Swift Package Manager / XcodeGen
- Combine (chỉ dùng khi API cũ bắt buộc)

---

## 3. Cấu trúc Navigation

### Tab Navigation (Root)
```
MainTabView
├── Tab 0: HomeView (Home icon)
│   └── SkillCategoriesView → Module-specific drill views
├── Tab 1: DashboardView (Chart icon)
│   └── Radar Chart, Heatmap, Line Chart, Vocab Stats
└── Tab 2: Settings (Gear icon) — placeholder
```

### Navigation Pattern
- `NavigationStack` với `navigationDestination` / `NavigationLink`
- Drill views push onto navigation stack, dismiss via `onDismiss` callback
- No tab switching inside drill flows

---

## 4. Module Speaking — Chi tiết nghiệp vụ

### Mục tiêu
Luyện phát âm theo 4 giai đoạn: từ đơn → cụm từ → câu → đoạn văn, với đánh giá chính xác qua Speech-to-Text (STT) offline.

### Nguồn dữ liệu
`SampleLessons.json` — mỗi lesson chứa `speakingStages`:
```json
{
  "stage_1_words": [{ "id", "target", "ipa", "homophones" }],
  "stage_2_chunks": [{ "id", "target", "critical_points" }],
  "stage_3_sentences": [{ "id", "target" }],
  "stage_4_monologue": {
    "id", "prompt", "target_keywords", "time_limit_sec"
  }
}
```

### User Flow
```
SkillCategoriesView (Speaking)
  → SpeakingPracticeView
      ┌─────────────────────────────────────────────┐
      │  Stage 1: Word (karaoke)                    │
      │    1. Display word + IPA + TTS playback     │
      │    2. User taps Record → mic recording      │
      │    3. STT converts to text                  │
      │    4. Levenshtein alignment → word colored │
      │       ✅ matched / ❌ wrong                 │
      │    5. Accuracy ≥ 80% → Next word           │
      │    6. All words done → auto-advance Stage 2 │
      └─────────────────────────────────────────────┘
      ┌─────────────────────────────────────────────┐
      │  Stage 2: Chunk (karaoke)                   │
      │    1. Display phrase + TTS                   │
      │    2. User records chunk                    │
      │    3. Word-level alignment → colored       │
      │    4. Accuracy ≥ 80% → Next chunk          │
      └─────────────────────────────────────────────┘
      ┌─────────────────────────────────────────────┐
      │  Stage 3: Sentence (karaoke)               │
      │    1. Display sentence + TTS                │
      │    2. User records sentence                │
      │    3. Word-level Levenshtein alignment     │
      │    4. Accuracy ≥ 80% → Next sentence       │
      └─────────────────────────────────────────────┘
      ┌─────────────────────────────────────────────┐
      │  Stage 4: Monologue (keyword spotting)      │
      │    1. Show prompt (e.g. "Describe...")      │
      │    2. User records freely (up to 120s)    │
      │    3. STT transcript → keyword detection   │
      │    4. Score = keywords_hit / total_keywords │
      │    5. Save session, show result            │
      └─────────────────────────────────────────────┘
```

### Scoring
- **Stages 1-3**: Word-level Levenshtein distance; homophones accepted for Stage 1
- **Stage 4**: Keyword spotting ratio
- **Pass threshold**: ≥ 80% accuracy per stage
- **Final score**: Average of all stage scores × 100

### Algorithms
- `levenshteinDistance()` — character-level string similarity
- `wordLevenshteinDistance()` — word-level for sentences/chunks
- Homophone matching for Stage 1 word pronunciation

### UI Components
- **Karaoke word display**: Each word highlighted `.matched` (green) / `.wrong` (red) / `.pending` (gray)
- **Record button**: Large circular button, pulsing animation while recording
- **IPA display**: Phonetic transcription shown above word
- **Microphone permission request**: On first record tap

### Key Files
- `SpeakingViewModel.swift` — state machine, STT processing, Levenshtein
- `SpeakingPracticeView.swift` — main drill view
- `SpeakingStageViews.swift` — per-stage UI components
- `SpeechRecognizerManager.swift` — STT wrapper
- `TextToSpeechService.swift` — TTS for playback

---

## 5. Module Listening — Chi tiết nghiệp vụ

### Mục tiêu
Luyện nghe qua 4 trạm theo chuỗi, mỗi drill xây dựng trên nội dung audio đã nghe.

### Nguồn dữ liệu
`SampleListeningLessons.json`:
```json
{
  "category_id": "list_science_01",
  "category_title": "Science & Nature",
  "topics": [{
    "topic_id": "...",
    "topic_title": "The Enigma of Black Holes",
    "audio_file": "dict_blackholes.mp3",
    "total_duration": 45.5,
    "drills": [{
      "drill_id": "drill_bh_01",
      "drill_type": "micro_dictation",
      "start_time": 0.0,
      "end_time": 15.0,
      "exact_text": "...",
      "vietnamese_translation": "...",
      "transcript_text": null,
      "wrong_words_in_transcript": null,
      "map_image_asset": null,
      "drop_zones": null,
      "labels": null,
      "summary_text": null,
      "answers": null
    }]
  }]
}
```

### User Flow
```
ListeningModuleEntryView
  → ListeningCategoryListView
      → ListeningDrillView (per topic)
          ┌──────────────────────────────────────────────┐
          │  Station 1: Micro-Dictation (RED)            │
          │    1. Audio segment auto-plays on appear    │
          │    2. User sees Vietnamese hint only        │
          │    3. TextField for typing what they hear   │
          │    4. Play button → replay audio (×∞)      │
          │    5. Speed control: 0.75x / 1x / 1.25x   │
          │    6. "Check" → exact match scoring        │
          │    7. Wrong words highlighted red           │
          │    8. Pass → Next Station                  │
          └──────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────┐
          │  Station 2: Transcript Detective (AMBER)     │
          │    1. Full transcript displayed as words    │
          │    2. Some words are WRONG (in transcript)  │
          │    3. User taps all wrong words             │
          │    4. "Check" → precision scoring          │
          │    5. Pass = find ALL wrong + no false taps │
          └──────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────┐
          │  Station 3: Visual Mapping (PURPLE)          │
          │    1. Image displayed (e.g. solar system)   │
          │    2. Drop zones positioned on image (x%,y%)│
          │    3. Labels shown below as draggable chips  │
          │    4. Drag label → drop onto correct zone   │
          │    5. "Check" → all-or-nothing placement    │
          └──────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────┐
          │  Station 4: Summary Gap-Fill (BLUE)          │
          │    1. Summary text with {{gap_1}}, {{gap_2}}│
          │    2. TextFields for each gap               │
          │    3. "Check" → per-gap answer validation   │
          │    4. Incorrect gaps highlighted red        │
          │    5. "Finish Drill" → Result screen       │
          └──────────────────────────────────────────────┘
```

### Audio Control
- `ListeningAudioPlayer` — wraps `AVAudioEngine`
- Speed: 0.75x, 1x (default), 1.25x
- Plays segment from `startTime` to `endTime` per drill

### Scoring (`DictationScorer.swift`)
| Station | Logic | Pass Criteria |
|---|---|---|
| Micro-Dictation | Exact match after normalization | All words correct |
| Transcript Detective | Find all wrong words, no false positives | 100% precision |
| Visual Mapping | All-or-nothing placement | Every zone correct |
| Gap-Fill | Per-gap accepted answers | All gaps filled correctly |

### Text Normalization
- Lowercase → trim → collapse whitespace → strip punctuation (keep apostrophes)

### UI Components
- **Progress bar**: 4-segment colored bar (station colors)
- **Audio controls**: Play/pause, speed toggle, Vietnamese hint
- **Word tap grid**: Transcript words as tappable pills for Station 2
- **Drag-and-drop map**: Label chips dragged to positioned drop zones (Station 3)
- **Gap fill form**: Inline text fields in summary paragraph (Station 4)
- **Confetti overlay**: Shows on pass, auto-dismisses after 2s

### Key Files
- `ListeningDrillViewModel.swift` — 4-station state machine
- `ListeningDrillView.swift` — main drill UI
- `DictationScorer.swift` — pure scoring logic (stateless struct)
- `ListeningAudioPlayer.swift` — audio engine wrapper
- `Stations/Station1_MicroDictationView.swift`
- `Stations/Station2_TranscriptDetectiveView.swift`
- `Stations/Station3_VisualMappingView.swift`
- `Stations/Station4_SummaryGapfillView.swift`
- `ListeningResultView.swift` — drill completion screen

---

## 6. Module Reading — Chi tiết nghiệp vụ

### Mục tiêu
Luyện 4 chiến lược đọc: Scanning → Skimming → Reference → Comprehension, dựa trên bài báo thực tế với câu hỏi theo format IELTS.

### Nguồn dữ liệu
`Resources/ReadingData/Reading_Astronomy.json`, `Reading_History.json`, `Reading_Technology.json`:
```json
{
  "category": { "id", "title", "subtitle", "iconName", "colorHex", "displayOrder" },
  "articles": [{
    "id": "art_wormholes_01",
    "title": "The Enigma of Wormholes",
    "teaser": "...",
    "difficultyLevel": 4,
    "estimatedMinutes": 8,
    "coverImageName": "cover_wormholes",
    "paragraphs": [
      { "id": "para_wh_01", "sequenceIndex": 0, "body": "..." }
    ],
    "tasks": {
      "scanning": { "id", "paragraphID", "questionText", "correctAnswer", "explanation", "vietnameseExplanation" },
      "skimming": [{ "id", "paragraphID", "correctHeading", "distractorHeadings", "vietnameseHint" }],
      "reference": { "id", "paragraphID", "highlightedPronoun", "optionA", "optionB", "optionC", "correctOption", "explanation" },
      "comprehension": [{ "id", "paragraphID", "statement", "correctVerdict", "explanation" }]
    }
  }]
}
```

### User Flow
```
ReadingCategoryListView
  → ArticleListView (articles in category)
      → ArticleDetailView
          ┌────────────────────────────────────────────────────┐
          │  Station 1: Scanning (Station 1/4)                 │
          │    1. Display paragraph text as FlowLayout        │
          │    2. Display question above paragraph             │
          │    3. User DRAGS to SELECT text range as answer   │
          │    4. "Check" → exact/contains match             │
          │    5. Correct → green highlight + explanation    │
          │    6. Incorrect → red highlight + correct answer  │
          │    7. Vietnamese explanation shown below          │
          │    8. "Next" → Station 2                        │
          └────────────────────────────────────────────────────┘
          ┌────────────────────────────────────────────────────┐
          │  Station 2: Skimming (Station 2/4)                │
          │    1. Display paragraph text (FlowLayout tokens)  │
          │    2. Display 4 heading options below            │
          │    3. User taps one heading                       │
          │    4. "Submit" → matching                        │
          │    5. Next paragraph with new heading question    │
          │    6. All paragraphs → Station 3                 │
          └────────────────────────────────────────────────────┘
          ┌────────────────────────────────────────────────────┐
          │  Station 3: Reference (Station 3/4)               │
          │    1. Display paragraph with highlighted pronoun  │
          │    2. Display 3 option buttons (A/B/C)           │
          │    3. User selects option                        │
          │    4. "Check" → correct option highlighted green │
          │    5. Vietnamese explanation shown               │
          │    6. "Next" → Station 4                        │
          └────────────────────────────────────────────────────┘
          ┌────────────────────────────────────────────────────┐
          │  Station 4: Comprehension (Station 3/4)            │
          │    1. Display statement (True/False/Not Given)   │
          │    2. Three buttons: True / False / Not Given    │
          │    3. Multiple statements (carousel)             │
          │    4. "Check" → per-statement verdict           │
          │    5. Final score shown → Article complete      │
          └────────────────────────────────────────────────────┘
```

### Special UI: FlowLayout Token Selection
- `ReadingFlowLayout.swift` — custom `Layout` conforming SwiftUI protocol
- Words rendered as tappable chips in flow layout (wrap, respect line breaks)
- Drag to select range of words → highlighted as selection
- Reading tokens (words) also used in `TappableParagraphView`

### Reading Task Types (Polymorphic SwiftData)
- `ReadingTask.taskType` enum: `scanning` / `skimming` / `reference` / `comprehension`
- Each type has its own fields, others are nil
- `ReadingTask.type` computed property returns the actual `TaskType`

### Scoring
- Per station: `(correct / total) × 100`
- Total article score: average of 4 station scores

### Key Files
- `ReadingViewModel.swift` — 4-station navigation, task management
- `ReadingModels.swift` — SwiftData models (Category, Article, Paragraph, Task)
- `ArticleDetailView.swift` — main drill view (4 stations)
- `ReadingFlowLayout.swift` — custom token layout
- `TokenView.swift` — individual word/token chip
- `TappableParagraphView.swift` — paragraph with selectable tokens
- `Station1_ScanningView.swift` / `Station2_SkimmingView.swift` / `Station3_ReferenceView.swift` / `Station4_ComprehensionView.swift`
- `ReadingDataSeedingService.swift` — idempotent upsert from JSON

---

## 7. Module Writing — Chi tiết nghiệp vụ

### Mục tiêu
Luyện viết theo 4 trạm xây dựng bài luận: Translation → Expansion → Paraphrasing → Block-Building.

### Nguồn dữ liệu
`Writing_IELTSTask2.json`, `Writing_FormalLetters.json`, `Writing_AcademicVocabulary.json`:
```json
{
  "id": "topic-ielts-task2",
  "title": "IELTS Task 2 Essays",
  "exercises": [{
    "id": "ex-ielts-01",
    "topic_id": "topic-ielts-task2",
    "title": "Opinion Essay: Technology in Education",
    "prompt": "Discuss the view that...",
    "translation": {
      "prompt_vietnamese": "Nhiều học sinh hiện nay...",
      "required_keywords": ["students", "social media"],
      "acceptable_answers": ["Many students nowadays...", "Currently, a significant..."]
    },
    "expansion": {
      "basic_sentence": "Technology has improved education.",
      "target_keywords": ["access", "resources"],
      "hint": "Expand by giving an example..."
    },
    "paraphrasing": {
      "original_sentence": "It is undeniable that...",
      "prefix_text": "It is ",
      "accepted_answers": ["It is undeniable that...", "It is evident that..."]
    },
    "block_building": {
      "topic": "Some people believe that...",
      "topic_sentence_hint": "State your overall opinion...",
      "explanation_hint": "Explain the reasoning...",
      "example_hint": "Give a specific example...",
      "minimum_words_per_block": 5
    },
    "sample_answer": "In my opinion..."
  }]
}
```

### User Flow
```
WritingCategoryListView
  → WritingTopicDetailView (list of exercises)
      → WritingDrillView
          ┌──────────────────────────────────────────────────┐
          │  Station 1: Translation (RED)                    │
          │    1. Display Vietnamese prompt                 │
          │    2. Display required keywords as chips       │
          │    3. TextEditor for English translation        │
          │    4. "Check" → keyword inclusion scoring     │
          │    5. Pass: green border + confetti + "Next"   │
          │    6. Fail: red border + missing keywords list │
          └──────────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────────┐
          │  Station 2: Expansion (AMBER)                     │
          │    1. Display basic sentence + hint             │
          │    2. Display target keywords as chips           │
          │    3. TextEditor for expanded sentence          │
          │    4. "Check" → keyword inclusion              │
          └──────────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────────┐
          │  Station 3: Paraphrasing (ORANGE)                │
          │    1. Display original sentence                  │
          │    2. Display prefix hint (e.g. "It is ")       │
          │    3. TextEditor for paraphrase                 │
          │    4. "Check" → accepted answers match + prefix │
          └──────────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────────┐
          │  Station 4: Block-Building (BLUE)                │
          │    1. Display topic prompt                       │
          │    2. 3 TextEditors: Topic Sentence /          │
          │       Explanation / Example                      │
          │    3. Display hints for each block              │
          │    4. Minimum 5 words per block enforced       │
          │    5. "Check" → word count validation          │
          │    6. Pass → Assembles into paragraph           │
          │    7. "Assemble & Submit" → Result screen      │
          └──────────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────────┐
          │  WritingResultView                               │
          │    1. Score grade (Excellent/Good/Fair/Needs)  │
          │    2. Per-station score breakdown               │
          │    3. Sample answer comparison                   │
          │    4. "Done" → return to topic list            │
          └──────────────────────────────────────────────────┘
```

### Scoring (`WritingScorer.swift` — pure stateless struct)
| Station | Logic | Pass Criteria |
|---|---|---|
| Translation | Keyword inclusion + optional exact match | All keywords present |
| Expansion | Target keyword inclusion | All keywords present |
| Paraphrasing | Accepted answers match + prefix validation | Exact match |
| Block Building | Minimum word count per block (default 5) | All 3 blocks ≥ 5 words |

### Text Normalization
- Lowercase → trim → collapse whitespace
- Keyword matching: exact word boundary match (not substring)

### Scoring Weights
- Default equal: 25% each station
- IELTS style: Block Building 40%, others 20% each

### UI Components
- **4-segment progress bar**: Station-specific colors (red/amber/orange/blue)
- **Keyword chips**: Tappable to copy to clipboard
- **Feedback card**: Slides up from bottom with pass/fail state
- **Confetti overlay**: On station pass, auto-dismisses 2s
- **Block editor**: 3 separate text areas with word count indicators

### Key Files
- `WritingDrillViewModel.swift` — 4-station state machine, CTA logic
- `WritingDrillView.swift` — main drill UI shell
- `WritingScorer.swift` — pure scoring (stateless struct, unit-testable)
- `TextNormalizer.swift` — string normalization utility
- `WritingFeedback.swift` — feedback message generation + haptic triggers
- `Stations/TranslationStationView.swift`
- `Stations/ExpansionStationView.swift`
- `Stations/ParaphrasingStationView.swift`
- `Stations/BlockBuildingStationView.swift`
- `WritingResultView.swift` — result breakdown

---

## 8. Module Grammar — Chi tiết nghiệp vụ

### Mục tiêu
Học ngữ pháp qua 3 loại bài tập: Error Correction → Sentence Building → Transformation, đi kèm lý thuyết dạng cards.

### Nguồn dữ liệu
`Resources/Data/Grammar/GrammarDeck_Tenses.json`:
```json
{
  "id": "deck_12_tenses",
  "title": "12 Thì Cơ Bản",
  "topics": [{
    "id": "present_simple_01",
    "title": "Present Simple",
    "subtitle": "Thói quen & sự thật hiển nhiên",
    "theory_cards": [
      { "id", "card_type": "formula"|"signal"|"example", "title", "body", "formula_highlights", "example_sentence" }
    ],
    "exercises": {
      "error_corrections": [{ "id", "sentence", "wrong_word", "wrong_word_index", "correct_word", "explanation" }],
      "sentence_buildings": [{ "id", "vietnamese_meaning", "correct_sentence" }],
      "transformations": [{ "id", "prompt_sentence", "hint", "accepted_answers", "answer_regex", "explanation" }]
    }
  }]
}
```

### User Flow
```
GrammarDeckListView
  → GrammarTopicListView (topics in deck, with progress)
      → TheoryCarouselView (swipeable theory cards)
          ┌──────────────────────────────────────────────────┐
          │  Theory Cards (Step 0)                          │
          │    1. Swipeable card stack                     │
          │    2. Card types: formula / signal / example   │
          │    3. Formula highlights in bold               │
          │    4. "Start Practice" → Exercise 1           │
          └──────────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────────┐
          │  Exercise 1: Error Correction (Step 1)         │
          │    1. Display sentence with ONE wrong word       │
          │    2. Wrong word shown as tappable red chip    │
          │    3. User taps → TextField for correct word   │
          │    4. "Check" → exact match                   │
          └──────────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────────┐
          │  Exercise 2: Sentence Building (Step 2)         │
          │    1. Display Vietnamese meaning               │
          │    2. Shuffled word tokens below               │
          │    3. Drag-and-drop to reorder into sentence   │
          │    4. "Check" → exact word order              │
          └──────────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────────┐
          │  Exercise 3: Transformation (Step 3)            │
          │    1. Display sentence with underlined hint     │
          │    2. Gap TextField for answer                 │
          │    3. Multiple accepted answers supported       │
          │    4. Optional regex validation                 │
          │    5. "Check" → regex or string match         │
          └──────────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────────┐
          │  GrammarResultView                              │
          │    1. Score / total questions                 │
          │    2. Per-exercise breakdown                    │
          │    3. "Back to Topics"                        │
          └──────────────────────────────────────────────────┘
```

### Scoring (`GrammarScorer.swift`)
- Error Correction: exact word match
- Sentence Building: exact token order match
- Transformation: accepted answers OR regex match

### UI Components
- **Theory carousel**: Swipeable `TabView` with `page` style
- **Formula highlights**: Bold markdown-style rendering
- **Drag-and-drop tokens**: SwiftUI `.onDrag` / `.onDrop` for word reordering
- **Gap field**: Inline text input in sentence

### Key Files
- `GrammarDeckViewModel.swift` — deck list, progress tracking
- `GrammarTopicViewModel.swift` — topic drill state
- `GrammarDeckListView.swift` / `GrammarTopicListView.swift`
- `TheoryCarouselView.swift` — swipeable theory cards
- `ErrorCorrectionView.swift` / `SentenceBuildView.swift` / `TransformationView.swift`
- `GrammarResultView.swift` / `GrammarComponents.swift`
- `GrammarDataLoader.swift` — JSON loading
- `GrammarScorer.swift` — pure scoring

---

## 9. Module Vocabulary — Chi tiết nghiệp vụ

### Mục tiêu
Học từ vựng qua thuật toán Spaced Repetition SM-2, với 4 bước drill cho mỗi từ.

### Nguồn dữ liệu
`SampleLessons.json` — mỗi lesson có `content.vocabulary`:
```json
{
  "lesson_id": "vocab_01",
  "content": {
    "vocabulary": [{
      "id": "v001",
      "word": "benevolent",
      "ipa": "/bɪˈnevələnt/",
      "meaning": "showing kindness and goodwill",
      "exampleSentence": "The benevolent king was loved by all."
    }]
  }
}
```

### User Flow
```
VocabDeckDashboardView
  → Lesson selection (from available lessons)
      → VocabularyPracticeView
          ┌──────────────────────────────────────────────────┐
          │  Session Queue Generation                        │
          │    1. Due words (review queue)                  │
          │    2. New words (up to daily limit)            │
          │    3. Shuffled mix → Drill queue                │
          └──────────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────────┐
          │  DrillTask Loop (for each word)                 │
          │    Step 1 — Recognition (see → recall)         │
          │      1. Show word + IPA + audio button         │
          │      2. User taps to reveal meaning             │
          │      3. "Know" / "Don't Know" buttons         │
          │      4. Don't Know → fail, move to next step   │
          │                                                  │
          │    Step 2 — Muscle Memory (type → check)       │
          │      1. Show meaning + example sentence        │
          │      2. Blank out word in sentence             │
          │      3. User types the word                    │
          │      4. Levenshtein match (fuzzy allowed)     │
          │                                                  │
          │    Step 3 — Dictation (hear → type)           │
          │      1. TTS plays the word (slow)             │
          │      2. User types what they hear             │
          │      3. Normalized exact match                │
          │                                                  │
          │    Step 4 — Context (blanked sentence)        │
          │      1. Full sentence with word blanked        │
          │      2. User fills in the blank               │
          │      3. NLTagger for word-level blanking       │
          └──────────────────────────────────────────────────┘
          ┌──────────────────────────────────────────────────┐
          │  Session Complete                                │
          │    1. Score (correct/total × 100)               │
          │    2. Failed words shown for review            │
          │    3. FlashcardState updated in SwiftData      │
          └──────────────────────────────────────────────────┘
```

### SM-2 Algorithm (Spaced Repetition)
```
On FAIL:
  - successfulReps = 0
  - interval = 1
  - easeFactor -= 0.20 (min 1.3)
  - nextReview = tomorrow

On PASS:
  - successfulReps += 1
  - if repetition == 0: interval = 1
  - if repetition == 1: interval = 3
  - else: interval = interval × easeFactor
  - easeFactor += 0.15 (max 2.5)
  - next_review = today + interval days

Status transitions:
  new → learning (totalReviews > 0) → young (interval 3-21)
  → mature (interval > 21) → mastered (successfulReps >= threshold)
```

### Card States
| State | Color | Meaning |
|---|---|---|
| new | Gray | Never seen |
| learning | Amber | Interval < 3 days |
| young | Blue | Interval 3-21 days |
| mature | Green | Interval > 21 days |
| mastered | Purple | `successfulReps >= masteryThreshold` |

### Vocabulary Settings (UserProfile)
- `masteryThreshold`: 5 (default) — pass rounds before mastered
- `dailyNewWordsLimit`: 20 — max new words per day
- `dailyGoalMinutes`: 15 — minutes per day target
- `dailyGoalXP`: 30 (Regular) — XP per day target

### Key Files
- `VocabularyViewModel.swift` — queue generation, SM-2 updates, session tracking
- `VocabularyPracticeView.swift` — main practice UI
- `VocabDeckDashboardView.swift` / `VocabWordListView.swift`
- `FlashcardState.swift` — SwiftData model for SRS state
- `ProgressTrackingService.swift` — session completion, XP tracking

---

## 10. Dashboard — Chi tiết nghiệp vụ

### Mục tiêu
Hiển thị tổng quan tiến độ học tập, thống kê lifetime, và biểu đồ phân tích.

### User Profile (SwiftData — singleton)
```swift
// Engagement
currentStreak, longestStreak, totalXP, level, freezeCardsRemaining, joinDate

// Lifetime Statistics
totalWordsLearned, totalSessionsCompleted, totalTimeSpentSeconds
lifetimeAccuracy, lifetimeCorrect, lifetimeReviews

// Settings
masteryThreshold, dailyNewWordsLimit, dailyGoalMinutes, dailyGoalXP
```

### Daily Log (SwiftData — per day)
```swift
date, totalSessions, totalXP, totalTimeSeconds
skillsPracticed, totalReviews, totalCorrect, dailyAccuracy
```

### Dashboard Sections
```
DashboardView
  ┌──────────────────────────────────────────────────┐
  │  Header: Streak / Level / XP Progress Bar        │
  └──────────────────────────────────────────────────┘
  ┌──────────────────────────────────────────────────┐
  │  Section: Today's Progress                       │
  │    - Sessions today / XP today / Accuracy        │
  │    - Time trained today / daily goal             │
  └──────────────────────────────────────────────────┘
  ┌──────────────────────────────────────────────────┐
  │  Section: 6-Skill Radar Chart (Swift Charts)    │
  │    - 6 axes: Speaking/Listening/Reading/Writing/  │
  │      Grammar/Vocabulary                          │
  │    - Area filled with skill-average scores       │
  └──────────────────────────────────────────────────┘
  ┌──────────────────────────────────────────────────┐
  │  Section: Vocabulary Status                      │
  │    - Stacked bar: new/learning/young/mature/mastered│
  │    - Retention rate percentage                   │
  └──────────────────────────────────────────────────┘
  ┌──────────────────────────────────────────────────┐
  │  Section: Recent Sessions (last 10)              │
  │    - List: skill icon + score + XP + date       │
  └──────────────────────────────────────────────────┘
```

### Key Files
- `DashboardViewModel.swift` — aggregates all data from SwiftData
- `DashboardView.swift` — Swift Charts Radar, stacked bars, session list

---

## 11. Data Models — Schema

### SwiftData Models (registered in `EnglishGymApp.swift`)
```swift
Schema([
  SkillRecord.self,       // Score per session
  FlashcardState.self,    // SRS state per word
  GrammarTopicProgress.self, // Grammar topic completion
  ReviewEvent.self,       // Per-question review log
  DailyLog.self,          // Daily aggregates
  UserProfile.self,       // Singleton settings + stats
  ReadingCategory.self,   // Reading category
  ReadingArticle.self,    // Article + completion state
  ReadingParagraph.self,  // Article paragraphs
  ReadingTask.self        // Polymorphic task per article
])
```

### Seed Services (idempotent upsert)
- `ReadingDataSeedingService` — seeds Reading categories/articles/paragraphs/tasks from JSON
- `WritingDataSeedingService` — seeds Writing topics/exercises from JSON
- `ListeningDataSeedingService` — seeds Listening categories/topics/drills from JSON

---

## 12. Scoring System

### Grade Thresholds
| Grade | Score Range | Color | Emoji |
|---|---|---|---|
| Excellent | 90-100 | Green `#22C55E` | 🏆 |
| Good | 70-89 | Blue `#3B82F6` | 👍 |
| Fair | 50-69 | Amber `#F59E0B` | 📝 |
| Needs Practice | 0-49 | Red `#EF4444` | 💪 |

### Score Grade Computed Property
```swift
var grade: ScoreGrade {
  switch totalScore {
  case 90...100: return .excellent
  case 70..<90: return .good
  case 50..<70: return .fair
  default: return .needsPractice
  }
}
```

### Writing Drill Result
- 4 per-station `WritingScoreResult` objects
- `totalScore` = average of 4 station scores
- `passRate` = percentage of stations passed (≥1 pass = 25% each)
- `allPassed` = all 4 stations passed

---

## 13. Haptics & Feedback

### Writing Haptics (`WritingFeedback.swift`)
| Event | Haptic |
|---|---|
| Station pass | `.success` (double tap) |
| Station fail | `.error` (heavy tap) |
| Navigation between stations | `.medium` (light tap) |
| Button disabled → enabled | `.light` |

### Listening Haptics (`ListeningFeedback.swift`)
| Event | Haptic |
|---|---|
| Station pass | `.success` |
| Station fail | `.error` |
| Word tap (Station 2) | `.light` |
| Label drop (Station 3) | `.light` |
| Navigation | `.medium` |

### Confetti
- `ConfettiView.swift` — full-screen particle confetti overlay
- Triggered on station pass, auto-dismisses after 2 seconds
- Uses `Task { @MainActor in try? await Task.sleep(...) }` pattern

---

## 14. Permissions & Privacy

### Required Info.plist Keys
```xml
NSMicrophoneUsageDescription — "We need microphone access to record your speaking practice and check your pronunciation."
NSSpeechRecognitionUsageDescription — "We use on-device speech recognition to evaluate your speaking accuracy without sending audio to any server."
```

### Audio Session Configuration
- `AudioSessionManager` — configures `AVAudioSession` for:
  - Recording (Speaking)
  - Playback (Listening TTS + audio playback)
  - Category: `.playAndRecord` / `.playback`
  - Mode: `.measurement` / `.spokenAudio`
  - Options: `.allowBluetooth`, `.defaultToSpeaker`

### Offline-First
- `SFSpeechRecognizer.requiresOnDeviceRecognition = true` — all STT runs locally
- No network calls for core functionality
- Graceful degradation when offline

---

## 15. UX Design Language

### Color Palette
| Color | Hex | Usage |
|---|---|---|
| Background | `#F2F2F7` | App background |
| Surface | `#FFFFFF` | Cards, sheets |
| Text Primary | `#000000` | Headings |
| Text Secondary | `#8E8E93` | Subtitles, captions |
| Speaking | `#007AFF` | Speaking module accent |
| Listening | `#34C759` | Listening module accent |
| Reading | `#FF9500` | Reading module accent |
| Writing | `#AF52DE` | Writing module accent |
| Grammar | `#FF2D55` | Grammar module accent |
| Vocabulary | `#FFCC00` | Vocabulary module accent |

### Writing Station Colors
| Station | Hex | Label |
|---|---|---|
| Translation | `#EF4444` | RED |
| Expansion | `#F59E0B` | AMBER |
| Paraphrasing | `#F97316` | ORANGE |
| Block Building | `#3B82F6` | BLUE |

### Listening Station Colors
| Station | Hex | Label |
|---|---|---|
| Micro-Dictation | `#EF4444` | RED |
| Transcript Detective | `#F59E0B` | AMBER |
| Visual Mapping | `#8B5CF6` | PURPLE |
| Summary Gap-Fill | `#3B82F6` | BLUE |

### Typography
- `.system(size: 34, weight: .heavy)` — Home screen title
- `.system(size: 22, weight: .bold)` — Section headers
- `.system(size: 18, weight: .bold)` — Card titles
- `.system(size: 15, weight: .medium)` — Body text
- `.system(size: 14, weight: .medium)` — Subtitles
- `.system(size: 12, weight: .medium)` — Captions

### Layout Patterns
- **Card corners**: `cornerRadius(24)` for large cards, `cornerRadius(14)` for icons
- **Card shadows**: `shadow(color: .black.opacity(0.03-0.06), radius: 10-12, x: 0, y: 4-8)`
- **Spacing unit**: 16pt grid (8pt for tight, 24pt for section gaps)
- **Skill grid**: 2-column `LazyVGrid` with `spacing: 16`
- **Tab bar**: Standard `TabView` with SF Symbol icons

### Animation Guidelines
- Station transitions: `.easeInOut(duration: 0.35)` + asymmetric insert/remove
- Card appearances: `.spring()` for natural bounce
- Progress rings: `.stroke(style: StrokeStyle(lineWidth: 8, lineCap: .round))`
- Feedback slide: `.move(edge: .bottom).combined(with: .opacity)`
- Confetti dismiss: 2-second `Task.sleep` → `showConfetti = false`

### Empty States & Error Handling
- Network errors: Show offline badge, disable network-dependent features
- Permission denied: Clear message with Settings deep-link
- Empty drill queue: Show encouraging message, suggest new words

---

*Document version: 2026-03-21*
*For AI Design Agent — comprehensive business context and user flows*
