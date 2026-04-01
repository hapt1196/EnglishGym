# Reading Module — Technical Architecture

> **Module:** Reading (Đọc hiểu) · **Constraint:** 100% Zero-Server / Offline · **Engine:** SwiftData + SwiftUI

---

## 1. SwiftData — Data Models

### 1.1 Tầng 1 — `ReadingCategory`

```swift
import SwiftData
import Foundation

@Model
final class ReadingCategory {
    @Attribute(.unique) var id: String          // e.g. "cat_space"
    var title: String                            // e.g. "Space & Astronomy"
    var subtitle: String                         // e.g. "Explore the cosmos"
    var iconName: String                         // SF Symbol or asset name
    var colorHex: String                         // e.g. "#5E5CE6"
    var displayOrder: Int
    var totalArticles: Int                       // Denormalized for quick display

    @Relationship(deleteRule: .cascade)
    var articles: [ReadingArticle] = []

    init(id: String, title: String, subtitle: String,
         iconName: String, colorHex: String, displayOrder: Int) {
        self.id = id; self.title = title; self.subtitle = subtitle
        self.iconName = iconName; self.colorHex = colorHex
        self.displayOrder = displayOrder; self.totalArticles = 0
    }
}
```

---

### 1.2 Tầng 2 — `ReadingArticle`

```swift
@Model
final class ReadingArticle {
    @Attribute(.unique) var id: String           // e.g. "art_wormholes_01"
    var title: String
    var teaser: String                           // 1-sentence hook for card UI
    var difficultyLevel: Int                     // 1 (Beginner) → 5 (Advanced)
    var estimatedMinutes: Int
    var coverImageName: String                   // Asset catalog name
    var isCompleted: Bool = false
    var bestScore: Int = 0                       // 0-100 aggregate of 4 tasks
    var lastAccessedAt: Date?

    @Relationship(deleteRule: .cascade, inverse: \ReadingCategory.articles)
    var category: ReadingCategory?

    @Relationship(deleteRule: .cascade)
    var paragraphs: [ReadingParagraph] = []

    @Relationship(deleteRule: .cascade)
    var tasks: [ReadingTask] = []                // Polymorphism via protocol (see §1.4)
}
```

---

### 1.3 Tầng 3a — `ReadingParagraph`

```swift
@Model
final class ReadingParagraph {
    @Attribute(.unique) var id: String           // e.g. "para_wh_01"
    var sequenceIndex: Int                       // 0-based ordering
    var body: String                             // Full paragraph text

    @Relationship(inverse: \ReadingArticle.paragraphs)
    var article: ReadingArticle?
}
```

---

### 1.4 Tầng 3b — Task Models (4 loại)

SwiftData không hỗ trợ protocol kế thừa directly, nên dùng **enum-discriminated wrapper** + 4 concrete models riêng biệt.

```swift
// Enum để phân loại task (dùng trong routing/UI)
enum TaskType: String, Codable {
    case scanning, skimming, reference, comprehension
}
```

#### `ScanningTask` — Trạm 1 (Tap to select)

```swift
@Model
final class ScanningTask {
    @Attribute(.unique) var id: String
    var taskType: String = TaskType.scanning.rawValue
    var paragraphID: String                      // FK → ReadingParagraph.id
    var questionText: String                     // "Where was the first wormhole…?"
    var correctAnswer: String                    // Exact substring to tap
    var explanation: String
    var vietnameseExplanation: String            // Giải nghĩa tiếng Việt
    var userAnswer: String? = nil
    var isCorrect: Bool? = nil

    @Relationship(inverse: \ReadingArticle.tasks)
    var article: ReadingArticle?                 // Linked via article-level tasks array
}
```

> **Design Note:** `correctAnswer` là chuỗi con EXACT khớp với `body` của paragraph. Engine dùng `String.range(of:)` để highlight tập hợp token khớp.

#### `SkimmingTask` — Trạm 2 (Drag & Drop)

```swift
@Model
final class SkimmingTask {
    @Attribute(.unique) var id: String
    var taskType: String = TaskType.skimming.rawValue
    var paragraphID: String
    var correctHeading: String                   // Đúng heading cho đoạn này
    var distractorHeadings: [String]             // Bẫy (3-4 cái)
    var vietnameseHint: String                   // Gợi ý đại ý bằng tiếng Việt
    var userChoice: String? = nil
    var isCorrect: Bool? = nil
    var article: ReadingArticle?
}
```

