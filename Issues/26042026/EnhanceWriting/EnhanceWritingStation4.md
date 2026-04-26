ĐẶC TẢ SẢN PHẨM: Trạm 4 - Lắp ráp đoạn văn (Template Skeleton Building)
=======================================================================

1\. Mục tiêu Sản phẩm (Objective)
---------------------------------

*   **Kỹ năng rèn luyện**: Khả năng viết đoạn văn hoàn chỉnh (Paragraphing) theo đúng cấu trúc học thuật của IELTS Writing (Topic Sentence -> Supporting Idea -> Example).
    
*   **Giá trị UX**: Xóa bỏ nỗi sợ "tờ giấy trắng". Hệ thống cung cấp một bộ khung (Template) chuẩn mực, người dùng chỉ việc "đắp thịt" vào các khung xương có sẵn để tạo ra một đoạn văn chuyên nghiệp.
    

2\. Đặc tả Nghiệp vụ (Business Logic)
-------------------------------------

**Cấu trúc 3 Khối nội dung (Three-Block Structure):**Đoạn văn được chia làm 3 ô nhập liệu riêng biệt, mỗi ô đại diện cho một thành phần logic:

*   **Khối 1 (Topic Sentence):** Nêu ý chính của đoạn.
    
*   **Khối 2 (Explanation):** Giải thích sâu hơn cho ý chính.
    
*   **Khối 3 (Example/Result):** Đưa ra ví dụ minh họa hoặc kết quả.
    

**Quy tắc hiển thị Khung xương mẫu (Template Skeleton Rule):**Trong mỗi khối, hệ thống sẽ trộn lẫn 3 thành phần để "dẫn dắt" người dùng:

1.  **Tiền tố cố định (Prefix)**: Khóa cứng ở đầu ô, hiển thị rõ ràng (Ví dụ: _First of all, ..._).
    
2.  **Khung xương "Gaslight" (Skeleton Hint)**: Các cấu trúc câu học thuật được rút xương (chỉ hiện chữ cái đầu và dấu \_). Đây là phần ép người dùng phải gõ đúng cấu trúc ăn điểm.
    
3.  **Khoảng trống tự do (Free Space)**: Các vị trí không có dấu gạch dưới, cho phép người dùng tự điền ý tưởng cá nhân liên quan đến chủ đề.
    

> **Ví dụ thực tế (Khối 1):**
> 
> *   **Câu mục tiêu**: _First of all, it is undeniable that technology has changed our lives._
>     
> *   **Chuỗi hiển thị Hint**: First of all, i\_ i\_ u\_\_\_\_\_\_\_\_\_ t\_\_\_ \[user tự gõ tiếp\].
>     
> *   **Giải thích**: Người dùng phải nhận ra i\_ i\_ u\_\_\_\_\_\_\_\_\_ t\_\_\_ là _it is undeniable that_ để gõ cho đúng, sau đó mới tự viết ý riêng của mình phía sau.
>     

**Quy tắc Chấm điểm (Scoring Logic):**

*   **Phần Skeleton**: Bắt buộc khớp 100% (hoặc Soft-pass sai số 1 ký tự).
    
*   **Phần Tự do**: Hệ thống kiểm tra số lượng từ (ví dụ mỗi khối > 10 từ) và đảm bảo không để trống.
    

3\. Đặc tả Trải nghiệm Giao diện (UX/UI Flow)
---------------------------------------------

**Bố cục màn hình (Layout):**

*   **Vùng Đề bài (Top)**: Hiển thị chủ đề đoạn văn (Ví dụ: _The benefits of online learning_).
    
*   **Vùng Nhập liệu (Input Blocks)**: 3 ô nhập liệu xếp dọc. Mỗi ô có:
    
    *   Dòng **Hint Skeleton** nằm ngay trên khung nhập liệu để người dùng đối chiếu.
        
    *   Ô **Text Editor** ở dưới để gõ.
        
*   **Vùng Thành quả (Preview)**: Một khu vực hiển thị văn bản thời gian thực. Người dùng gõ đến đâu, đoạn văn hoàn chỉnh (kết hợp cả 3 khối) sẽ hiện ra ở đó để họ thấy được mạch văn của mình.
    

**Hành vi tương tác & Cú chốt (The Hero Moment):**

1.  **Gõ đến đâu sáng đến đấy**: Khi người dùng gõ đúng các ký tự trong phần Skeleton, các dấu gạch dưới \_ trên dòng Hint sẽ chuyển màu hoặc biến mất để báo hiệu họ đã "giải mã" đúng cấu trúc.
    
2.  **Nút "Lắp ráp & Hoàn thành"**:
    
    *   Khi bấm, 3 ô nhập liệu sẽ có animation **thu nhỏ và nhập lại thành một**.
        
    *   Các nhãn dán hướng dẫn và dấu gạch dưới biến mất hoàn toàn.
        
    *   Đoạn văn cuối cùng hiện ra trên một khung hình trang nhã (như một trang giấy thi thật sự).
        
3.  **Đối chiếu bài mẫu**: Màn hình cuối cùng hiển thị bài của user bên cạnh một bài mẫu Band 8.0+. Điều này giúp user tự tin vì thấy mình vừa viết được một đoạn văn có cấu trúc "xịn" tương đương bài mẫu.