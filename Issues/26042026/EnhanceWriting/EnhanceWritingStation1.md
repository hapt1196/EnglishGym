# FEATURE TICKET: Writing Module - Station 1 (Sentence Reordering)
**Role:** Senior iOS Engineer & UX/UI Specialist.
**Module:** Writing (Station 1 - Translation)
**Architecture Constraint:** 100% Zero-Server (Offline-first), SwiftUI, MVVM.

## 1. MỤC TIÊU SẢN PHẨM (OBJECTIVE & CONTEXT)
- **Vấn đề hiện tại:** Trạm 1 trước đây sử dụng nhập liệu tự do (`TextEditor`). Việc đối chiếu chuỗi (String Matching) offline gây ra lỗi "False Negative" trầm trọng (người dùng dùng từ đồng nghĩa, hoặc sai 1 dấu phẩy cũng bị hệ thống đánh trượt).
- **Giải pháp chuyển đổi:** Chuyển đổi toàn bộ Trạm 1 sang cơ chế **Word Bank (Sắp xếp câu từ các từ cho sẵn)**.
- **Giá trị Nghiệp vụ:** 1. Loại bỏ 100% rủi ro chấm sai do thuật toán NLP offline yếu kém. Luật chơi trở nên rõ ràng: Xếp đúng thứ tự là qua bài.
  2. Tạo "Giàn giáo sư phạm" (Scaffolding): Trạm 1 đóng vai trò khởi động nhẹ nhàng, giúp người dùng làm quen với cấu trúc câu trước khi phải tự gõ hoàn toàn ở các trạm sau.

## 2. DỮ LIỆU ĐẦU VÀO (DATA SCHEMA)
Hệ thống nhận một JSON tối giản. Không sử dụng mảng bẫy nhiễu (`distractors`) để tránh sai sót về mặt Content.

```json
{
  "station_id": "st1_trans_01",
  "task_type": "sentence_reordering",
  "vietnamese_prompt": "Mặc dù thời tiết xấu, chuyến bay bị hủy.",
  "correct_sentence": "Due to the bad weather, the flight was cancelled."
}

## 3. NGHIỆP VỤ CỐT LÕI (CORE BUSINESS LOGIC)
ViewModel cần xử lý các luồng dữ liệu sau một cách chặt chẽ:

Khởi tạo (Tokenization): Khi load bài, hệ thống phải tự động cắt chuỗi correct_sentence thành các mảnh từ vựng (Word Tokens) dựa trên khoảng trắng. Lưu ý: Dấu câu đi liền với từ nào thì giữ nguyên (VD: "weather,").

Xử lý Trùng lặp (Duplicate Handling): BẮT BUỘC phải map mỗi mảnh từ vựng thành một object có UUID độc nhất. Ví dụ: Câu "It is what it is" có 2 chữ "it", hệ thống phải phân biệt được 2 chữ này để UI không bị crash khi di chuyển.

Trộn từ (Shuffling): Xáo trộn ngẫu nhiên mảng các Word Tokens vừa tạo để hình thành "Kho từ vựng" (Word Bank) ban đầu.

Chấm điểm (Scoring): Khi user nộp bài, hệ thống ghép nối các từ user đã chọn (cách nhau bởi khoảng trắng) và so sánh tuyệt đối (==) với correct_sentence.

## 4. ĐẶC TẢ GIAO DIỆN (UI LAYOUT)
Màn hình Focus Mode (không có Navigation Bar/Tab Bar mặc định), chia làm 4 phân khu từ trên xuống dưới:

Header: Thanh Progress Bar hoặc Text hiển thị "Station 1/4", kèm nút [X] để thoát bài tập.

Khu vực Đề bài: Hiển thị vietnamese_prompt với font chữ to, rõ ràng.

Khu vực Đích (Target Area): Vùng không gian trống có viền nét đứt (hoặc background mờ) làm điểm tựa. Đây là nơi chứa các từ người dùng đã chọn. Các từ sẽ xếp nối tiếp nhau từ trái qua phải, tự động rớt dòng (Flow Layout) nếu hết chỗ.

Khu vực Nguồn (Word Bank): Nằm sát phía dưới. Chứa các mảnh từ vựng lộn xộn.

Thanh CTA: Nút "Check" ghim chặt dưới đáy màn hình.

## 5. ĐẶC TẢ TRẢI NGHIỆM (UX & MICRO-INTERACTIONS)
Trải nghiệm phải mượt mà và mang tính vật lý (Physical feel):

Trạng thái Thẻ (Card States):

Default: Nền trắng/xám nhạt, viền nhẹ, chữ rõ.

Selected (Nằm ở Word Bank nhưng đã được chọn): Chuyển sang trạng thái "Placeholder" (mờ đi, opacity 0.2, vô hiệu hóa chạm) để người dùng biết từ này đã được dùng, giữ nguyên layout để không làm giật khung hình.

Tương tác Chạm (Tap Actions):

Chạm từ ở Word Bank -> Từ "bay" lên Target Area.

Chạm từ ở Target Area -> Từ "bay" ngược về đúng vị trí placeholder của nó ở Word Bank.

Yêu cầu Kỹ thuật: Bắt buộc sử dụng .matchedGeometryEffect hoặc cơ chế Transition tương đương của SwiftUI để làm animation bay lượn (Spring/Bouncy animation).

Phản hồi Trạng thái (Feedback):

Chưa chọn hết: Nút CTA "Check" bị disable (màu xám).

Kiểm tra Sai (Fail): Viền Target Area chớp đỏ. Màn hình rung nhẹ (Haptic Error). Các thẻ bị sai vị trí có hiệu ứng lắc nhẹ (Shake effect). Không giới hạn số lần thử, user tiếp tục chạm để tháo từ ra xếp lại.

Kiểm tra Đúng (Pass): Nút CTA đổi sang màu Xanh ("Next Station"). Rung Haptic Success.