#### `ReferenceTask` — Trạm 3 (MCQ)

```swift
@Model
final class ReferenceTask {
    @Attribute(.unique) var id: String
    var taskType: String = TaskType.reference.rawValue
    var paragraphID: String
    var highlightedPronoun: String               // e.g. "These events"
    var optionA: String
    var optionB: String
    var optionC: String
    var correctOption: String                    // "A", "B", or "C"
    var explanation: String
    var vietnameseExplanation: String            // Giải nghĩa tiếng Việt
    var userAnswer: String? = nil
    var article: ReadingArticle?
}
```

#### `ComprehensionTask` — Trạm 4 (Swipe card)

```swift
@Model
final class ComprehensionTask {
    @Attribute(.unique) var id: String
    var taskType: String = TaskType.comprehension.rawValue
    var paragraphID: String                      // Đoạn văn liên quan
    var statement: String                        // Statement cần đánh giá
    var correctVerdict: String                   // "true" | "false" | "not_given"
    var explanation: String                      // Hiển thị sau khi swipe
    var vietnameseExplanation: String            // Giải nghĩa tiếng Việt
    var userVerdict: String? = nil
    var isCorrect: Bool? = nil
    var article: ReadingArticle?
}
```

---

## 2. JSON Schema & Sample Data

### 2.1 Quy ước file

| Quy tắc | Giá trị |
|---|---|
| Tên file | `Reading_<CategorySlug>.json` |
| Ví dụ | `Reading_Astronomy.json` |
| Encoding | UTF-8 |
| Vị trí trong bundle | `Resources/ReadingData/Reading_Astronomy.json` |

### 2.2 Top-level Schema

```json
{
  "category": {
    "id": "cat_space",
    "title": "Space & Astronomy",
    "subtitle": "Journey beyond the stars",
    "iconName": "sparkles",
    "colorHex": "#5E5CE6",
    "displayOrder": 1
  },
  "articles": [ /* Array of ReadingArticleJSON */ ]
}
```

### 2.3 Sample Article — "The Enigma of Wormholes"

