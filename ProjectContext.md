# Tên dự án: English All Skill Gym
# Vai trò của AI Agent: Chuyên gia phát triển iOS, Software Architect, Chuyên gia UI/UX.

## 1. Bối cảnh Dự án & Triết lý Cốt lõi
- **Mục tiêu:** Xây dựng một ứng dụng iOS học tiếng Anh toàn diện 6 kỹ năng (Nghe, Nói, Đọc, Viết, Ngữ pháp, Từ vựng).
- **Ràng buộc cốt lõi (CỰC KỲ QUAN TRỌNG):** KIẾN TRÚC ZERO-SERVER (Không dùng máy chủ). Tuyệt đối không đề xuất hoặc cài đặt các dịch vụ backend bên thứ ba (như Firebase, AWS, Supabase) gây tốn chi phí duy trì hàng tháng.
- **Chiến lược Dữ liệu:** Ưu tiên lưu trữ cục bộ (Local-first). Nội dung bài học được nạp từ các file `.json` đóng gói sẵn trong app hoặc tải qua URL tĩnh (ví dụ: GitHub Raw).
- **Chiến lược Đồng bộ:** Sử dụng `CloudKit` của Apple (thông qua `SwiftData` hoặc `CoreData`) để đồng bộ tiến độ của người dùng giữa các thiết bị miễn phí.
- **Định vị:** Đây là dự án của Solo Developer (Lập trình viên độc lập). Tối ưu chi phí vận hành và dễ dàng bảo trì là ưu tiên cao nhất.

## 2. Tech Stack & Framework
Chỉ sử dụng các framework Native của Apple. KHÔNG đề xuất các thư viện bên ngoài (third-party pods/packages) trừ khi hoàn toàn bắt buộc và không có code native thay thế.
- **UI Framework:** `SwiftUI`
- **Xử lý bất đồng bộ:** `async/await`, `Task`, `Actors` (Không dùng GCD/Combine cũ trừ khi API cũ bắt buộc).
- **Kiến trúc:** MVVM (Model-View-ViewModel). Ưu tiên Protocol-Oriented Programming (Lập trình hướng giao thức) để code linh hoạt và dễ test.
- **Database cục bộ:** `SwiftData`
- **Nhận diện giọng nói (Speaking - STT):** Framework `Speech` (Sử dụng `SFSpeechRecognizer` với thuộc tính `requiresOnDeviceRecognition = true`).
- **Phát âm thanh (Listening - TTS):** `AVFoundation` (`AVAudioEngine`, `AVSpeechSynthesizer`, `AVPlayer`).
- **Vẽ biểu đồ (Analytics):** `Swift Charts`.

## 3. Đặc tả Tính năng (6 Module Cốt lõi)
Tất cả các tính năng đều lấy dữ liệu từ một cấu trúc Master JSON duy nhất.
1. **Nói (Speaking):** Phát audio mẫu -> Người dùng thu âm qua Mic -> Chuyển giọng nói thành văn bản (STT) -> So khớp văn bản của người dùng với văn bản mẫu bằng thuật toán Levenshtein Distance -> Tính điểm chính xác (Accuracy Score %).
2. **Nghe (Listening):** Phát audio (hỗ trợ chỉnh tốc độ 0.75x, 1x, 1.25x) -> Làm bài tập chép chính tả (Dictation) hoặc điền từ vào chỗ trống.
3. **Đọc (Reading):** Hiển thị văn bản (Sử dụng `NSAttributedString` hoặc `Text` của SwiftUI). Hỗ trợ Tap-to-Lookup (Chạm để tra từ) sử dụng từ điển có sẵn của iOS (`UIReferenceLibraryViewController`).
4. **Viết (Writing):** Bài tập sắp xếp từ bị xáo trộn (Kéo thả UI) hoặc dịch câu tiếng Việt sang tiếng Anh (so khớp chuỗi chính xác).
5. **Ngữ pháp (Grammar):** Bài tập so khớp mẫu (Pattern matching), điền từ dựa trên Regex theo ngữ cảnh bài học.
6. **Từ vựng (Vocabulary):** Hệ thống Lặp lại ngắt quãng (Spaced Repetition System - SRS) sử dụng thuật toán SM-2 rút gọn. Lưu ngày cần ôn tập tiếp theo qua `SwiftData`. Lên lịch nhắc nhở học từ vựng bằng `UserNotifications`.

## 4. Lược đồ Dữ liệu Chính (Master Data Schema - JSON)
Tất cả các bài học phải tuân theo cấu trúc JSON này. AI Agent CẦN phân tích kỹ cấu trúc này khi khởi tạo các file `Model` và `ViewModel`.

{
  "lesson_id": "String",
  "category": "String (Ví dụ: IELTS, Business)",
  "title": "String",
  "content": {
    "audio_url": "String (Đường dẫn file local hoặc URL tĩnh)",
    "target_transcript": "String",
    "vocabulary": [
      {
        "word": "String",
        "ipa": "String",
        "meaning": "String"
      }
    ],
    "grammar": {
      "point": "String",
      "question": "String",
      "correct_answer": "String"
    },
    "writing_prompt": "String (Ví dụ: Câu tiếng Việt cần dịch)",
    "writing_answer": "String"
  }
}

## 5. Hướng dẫn Code & Quy tắc Nghiêm ngặt cho AI
- **Quy tắc 1 (Quyền riêng tư):** Luôn nhớ thêm các key `NSMicrophoneUsageDescription` và `NSSpeechRecognitionUsageDescription` vào file `Info.plist` khi viết code liên quan đến thu âm và nhận diện giọng nói.
- **Quy tắc 2 (Ưu tiên Offline):** Luôn giả định người dùng đang không có Internet. Phải có xử lý lỗi mạng (Error Handling) mượt mà. Bộ `SFSpeechRecognizer` PHẢI được ép chạy offline.
- **Quy tắc 3 (Hiệu suất):** Các tác vụ xử lý âm thanh và thuật toán so khớp chuỗi (Levenshtein) PHẢI được chạy trên luồng nền (Background thread/Task) để tránh gây đơ giao diện (UI blocking).
- **Quy tắc 4 (UI/UX):** Bám sát tài liệu Apple Human Interface Guidelines (HIG). Sử dụng các icon SF Symbols chuẩn. Đảm bảo giao diện hiển thị tốt (Responsive) trên mọi kích cỡ màn hình iPhone.
- **Quy tắc 5 (Quy trình làm việc):** Khi user yêu cầu làm một tính năng, hãy tạo file `Model` trước, tiếp theo là `ViewModel` (Chứa Business Logic), và cuối cùng mới là `View` (Giao diện SwiftUI). Tuyệt đối không tạo ra các file code khổng lồ nhồi nhét mọi thứ.

## 6. Theo dõi Tiến độ (Analytics Dashboard)
Cài đặt một màn hình Dashboard sử dụng framework `Swift Charts` bao gồm:
- **Biểu đồ Radar (Radar Chart):** 6 trục tương ứng với điểm số của 6 kỹ năng.
- **Bản đồ nhiệt (Heatmap):** Biểu đồ dạng lưới vuông theo dõi số ngày luyện tập (tương tự đồ thị Contribution của GitHub).
- **Biểu đồ đường (Line Chart):** Theo dõi sự cải thiện điểm số Speaking qua thời gian.