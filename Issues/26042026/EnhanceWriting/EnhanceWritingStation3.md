ĐẶC TẢ SẢN PHẨM: Trạm 3 - Biến hóa cấu trúc (Advanced Paraphrasing)
===================================================================

1\. Mục tiêu Sản phẩm (Objective)
---------------------------------

*   **Kỹ năng rèn luyện**: Tập trung vào khả năng chuyển đổi linh hoạt các cấu trúc ngữ pháp (ví dụ: chuyển từ mệnh đề _Because_ sang cụm danh từ _Due to_).
    
*   **Giải pháp UX**: Sử dụng cơ chế gợi ý khung xương mật độ cao để "dẫn dắt" tư duy, giúp người dùng vượt qua rào cản "không biết bắt đầu từ đâu" nhưng vẫn buộc não bộ phải vận động để nhớ lại từ vựng và ngữ pháp.
    

2\. Đặc tả Nghiệp vụ (Business Logic)
-------------------------------------

**Quy tắc hiển thị Khung xương gợi ý (Hint Rule):**

*   **Thành phần đầu vào**: Hệ thống nhận một Câu gốc (Original Sentence), một Tiền tố (Prefix) cố định, một Câu mục tiêu (Target Sentence) và danh sách rất ít Từ khóa (Key words).
    
*   **Cơ chế "Rút xương" mật độ cao**:
    
    *   **Từ khóa (Key words)**: Hiển thị nguyên vẹn để làm "mỏ neo" ý nghĩa.
        
    *   **Tất cả các từ còn lại**: Chỉ giữ lại chữ cái đầu tiên, toàn bộ các chữ cái phía sau biến thành dấu gạch dưới (\_).
        
    *   **Dấu câu & Khoảng trắng**: Giữ nguyên 100% để người dùng bám sát cấu trúc (ví dụ: dấu phẩy, dấu chấm).
        
*   **Ví dụ**:
    
    *   Câu gốc: _Because it was raining heavily, we stayed at home._
        
    *   Tiền tố ghim sẵn: Due to
        
    *   Từ khóa: heavy
        
    *   **Chuỗi hiển thị**: Due to t\_\_ heavy r\_\_\_, w\_ s\_\_\_\_\_ a\_ h\_\_\_.
        

**Quy tắc Chấm điểm (Scoring Logic):**

*   **So khớp**: Hệ thống đối chiếu chuỗi người dùng gõ (sau phần Tiền tố) với Câu mục tiêu.
    
*   **Cơ chế Soft-Pass (Chấm điểm nới lỏng)**:
    
    *   Nếu sai lệch tối đa 1-2 ký tự (lỗi đánh máy nhỏ), hệ thống vẫn chấp nhận cho qua để tránh gây ức chế.
        
    *   Viền ô nhập liệu sẽ đổi màu Vàng để nhắc nhở thay vì báo lỗi Đỏ.
        

3\. Đặc tả Trải nghiệm Giao diện (UX/UI Flow)
---------------------------------------------

**Bố cục màn hình (Layout):**

*   **Vùng Đề bài (Top)**: Hiển thị Câu gốc tiếng Anh để cung cấp ngữ cảnh ý nghĩa.
    
*   **Vùng Khung xương (Skeleton Area)**: Hiển thị chuỗi gợi ý dày đặc. Sử dụng font **Monospace** (chữ cách đều) để người dùng dễ dàng đếm số lượng ký tự còn thiếu qua các dấu gạch dưới.
    
*   **Vùng Nhập liệu (Input Area)**: Một ô văn bản rộng rãi. Phần Tiền tố (Prefix) được ghim cứng ở đầu, in mờ và không thể xóa/sửa.
    
*   **Vùng Hành động (Bottom)**: Nút "Kiểm tra" và nút phụ "Xem đáp án".
    

**Hành vi tương tác (Interactions):**

*   **Phản hồi tức thì**: Nếu nộp bài sai, hệ thống rung nhẹ (Haptic) và chớp đỏ viền nhưng giữ nguyên nội dung người dùng đã gõ để họ tự sửa lỗi.
    
*   **Lối thoát hiểm (The Escape Hatch)**: Sau 3 lần nộp bài sai liên tiếp, hệ thống tự động làm nổi bật nút **"Xem đáp án"**. Khi bấm vào, câu trả lời đúng sẽ tự động điền vào ô nhập liệu để người dùng có thể đi tiếp, không bị "kẹt chết" tại một bài tập.