```json
{
  "id": "art_wormholes_01",
  "title": "The Enigma of Wormholes",
  "teaser": "Could shortcuts through spacetime actually exist?",
  "difficultyLevel": 4,
  "estimatedMinutes": 8,
  "coverImageName": "cover_wormholes",

  "paragraphs": [
    {
      "id": "para_wh_01",
      "sequenceIndex": 0,
      "body": "A wormhole, formally known as an Einstein-Rosen bridge, is a hypothetical tunnel connecting two separate points in spacetime. Predicted by Einstein's general theory of relativity in 1935, these cosmic shortcuts have long captured the imagination of both scientists and science-fiction writers alike."
    },
    {
      "id": "para_wh_02",
      "sequenceIndex": 1,
      "body": "For a wormhole to remain open long enough for any matter to pass through, it would require a mysterious substance called exotic matter—a material with negative energy density. They would need to be threaded with enormous quantities of this substance to prevent the tunnel from collapsing almost instantaneously."
    },
    {
      "id": "para_wh_03",
      "sequenceIndex": 2,
      "body": "The practical challenges are staggering. In 1988, physicists Kip Thorne and Mike Morris proposed the first traversable wormhole model requiring 10^34 joules of exotic matter—roughly the energy output of a billion suns over a billion years. These events in theoretical physics sparked a new wave of academic research into faster-than-light travel."
    },
    {
      "id": "para_wh_04",
      "sequenceIndex": 3,
      "body": "Recent breakthroughs, however, offer a glimmer of hope. In 2022, Harvard physicists used a quantum computer to simulate a tiny, traversable wormhole-like structure in a nine-qubit system. While not a real wormhole in spacetime, the experiment validated the holographic principle linking quantum entanglement to gravity."
    }
  ],

  "tasks": {
    "scanning": {
      "id": "task_scan_wh_01",
      "paragraphID": "para_wh_03",
      "questionText": "In what year did Thorne and Morris propose the first traversable wormhole model?",
      "correctAnswer": "1988",
      "explanation": "The text states: 'In 1988, physicists Kip Thorne and Mike Morris proposed the first traversable wormhole model.'",
      "vietnameseExplanation": "Văn bản nêu rõ: 'Năm 1988, các nhà vật lý Kip Thorne và Mike Morris đề xuất mô hình lỗ sâu có thể đi xuyên qua đầu tiên.'"
    },

    "skimming": [
      {
        "id": "task_skim_wh_01",
        "paragraphID": "para_wh_01",
        "correctHeading": "What Is a Wormhole?",
        "distractorHeadings": [
          "The Energy Problem",
          "A Quantum Experiment",
          "History of Space Travel"
        ],
        "vietnameseHint": "Đoạn này giới thiệu khái niệm và định nghĩa cơ bản của lỗ sâu vũ trụ."
      },
      {
        "id": "task_skim_wh_02",
        "paragraphID": "para_wh_02",
        "correctHeading": "The Exotic Matter Requirement",
        "distractorHeadings": [
          "Einstein's Early Life",
          "How Black Holes Form",
          "What Is Dark Energy?"
        ],
        "vietnameseHint": "Đoạn này nói về điều kiện vật chất cần thiết để giữ lỗ sâu không bị sụp đổ."
      }
    ],

    "reference": {
      "id": "task_ref_wh_01",
      "paragraphID": "para_wh_02",
      "highlightedPronoun": "They",
      "optionA": "Scientists studying wormholes",
      "optionB": "Wormholes themselves",
      "optionC": "Particles of exotic matter",
      "correctOption": "B",
      "explanation": "'They' refers to wormholes, as established in the previous sentence: 'a hypothetical tunnel…these cosmic shortcuts.'",
      "vietnameseExplanation": "'They' (Chúng) đề cập đến các lỗ sâu, được xác lập ở câu trước: 'một đường hầm giả thuyết… những lối tắt vũ trụ này.'"
    },

    "comprehension": [
      {
        "id": "task_comp_wh_01",
        "paragraphID": "para_wh_03",
        "statement": "Kip Thorne calculated that a traversable wormhole would need more energy than the Sun produces in a year.",
        "correctVerdict": "true",
        "explanation": "The text says the model requires energy 'roughly the energy output of a billion suns over a billion years,' which far exceeds one year of solar output.",
        "vietnameseExplanation": "Văn bản cho biết mô hình cần năng lượng 'xấp xỉ năng lượng mà một tỷ mặt trời tạo ra trong một tỷ năm', vượt xa sản lượng của Mặt Trời trong một năm."
      },
      {
        "id": "task_comp_wh_02",
        "paragraphID": "para_wh_04",
        "statement": "The 2022 Harvard experiment successfully created a real wormhole in spacetime.",
        "correctVerdict": "false",
        "explanation": "The text explicitly states: 'While not a real wormhole in spacetime, the experiment validated the holographic principle.'",
        "vietnameseExplanation": "Văn bản nêu rõ: 'Mặc dù không phải là lỗ sâu thực sự trong không-thời gian, thí nghiệm đã xác nhận nguyên lý holographic.'"
      },
      {
        "id": "task_comp_wh_03",
        "paragraphID": "para_wh_04",
        "statement": "The quantum experiment used more than twenty qubits to simulate the wormhole structure.",
        "correctVerdict": "not_given",
        "explanation": "The text mentions 'a nine-qubit system' but does not state whether other experiments used more qubits.",
        "vietnameseExplanation": "Văn bản chỉ đề cập 'hệ thống chín qubit' nhưng không cho biết liệu các thí nghiệm khác có dùng nhiều qubit hơn hay không."
      }
    ]
  }
}
```

---

## 3. Giải pháp Kỹ thuật: "Tap Text to Select" (Trạm 1 — Scanning)

### 3.1 Phân tích vấn đề

SwiftUI `Text` thuần **không hỗ trợ hit-testing ở cấp token**. Có 3 hướng tiếp cận:

| Hướng | Ưu điểm | Nhược điểm |
|---|---|---|
| **A. Token-split + FlowLayout** | Native SwiftUI, linh hoạt | Phải tự xây FlowLayout (iOS 16 có Layout protocol) |
| **B. UITextView + Custom Tap** | Mature API, chính xác | Cần UIViewRepresentable boilerplate |
| **C. Text Overlay + NSRange** | Ít code | Layout dễ lệch, khó canh position |

