# Hướng dẫn sử dụng Claude Code cho dự án English All-skills Gym

> File này dành cho chủ sở hữu dự án — hướng dẫn cách tương tác với Claude Code để phát triển ứng dụng hiệu quả nhất.

---

## Mục lục

1. [Claude Code là gì](#1-claude-code-là-gì)
2. [Cách khởi động Claude Code](#2-cách-khởi-động-claude-code)
3. [Cấu trúc một Prompt hiệu quả](#3-cấu-trúc-một-prompt-hiệu-quả)
4. [Các tác vụ phổ biến & cách yêu cầu Claude Code](#4-các-tác-vụ-phổ-biến--cách-yêu-cầu-claude-code)
5. [Quy ước code của dự án](#5-quy-ước-code-của-dự-án)
6. [Cách đọc log lỗi & debug](#6-cách-đọc-log-lỗi--debug)
7. [Các lỗi thường gặp & cách tránh](#7-các-lỗi-thường-gặp--cách-tránh)

---

## 1. Claude Code là gì

Claude Code là một CLI tool tích hợp AI (Claude của Anthropic) trực tiếp vào terminal. Khác với ChatGPT trên web, Claude Code có quyền **đọc, tạo, sửa file** và **chạy lệnh shell** trong máy của bạn.

**Điều quan trọng cần hiểu:** Claude Code hoạt động theo chế độ **agent** — nó có thể tự động thực hiện nhiều bước liên tiếp (đọc file → phân tích → viết code → chạy lệnh build) mà không cần bạn xác nhận từng bước. Tuy nhiên, nó **luôn tuân theo** nội dung file `CLAUDE.md` ở thư mục gốc.

---

## 2. Cách khởi động Claude Code

### 2.1 Từ terminal, di chuyển vào thư mục dự án

```bash
cd "/Users/MAC/Desktop/ProjectEnglihs/English All-skills Gym"
```

### 2.2 Khởi động Claude Code

```bash
claude
```

Sau khi khởi động, bạn sẽ thấy giao diện terminal với dấu `➜`. Đây là nơi bạn gõ prompt.

### 2.3 Các lệnh nhanh (Slash Commands)

| Lệnh | Mục đích |
|---|---|
| `/help` | Xem danh sách tất cả slash commands |
| `/clear` | Xóa lịch sử hội thoại (không xóa code đã viết) |
| `/exit` | Thoát Claude Code |
| `/compact` | Nén lịch sử hội thoại để tiết kiệm context |

### 2.4 Cách nói chuyện hiệu quả

**KHÔNG NÊN** viết quá dài hoặc nhồi nhét nhiều yêu cầu trong một tin nhắn. Thay vào đó:

```
❌ "Hãy thêm module Listening, viết 5 bài học JSON, sửa bug ở SpeakingViewModel, 
    và cập nhật MainTabView"

✅ "Hãy thêm module Listening cơ bản với 3 bài học mẫu trong JSON"
   (Sau khi xong) "Bây giờ hãy thêm 5 bài học nữa với nội dung về Business English"
   (Sau khi xong) "SpeakingViewModel bị crash khi nhấn nút Record — hãy debug và sửa"
```

**Nguyên tắc:** Mỗi prompt = một mục tiêu rõ ràng.

---

## 3. Cấu trúc một Prompt hiệu quả

Prompt tốt cho Claude Code gồm **4 phần**, theo thứ tự:

### 3.1. Gì cần làm (Mục tiêu)
Mô tả ngắn gọn chức năng cần xây dựng.

### 3.2. Bối cảnh / Dữ liệu mẫu
Cung cấp dữ liệu cụ thể thay vì mô tả chung chung.

### 3.3. Ràng buộc kỹ thuật
Các yêu cầu kỹ thuật đặc biệt (nếu có).

### 3.4. Kỳ vọng đầu ra
Cách bạn muốn kết quả được trình bày.

### Ví dụ

```
❌ Prompt yếu:
"Thêm bài học Speaking"

✅ Prompt mạnh:
"Hãy thêm 1 bài học Speaking mới vào file Resources/Data/SampleLessons.json

Dữ liệu:
- lesson_id: "les_speaking_007"
- category: "Daily Conversation"
- title: "Ordering at a Restaurant"
- transcript mẫu: "I'd like to make a reservation for two, please."
- vocabulary: 3 từ (menu, appetizer, dessert)
- grammar point: modal verb 'would' for polite requests

Ràng buộc:
- Giữ nguyên cấu trúc JSON hiện tại của các bài đã có
- Thêm vào cuối mảng lessons
- Không sửa bất kỳ bài học nào đã có sẵn

Kỳ vọng: File JSON được cập nhật đúng định dạng, không có lỗi syntax."
```

---

## 4. Các tác vụ phổ biến & cách yêu cầu Claude Code

### 4.1 Thêm một module / tính năng mới

**Quy trình đúng theo kiến trúc dự án:**

```
Prompt mẫu:
"Hãy thêm tính năng X cho dự án English All-skills Gym

Yêu cầu:
1. Tạo Model trong Models/
2. Tạo ViewModel trong ViewModels/ (dùng @MainActor ObservableObject)
3. Tạo View trong Views/
4. Cập nhật EnglishGymApp.swift nếu cần thêm Schema
5. Nếu cần nạp JSON, tạo DataSeedingService tương tự ReadingDataSeedingService

Ràng buộc:
- Dùng SwiftUI thuần, không dùng UIKit trừ khi bắt buộc
- Không dùng Firebase hay backend bên thứ ba
- Tất cả xử lý nặng (audio, string matching) phải chạy trên background thread
- Thêm NSMicrophoneUsageDescription vào Info.plist nếu dùng mic"
```

### 4.2 Thêm nội dung bài học (JSON)

```
Prompt mẫu:
"Hãy thêm 5 bài học Reading mới vào Resources/ReadingData/Reading_Technology.json

Mỗi bài gồm:
- 4 paragraphs (80-150 từ mỗi đoạn)
- 1 ScanningTask, 2 ComprehensionTask
- Chủ đề: Artificial Intelligence (khác với các bài đã có trong file)

Format JSON: Giữ đúng schema đã có trong file"
```

### 4.3 Sửa lỗi (Bug fix)

**Rất quan trọng:** Khi gặp lỗi, hãy cung cấp cho Claude Code:

1. **Thông báo lỗi chính xác** (copy từ Xcode)
2. **Tên file và dòng code gây lỗi** (nếu có)
3. **Hành vi mong đợi vs thực tế**

```
Prompt mẫu:
"Sửa lỗi crash trong SpeakingViewModel.swift

Lỗi:
Thread 1: Swift runtime error: Unexpectedly found nil while implicitly unwrapping Optional value

Thông tin thêm:
- Lỗi xảy ra khi user nhấn nút 'Start Recording' lần 2 liên tiếp
- Lần đầu hoạt động bình thường
- File: ViewModels/SpeakingViewModel.swift, dòng 89

Hãy đọc file, tìm nguyên nhân nil, và sửa an toàn (dùng guard let hoặc if let thay vì force unwrap)"
```

### 4.4 Cải thiện UI/UX

```
Prompt mẫu:
"Cải thiện giao diện VocabularyDeckDashboardView:
- Card từ vựng hiện tại trông quá đơn giản
- Cần thêm: progress ring hiển thị số từ đã mastered
- Nút 'Start Drill' nên nổi bật hơn (màu accent, kích thước lớn hơn)
- Thêm animation confetti nhỏ khi hoàn thành 1 round

Ràng buộc: Dùng SwiftUI native, không thêm thư viện mới"
```

### 4.5 Viết test

```
Prompt mẫu:
"Hãy viết unit test cho Scoring/Writing/WritingScorer.swift

Cần test:
- normalize() xử lý đúng: trim, lowercase, collapse whitespace
- scoreKeywordInclusion() trả về điểm đúng khi keyword có/mất
- scoreKeywordInclusion() trả về 0 khi input rỗng

Ràng buộc:
- Dùng XCTest, @MainActor
- Tạo file mới: Scoring/Writing/WritingScorerTests.swift
- Chưa có test target — chỉ viết test, không setup target"
```

---

## 5. Quy ước code của dự án

Claude Code đã được cấu hình sẵn tuân theo các quy ước này. **Bạn KHÔNG cần nhắc lại** trong prompt trừ khi muốn ngoại lệ.

### 5.1 Thứ tự file bắt buộc

```
Khi thêm tính năng mới, luôn theo thứ tự:
1. Models/*.swift         ← Định nghĩa dữ liệu trước
2. ViewModels/*.swift     ← Logic nghiệp vụ
3. Views/**/*.swift       ← Giao diện SwiftUI
```

### 5.2 Nguyên tắc quan trọng

| Nguyên tắc | Lý do |
|---|---|
| KHÔNG dùng Firebase / Supabase / backend | Zero-server constraint |
| KHÔNG thêm thư viện bên thứ ba | Trừ khi không có giải pháp native |
| KHÔNG viết logic trong View | Để View chỉ bind data, ViewModel xử lý |
| LUÔN dùng `@MainActor` cho ViewModel | Đảm bảo UI cập nhật đúng thread |
| LUÔN kiểm tra `id` trước khi insert SwiftData | Tránh trùng lặp khi seeding |

### 5.3 Các file tham chiếu quan trọng

Khi Claude Code cần hiểu sâu về một module, nó sẽ tự đọc các file này:

| Module | File tham chiếu |
|---|---|
| Toàn dự án | `ProjectContext.md` |
| Vocabulary | `Vocab_Business_Requirements.md` |
| Reading | `task/reading_module_architecture.md` |
| Writing | `task/writing_module_architecture.md` |
| Các quy ước code | `CLAUDE.md` (file này) |

---

## 6. Cách đọc log lỗi & debug

### 6.1 Khi build thất bại

1. **Copy toàn bộ thông báo lỗi** từ Xcode (không phải chỉ dòng đầu)
2. **Xác định loại lỗi:**
   - `error: cannot find 'X' in scope` → thiếu import hoặc file chưa tạo
   - `error: type 'X' does not conform to protocol 'Y'` → thiếu thuộc tính/phương thức
   - `error: extra argument in method call` → sai signature
   - `warning: result of call to 'X' is never used` → dùng `_ = X()` hoặc xóa dòng

3. **Gửi cho Claude Code:**
```
"Build thất bại với lỗi sau. Hãy phân tích và sửa:

[paste toàn bộ log lỗi ở đây]"
```

### 6.2 Khi app crash trên simulator

1. Đọc stack trace trong Xcode Console
2. Tìm dòng `Fatal error:` hoặc `EXC_BAD_INSTRUCTION`
3. **Luôn gửi kèm:** dòng lệnh gây crash + hành vi mong đợi

### 6.3 Khi logic nghiệp vụ sai (không crash nhưng sai kết quả)

```
"Chức năng X đang hoạt động sai:
- Input: [mô tả dữ liệu đầu vào]
- Kỳ vọng: [kết quả đúng]
- Thực tế: [kết quả sai hiện tại]
- File: [đường dẫn file]

Hãy đọc file, kiểm tra logic, và sửa."
```

---

## 7. Các lỗi thường gặp & cách tránh

### ❌ Lỗi 1: Nhồi nhét quá nhiều yêu cầu trong một prompt

**Hậu quả:** Claude Code bỏ qua một số yêu cầu hoặc làm sai thứ tự ưu tiên.

**Cách tránh:**
```
# Thay vì:
"Hãy thêm 3 module mới, sửa 5 lỗi, cập nhật 10 file JSON, 
 và viết lại Dashboard hoàn toàn"

# Hãy chia thành nhiều prompt:
"1/4: Thêm module Listening với 3 bài học JSON"
"2/4: Sửa lỗi crash ở SpeakingViewModel dòng 42"
"...v.v"
```

---

### ❌ Lỗi 2: Cung cấp mô tả quá chung chung

**Hậu quả:** Claude Code tự suy đoán và tạo ra code không đúng ý.

**Cách tránh:** Luôn cung cấp **dữ liệu mẫu cụ thể** hoặc **ví dụ đầu ra mong đợi**.

---

### ❌ Lỗi 3: Không kiểm tra sau khi Claude Code sửa

Claude Code có thể sửa chính xác, nhưng cũng có thể gây lỗi mới ở chỗ khác.

**Luôn làm sau mỗi lần Claude Code viết code:**
1. Chạy build: `xcodebuild ... build`
2. Nếu build pass → thử nghiệm tính năng trên simulator
3. Nếu build fail → gửi lại lỗi cho Claude Code ngay

---

### ❌ Lỗi 4: Quên thêm Privacy keys vào Info.plist

**Hậu quả:** App bị reject khi submit App Store.

**Cách tránh:** Khi nhờ Claude Code thêm tính năng dùng mic hoặc speech, **luôn nhắc**:
```
"...đồng thời thêm NSMicrophoneUsageDescription và NSSpeechRecognitionUsageDescription 
 vào English-All-skills-Gym-Info.plist"
```

---

### ❌ Lỗi 5: Tự ý thêm thư viện bên thứ ba

Claude Code (được cấu hình trong CLAUDE.md) sẽ không đề xuất thư viện. Nhưng nếu bạn yêu cầu "làm cho đẹp hơn", nó có thể suggest.

**Cách tránh:** Nếu cần UI nâng cao, hãy mô tả cụ thể animation hoặc effect bạn muốn thay vì hỏi "có thư viện nào không".

---

## Tóm tắt nhanh — Cheatsheet

```
┌─────────────────────────────────────────────────────────────┐
│  CÁCH TƯƠNG TÁC NHANH VỚI CLAUDE CODE                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Thêm tính năng:                                            │
│  "Hãy thêm [tính năng]. Dữ liệu: [chi tiết]. Ràng buộc:    │
│   [zero-server, SwiftUI, @MainActor]"                       │
│                                                             │
│  Sửa lỗi:                                                   │
│  "Sửa lỗi: [thông báo lỗi chính xác]. File: [đường dẫn]"  │
│                                                             │
│  Thêm nội dung JSON:                                        │
│  "Thêm [N] bài vào [file.json]. Chủ đề: [X]. Giữ đúng     │
│   schema đã có"                                             │
│                                                             │
│  Cải thiện UI:                                              │
│  "Cải thiện [view]. Cụ thể: [mô tả thay đổi]. Dùng         │
│   SwiftUI native"                                           │
│                                                             │
│  Viết test:                                                 │
│  "Viết unit test cho [file/class]. Test: [các trường hợp]" │
│                                                             │
│  Khi build fail:                                            │
│  "Build thất bại: [paste toàn bộ log]"                      │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## Liên hệ & Hỗ trợ

Nếu Claude Code làm việc không như kỳ vọng:
1. Thử `/clear` và hỏi lại với prompt rõ ràng hơn
2. Cung cấp thêm context (đọc file nào, có log lỗi không)
3. Chia nhỏ yêu cầu thành từng bước cụ thể

**Nguyên tắc vàng:** Prompt càng cụ thể, kết quả càng chính xác.
