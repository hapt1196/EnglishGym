ĐẶC TẢ SẢN PHẨM: Trạm 2 - Xây dựng câu quanh Từ khóa (Keyword-Anchored Skeleton)
================================================================================

1\. Mục tiêu Sản phẩm (Objective)
---------------------------------

Tạo ra một bài tập rèn luyện tư duy ngữ pháp và kỹ năng nối từ (Sentence Building).Thay vì kiểm tra từ vựng đơn thuần, trạm này cung cấp sẵn các "Từ khóa" (Key words) trọng tâm của bài làm các cột trụ. Nhiệm vụ của người dùng là dựa vào một khung xương gợi ý để điền các từ chức năng (mạo từ, giới từ, trợ động từ...) nhằm liên kết các từ khóa này thành một câu hoàn chỉnh, đúng ngữ pháp.

2\. Đặc tả Nghiệp vụ (Business Logic)
-------------------------------------

**Quy tắc hiển thị Khung xương gợi ý (Hint Rule):**

*   Hệ thống nhận đầu vào là một câu tiếng Anh hoàn chỉnh và một danh sách các **"Từ khóa" (Key words)** trọng tâm.
    
*   Với những **Từ khóa (Key words)**: Hiển thị nguyên vẹn và trọn vẹn. Người dùng không cần đoán những từ này, chúng đóng vai trò làm "mỏ neo" ngữ cảnh.
    
*   Với những **Từ KHÔNG PHẢI từ khóa**: Hệ thống sẽ biến chúng thành khung xương để thử thách người học. Cụ thể: Chỉ giữ lại chữ cái đầu tiên của từ, các chữ cái còn lại bị thay thế bằng dấu gạch dưới (\_).
    
*   **Bảo toàn định dạng:** Toàn bộ dấu câu (dấu phẩy, dấu chấm, nháy đơn...) và khoảng trắng giữa các từ phải được giữ nguyên vị trí gốc, tuyệt đối không bị biến thành dấu gạch dưới.
    

> **Ví dụ minh họa:**
> 
> *   **Câu gốc:** Due to the bad weather, the flight was cancelled.
>     
> *   **Danh sách Từ khóa:** bad, weather, cancelled
>     
> *   **Chuỗi hiển thị trên màn hình:** D\_\_ t\_ t\_\_ bad weather, t\_\_ f\_\_\_\_\_ w\_\_ cancelled.
>     

**Quy tắc chấm bài (Scoring Rule):**

*   Người dùng phải tự tay gõ lại **toàn bộ câu hoàn chỉnh** vào ô nhập liệu (bao gồm cả việc gõ lại các từ khóa đã cho sẵn, để rèn luyện trí nhớ cơ bắp - muscle memory).
    
*   Chấm điểm tuyệt đối: Chuỗi người dùng nhập vào phải khớp 100% với câu đáp án gốc. Hệ thống có thể châm chước tự động bỏ qua lỗi viết hoa/viết thường và các khoảng trắng thừa ở đầu/cuối câu.
    

3\. Đặc tả Trải nghiệm Giao diện (UX/UI Flow)
---------------------------------------------

**Bố cục Màn hình (Layout):**Màn hình được thiết kế tối giản, chia làm 4 khu vực chính từ trên xuống dưới, tối ưu cho thao tác dùng bàn phím ảo:

1.  **Khu vực Đề bài:** Dòng text hiển thị ý nghĩa tiếng Việt của câu, size chữ to, rõ ràng.
    
2.  **Khu vực Gợi ý (Skeleton Hint):** Hiển thị chuỗi khung xương (Ví dụ: D\_\_ t\_ t\_\_ bad weather...).
    
    *   _Yêu cầu UI:_ Phải sử dụng font chữ **Monospace** (các ký tự có độ rộng bằng nhau) và in đậm. Các dấu gạch dưới (\_) phải tách bạch rõ ràng để người dùng dễ dàng đếm được chính xác từ đó đang thiếu bao nhiêu chữ cái.
        
3.  **Khu vực Nhập liệu:** Một khung Text Input rộng rãi để người dùng gõ đáp án. Font chữ và kích thước khi gõ nên tương đồng với khu vực Gợi ý bên trên để mắt dễ dàng đối chiếu lên/xuống.
    
4.  **Khu vực Hành động (Bottom Action):** Cụm nút bấm ghim cố định ở cạnh dưới màn hình (ngay trên bàn phím).
    

**Hành vi Tương tác (Interactions) & Lối thoát hiểm:**

*   **Trạng thái Thành công (Pass):** Khi bấm nộp bài và đúng, nút CTA chuyển sang màu Xanh lá, màn hình rung nhẹ (Haptic Success), hệ thống tự động chuyển sang trạm tiếp theo.
    
*   **Trạng thái Thất bại (Fail):** Nếu có lỗi sai, viền khu vực Nhập liệu chớp Đỏ, màn hình rung báo lỗi (Haptic Error). Câu chữ người dùng vừa gõ **phải được giữ nguyên** để họ nhìn lại, tự phát hiện và sửa lỗi chính tả.
    
*   **Lối thoát hiểm - Nút "Xem đáp án" (Show Answer):** \* Là một nút phụ nhỏ gọn nằm cạnh nút Nộp bài.
    
    *   _Tác dụng:_ Khi người dùng nhìn gợi ý mãi vẫn không đoán ra được cấu trúc ngữ pháp, họ bấm nút này. Hệ thống sẽ tự động điền đáp án chuẩn xác 100% vào ô Nhập liệu, đồng thời cho phép họ ấn nút Đi tiếp. Việc này giúp người dùng không bao giờ bị "kẹt chết" ở một màn học, tránh gây ức chế và bỏ app.