> ✅ **Khuyến nghị: Hướng A — Token-split với custom FlowLayout.**  
> Phù hợp với SwiftUI-first architecture, hoạt động hoàn toàn offline, dễ apply custom style cho token được chọn.

---

### 3.2 Triển khai — `TappableParagraphView`

#### Bước 1 — Tokenizer

```swift
struct WordToken: Identifiable {
    let id = UUID()
    let text: String
    let isWhitespace: Bool
    let rangeInOriginal: Range<String.Index>
}

extension String {
    /// Tách chuỗi thành array token (word | whitespace/punct).
    /// Giữ nguyên khoảng trắng và dấu câu để rebuild chuỗi gốc chính xác.
    func tokenized() -> [WordToken] {
        var tokens: [WordToken] = []
        let pattern = #"(\s+|[^\s]+)"#
        let regex = try! NSRegularExpression(pattern: pattern)
        let nsStr = self as NSString
        regex.enumerateMatches(in: self, range: NSRange(self.startIndex..., in: self)) { match, _, _ in
            guard let match else { return }
            let range = Range(match.range, in: self)!
            let text = String(self[range])
            let isWS = text.allSatisfy(\.isWhitespace)
            tokens.append(WordToken(text: text, isWhitespace: isWS, rangeInOriginal: range))
        }
        return tokens
    }
}
```

#### Bước 2 — FlowLayout (iOS 16+)

```swift
struct FlowLayout: Layout {
    var spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = computeRows(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = computeRows(proposal: proposal, subviews: subviews)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: result.origins[index], proposal: .unspecified)
        }
    }

    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, origins: [CGPoint]) {
        var origins: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
        let maxWidth = proposal.width ?? .infinity

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0; y += rowHeight + spacing; rowHeight = 0
            }
            origins.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return (CGSize(width: maxWidth, height: y + rowHeight), origins)
    }
}
```

#### Bước 3 — Token View

```swift
struct TokenView: View {
    let token: WordToken
    let isSelected: Bool
    let isCorrect: Bool?          // nil = belum dinilai
    let onTap: () -> Void

    var body: some View {
        Text(token.text)
            .font(.body)
            .padding(.horizontal, isSelected ? 4 : 0)
            .padding(.vertical, isSelected ? 2 : 0)
            .background(background)
            .cornerRadius(4)
            .foregroundColor(foregroundColor)
            .onTapGesture { if !token.isWhitespace { onTap() } }
    }

    private var background: Color {
        guard isSelected else { return .clear }
        if let correct = isCorrect {
            return correct ? Color.green.opacity(0.3) : Color.red.opacity(0.3)
        }
        return Color.accentColor.opacity(0.2)
    }

    private var foregroundColor: Color {
        guard isSelected, let correct = isCorrect else { return .primary }
        return correct ? .green : .red
    }
}
```

#### Bước 4 — `TappableParagraphView` (Root View)

```swift
struct TappableParagraphView: View {
    let paragraph: ReadingParagraph
    let correctAnswer: String              // Từ ScanningTask
    @Binding var selectedRange: Range<String.Index>?
    @Binding var isAnswerRevealed: Bool

    private var tokens: [WordToken] { paragraph.body.tokenized() }

    var body: some View {
        FlowLayout(spacing: 2) {
            ForEach(tokens) { token in
                TokenView(
                    token: token,
                    isSelected: isTokenSelected(token),
                    isCorrect: isAnswerRevealed ? isSelectionCorrect() : nil
                ) {
                    handleTap(on: token)
                }
            }
        }
        // Long-press → native iOS dictionary
        .onLongPressGesture {
            // Lấy selected text rồi gọi UIReferenceLibraryViewController
            if let range = selectedRange {
                let word = String(paragraph.body[range])
                showDictionary(for: word)
            }
        }
    }

    private func isTokenSelected(_ token: WordToken) -> Bool {
        guard let sel = selectedRange else { return false }
        return token.rangeInOriginal.overlaps(sel)
    }

    private func isSelectionCorrect() -> Bool {
        guard let range = selectedRange else { return false }
        let selected = String(paragraph.body[range])
        return selected.trimmingCharacters(in: .whitespacesAndNewlines) == correctAnswer
    }

    private func handleTap(on token: WordToken) {
        // Expand selection: nếu tap liền kề token đã chọn → mở rộng range
        if let existing = selectedRange, token.rangeInOriginal.lowerBound == existing.upperBound {
            selectedRange = existing.lowerBound..<token.rangeInOriginal.upperBound
        } else {
            selectedRange = token.rangeInOriginal
        }
    }

    private func showDictionary(for word: String) {
        guard UIReferenceLibraryViewController.dictionaryHasDefinition(forTerm: word) else { return }
        let vc = UIReferenceLibraryViewController(term: word)
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.rootViewController?
            .present(vc, animated: true)
    }
}
```

