# BUSINESS REQUIREMENTS DOCUMENT & USER FLOW - WRITING MODULE
# Role: Expert iOS Developer & UI/UX Specialist.
# Tooling Constraint: Native SwiftUI, 100% Offline (Zero-Server), MVVM Architecture.

## 1. Luồng Người Dùng Tổng Thể (End-to-End User Flow)
Người dùng sẽ đi qua 3 màn hình chính khi luyện tập 1 Topic bài Viết:
1. `TopicDetailView`: Xem tóm tắt yêu cầu đề bài -> Bấm "Start Writing Drill".
2. `WritingDrillView` (MÀN HÌNH LÕI): Luồng 4 trạm liên tiếp (Translation -> Expansion -> Paraphrasing -> Block-Building).
3. `WritingResultView`: Hiển thị điểm số, bài viết mẫu (Sample Answer) và nút "Finish".

## 2. Đặc tả Chi tiết Màn hình Lõi: `WritingDrillView`

### 2.1 Cấu trúc Giao diện Chung (Layout Structure)
Màn hình này sử dụng Focus Mode (ẩn Tab Bar). Chia làm 3 phần:
- **Top Bar:** Nút [X] (Quit) bên trái. Ở giữa là thanh Progress Bar chia 4 vạch (tương ứng 4 trạm). Text: "Station X/4".
- **Middle Body (Content):** Vùng hiển thị câu hỏi và TextEditor cho người dùng nhập liệu. (Chi tiết thay đổi theo từng trạm).
- **Bottom Bar:** Chứa 1 nút CTA (Call to Action) tràn viền, ghim chặt ở cạnh dưới màn hình, đẩy lên khi bàn phím xuất hiện (Keyboard Avoidance).

### 2.2 Luồng Tương tác Từng Trạm (User Flow per Station)

#### 🔴 Station 1: Precision Translation
- **UI State (Khởi tạo):**
  - Hiển thị Text: "Translate this sentence to English."
  - Prompt: "Mặc dù trời mưa, họ vẫn đi đá bóng."
  - Constraints Box: Hiển thị 2 chip từ khóa bắt buộc: `[Despite]`, `[playing]`.
  - Input: 1 `TextField` trống. Nút CTA disable (màu xám) với text "Check".
- **User Action:** Người dùng gõ text vào `TextField`.
- **System Response:** - Khi Textfield có dữ liệu (không chỉ chứa khoảng trắng), nút CTA enable (màu xanh).
  - Bấm "Check": ViewModel gọi `WritingScorer`.
  - Nếu SAI: Rung haptic (Error). Viền Textfield đổi màu Đỏ. Hiện text đỏ giải thích bên dưới. Nút CTA đổi thành "Try Again".
  - Nếu ĐÚNG: Nổ hiệu ứng Confetti nhỏ. Viền Textfield đổi màu Xanh. Nút CTA đổi thành "Next Station". Bấm "Next Station" -> Tự động chuyển (Auto-scroll/Transition) sang Station 2. Thanh Progress Bar cập nhật.

#### 🟡 Station 2: Sentence Expansion
- **UI State (Khởi tạo):**
  - Text: "Expand this sentence using the suggested words."
  - Basic Sentence: "The graph shows the data."
  - Target Keywords: `[vividly]`, `[numerical]`.
  - Input: `TextEditor` (chữ có thể xuống dòng) đã được điền sẵn câu Basic (để user gõ chèn thêm vào).
- **User Action & Response:** Tương tự Station 1, nhưng ViewModel dùng logic kiểm tra Array Inclusion (quét xem chuỗi user nhập có chứa đủ 2 keywords không). Nếu đủ -> Pass -> Chuyển Station 3.

#### 🟠 Station 3: Paraphrasing
- **UI State (Khởi tạo):**
  - Text: "Rewrite the sentence."
  - Original: "Because the weather was bad, the flight was cancelled."
  - Input: `TextField`. Có tiền tố (Prefix Text) cố định màu xám không thể xóa ở đầu dòng: "Due to ". User chỉ được gõ tiếp vào sau chữ "Due to ".
- **User Action & Response:** Bấm Check -> ViewModel so khớp với mảng `acceptedAnswers`. Pass -> Chuyển Station 4.

#### 🔵 Station 4: Block-Building (Đỉnh cao UX)
- **UI State (Khởi tạo):**
  - Text: "Build a logical paragraph."
  - Màn hình hiển thị danh sách 3 `TextField` chồng lên nhau (VStack):
    1. Topic Sentence (Gợi ý mờ: "State your main point...")
    2. Explanation (Gợi ý mờ: "Explain why...")
    3. Example (Gợi ý mờ: "Give an example...")
- **User Action:** Nhập nội dung vào cả 3 ô.
- **System Response:**
  - Nút CTA "Assemble & Submit" chỉ sáng lên khi cả 3 ô đều có chữ (word count > 5 chữ/ô).
  - Khi bấm Submit: Chạy Animation thu gọn khoảng cách 3 ô lại, nối text của 3 ô thành 1 đoạn văn duy nhất. 
  - Đẩy ngay sang màn hình `WritingResultView`.

## 3. Quản lý Trạng thái & Edge Cases (State Management)
Claude Code CẦN implement các logic sau trong `WritingDrillViewModel`:
- **Tránh mất dữ liệu:** Nếu user bấm nút [X] (Quit) khi đang làm dở, phải hiện Alert cảnh báo: "Your progress will be lost. Are you sure?".
- **Xử lý Bàn phím (Keyboard):** Khi gõ ở Station 4 (nhiều textfield), scroll view phải tự động cuộn (auto-scroll) để Textfield hiện tại không bị bàn phím che khuất.
- **Chuẩn hóa Input (Text Normalization) TRƯỚC khi chấm điểm:** - Tự động `trim` khoảng trắng ở 2 đầu.
  - Xóa khoảng trắng kép (double spaces) thành single space.
  - Xóa các dấu câu thừa ở cuối câu (dấu chấm, phẩy) để tránh việc chấm trượt chỉ vì user quên gõ dấu chấm.

## Yêu cầu Thực thi cho Claude Code:
1. Đọc kỹ luồng người dùng (User Flow) ở trên.
2. Thiết kế `WritingDrillViewModel` quản lý State máy học (Current Station, Input Text, Feedback Message, Navigation).
3. Code UI cho `WritingDrillView` sử dụng SwiftUI, đảm bảo tách các Station thành các View components nhỏ (Ví dụ: `TranslationStationView`, `BlockBuildingStationView`) để file không bị quá dài.