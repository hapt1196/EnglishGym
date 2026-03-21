# Business Requirements Document (BRD): Vocabulary Module
# Project: English All Skills Gym
# Agent Role: Lead Engineer / System Architect

## 1. Triết lý Nghiệp vụ & Ràng buộc Hệ thống
- **Mục tiêu:** Xây dựng một hệ thống học từ vựng cường độ cao (Gym-style), ép người dùng phải chủ động nhớ (Active Recall) qua nhiều giác quan thay vì lật thẻ Flashcard thụ động.
- **Ràng buộc Hệ thống (CRITICAL):** 100% Zero-Server. Ứng dụng phải hoạt động hoàn toàn offline sau khi nạp dữ liệu. Agent có toàn quyền quyết định cấu trúc Database cục bộ, thuật toán lưu trữ và công cụ Text-to-Speech (TTS), miễn là KHÔNG sử dụng bất kỳ dịch vụ backend nào phát sinh chi phí hàng tháng (như Firebase, AWS).

## 2. Cấu trúc Nội dung (Content Structure)
Nội dung đầu vào được tổ chức theo các **Bộ chủ đề biên soạn sẵn (Pre-curated Decks)**.
Mỗi bộ bài (VD: IELTS, IT Document) chứa một danh sách từ vựng. Mỗi từ vựng bắt buộc có các mẩu thông tin sau:
- Từ tiếng Anh (Target Word)
- Phiên âm (IPA)
- Nghĩa tiếng Việt (Native Meaning)
- Câu ví dụ hoàn chỉnh chứa từ đó (Example Sentence)

## 3. Thiết lập Người dùng (User Preferences)
- **Ngưỡng Tốt nghiệp (Mastery Threshold):** Người dùng được quyền chọn số lần họ muốn lặp lại bài học cho một từ trước khi từ đó được coi là "Đã thuộc" (Mastered). 
- **Các mức đề xuất:** 3 vòng (Nhanh), 5 vòng (Tiêu chuẩn), 7 vòng (Khắc nghiệt). 
- *Định nghĩa 1 vòng (1 Rep):* Là 1 ngày người dùng vượt qua thành công toàn bộ bài kiểm tra của từ đó.

## 4. Cơ chế Tạo Hàng đợi Hàng ngày (Daily Queue Generation)
Mỗi ngày mở app, hệ thống phải tự động tổng hợp một danh sách từ cần học (Daily Queue) dựa trên 2 nguồn:
1.  Các từ mới người dùng vừa kích hoạt học.
2.  Các từ cũ đã đến ngày "điểm rơi quên lãng" cần phải ôn lại theo thuật toán Lặp lại ngắt quãng (Spaced Repetition - SRS).
- **Luật Tráo đổi (Shuffling Rule):** Hàng đợi NÀY BẮT BUỘC PHẢI được xáo trộn ngẫu nhiên trước khi hiển thị cho người dùng để chống lại thói quen nhớ theo thứ tự.

## 5. Luật chơi: Bài Huấn Luyện 4 Bước (The 4-Step Drill)
Trong phiên học hàng ngày, MỖI TỪ VỰNG trong hàng đợi phải trải qua 4 bài tập riêng biệt. Hệ thống có thể xuất hiện 4 bài tập này liên tiếp nhau cho 1 từ, hoặc rải rác đan xen với các từ khác trong hàng đợi (Agent tự đề xuất UX tối ưu).

- **Bước 1: Trắc nghiệm Nhận diện (Recognition)**
  - Hiển thị từ tiếng Anh.
  - Người dùng chọn 1 nghĩa tiếng Việt đúng trong 4 lựa chọn.
  - *Luật tạo đáp án nhiễu:* 3 đáp án sai phải được hệ thống tự động bốc ngẫu nhiên từ nghĩa của các từ vựng khác CÙNG MỘT BỘ CHỦ ĐỀ để đảm bảo độ khó.
- **Bước 2: Ghi nhớ Cơ bắp (Muscle Memory)**
  - Hiển thị nghĩa tiếng Việt.
  - Người dùng gõ bàn phím nhập chính xác từ tiếng Anh.
- **Bước 3: Nghe chép Chính tả (Dictation)**
  - Chỉ phát âm thanh từ tiếng Anh (Hệ thống tự động đọc text). Không hiển thị bất kỳ văn bản gợi ý nào.
  - Người dùng nghe và gõ lại chính xác từ tiếng Anh.
- **Bước 4: Thực chiến Ngữ cảnh (Contextual Application)**
  - Hiển thị câu ví dụ, nhưng từ khóa tiếng Anh đã bị khoét đi và thay bằng khoảng trống (Ví dụ: "___").
  - Người dùng đọc hiểu ngữ cảnh câu và gõ từ tiếng Anh vào khoảng trống.

## 6. Luật Chấm điểm & Thăng cấp (Scoring & Progression Rules)
Agent tự thiết kế thuật toán SRS (Ví dụ: SM-2) dựa trên các nguyên tắc nghiệp vụ sau:

- **Điều kiện Pass (Vượt qua):**
  - Người dùng phải hoàn thành đúng CẢ 4 BƯỚC ngay trong lần thử đầu tiên của ngày hôm đó.
  - *Kết quả:* Số vòng thành công (Successful Reps) của từ đó tăng thêm 1. Khoảng cách ngày ôn tập tiếp theo được đẩy ra xa hơn (VD: 1 ngày -> 3 ngày -> 7 ngày).
  
- **Điều kiện Fail (Thất bại):**
  - Chỉ cần chọn sai đáp án (ở Bước 1) hoặc gõ sai dù chỉ 1 ký tự (ở Bước 2, 3, 4), từ đó lập tức bị tính là Fail.
  - *Hành động của hệ thống:* Báo lỗi, hiển thị đáp án đúng bắt người dùng gõ lại cho nhớ. 
  - *Kết quả:* Trí nhớ bị đánh giá là đứt đoạn. Từ này sẽ bị reset chu kỳ SRS và BẮT BUỘC phải xuất hiện lại trong hàng đợi của ngày mai. Khởi động lại quá trình tăng ngày chờ.

- **Điều kiện Tốt nghiệp (Graduation):**
  - Khi số vòng thành công (Successful Reps) đạt bằng với Ngưỡng Tốt nghiệp (Mastery Threshold) mà người dùng đã cài đặt.
  - *Kết quả:* Từ được gắn cờ "Mastered", loại bỏ vĩnh viễn khỏi các phiên học hàng ngày, chuyển vào kho lưu trữ thành tựu.