---

### 3.3 Sơ đồ luồng dữ liệu Trạm 1

```
JSON Bundle
    │
    ▼
SeedingService.seedReadingData()       ← Chạy 1 lần khi app launch
    │  (Decode JSON → Insert SwiftData models)
    ▼
ReadingViewModel
    │  @Query var articles: [ReadingArticle]
    │  selectedParagraph: ReadingParagraph
    │  currentTask: ScanningTask
    ▼
ScanningStationView
    ├── QuestionBannerView(task.questionText)
    └── TappableParagraphView(paragraph, correctAnswer: task.correctAnswer)
            │  User taps token
            ▼
        selectedRange updated → TokenView re-renders với highlight
            │  User taps "Check"  
            ▼
        isAnswerRevealed = true → TokenView shows green/red feedback
            │
            ▼
        ReadingViewModel.recordAnswer(taskID:isCorrect:)
        → SwiftData saves ScanningTask.isCorrect
```

---

## 4. Chiến lược Seeding & Caching

```swift
final class ReadingDataSeedingService {
    private let modelContext: ModelContext

    /// Gọi trong App.init() hoặc Scene onAppear
    func seedIfNeeded() {
        let files = ["Reading_Astronomy", "Reading_History", "Reading_Technology"]
        for file in files {
            guard let url = Bundle.main.url(forResource: file, withExtension: "json"),
                  let data = try? Data(contentsOf: url) else { continue }
            let dto = try? JSONDecoder().decode(ReadingCategoryDTO.self, from: data)
            dto.map { upsert($0) }
        }
    }

    private func upsert(_ dto: ReadingCategoryDTO) {
        // Kiểm tra xem category đã tồn tại chưa (idempotent)
        let predicate = #Predicate<ReadingCategory> { $0.id == dto.category.id }
        let existing = try? modelContext.fetch(FetchDescriptor(predicate: predicate))
        guard existing?.isEmpty ?? true else { return }
        // Insert mới
        let category = dto.toModel()
        modelContext.insert(category)
        try? modelContext.save()
    }
}
```

> **Idempotent seeding:** Mỗi lần app chạy, seeding service kiểm tra `id` trước khi insert. Dữ liệu người dùng (userAnswer, isCorrect, bestScore) không bao giờ bị ghi đè.

---

## 5. Tóm tắt Phân công File

```
English All-skills Gym/
├── Models/
│   └── Reading/
│       ├── ReadingCategory.swift
│       ├── ReadingArticle.swift
│       ├── ReadingParagraph.swift
│       ├── ScanningTask.swift
│       ├── SkimmingTask.swift
│       ├── ReferenceTask.swift
│       └── ComprehensionTask.swift
├── ViewModels/
│   └── ReadingViewModel.swift
├── Services/
│   └── ReadingDataSeedingService.swift
├── Views/
│   └── Reading/
│       ├── ReadingCategoryListView.swift      (Tầng 1 - card grid)
│       ├── ArticleListView.swift              (Tầng 2 - article cards)
│       ├── ArticleDetailView.swift            (Tabbed container cho 4 trạm)
│       ├── Station1_ScanningView.swift
│       ├── Station2_SkimmingView.swift
│       ├── Station3_ReferenceView.swift
│       └── Station4_ComprehensionView.swift
└── Resources/
    └── ReadingData/
        ├── Reading_Astronomy.json
        ├── Reading_History.json
        └── Reading_Technology.json
```
