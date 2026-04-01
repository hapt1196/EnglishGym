# MASTER BUSINESS REQUIREMENTS DOCUMENT (BRD) - LISTENING MODULE: STATION 1
**Role:** Lead iOS Architect & UI/UX Specialist.
**Constraints:** 100% Zero-Server (Offline-first), MVVM, SwiftData, SwiftUI, AVFoundation.


# MASTER BUSINESS REQUIREMENTS DOCUMENT (BRD) - LISTENING MODULE (FULL 4 STATIONS)
**Role:** Lead iOS Architect & UI/UX Specialist.
**Project:** English All Skills Gym
**Constraints:** 100% Zero-Server (Offline-first), MVVM, SwiftData, SwiftUI, AVFoundation.

---

## 1. TỔNG QUAN KIẾN TRÚC (ARCHITECTURE OVERVIEW)
Module Listening bao gồm 4 trạm huấn luyện liên tiếp:
1. **Micro-Dictation:** Nghe chép chính tả vi mô.
2. **Transcript Detective:** Nghe và tìm từ sai trong văn bản.
3. **Visual Mapping:** Nghe chỉ đường và kéo thả nhãn vào bản đồ.
4. **Summary Gap-fill:** Nghe và điền từ khóa vào đoạn tóm tắt.

**Luồng dữ liệu:** Đọc file JSON tĩnh từ Bundle -> Parse thành DTO (Data Transfer Object) -> Hiển thị lên UI -> Lưu kết quả vào `SwiftData`. Audio quản lý tập trung qua `AVFoundation`.



## 3. CORE AUDIO ENGINE: `ListeningAudioPlayer`
Thay vì mỗi màn hình tự quản lý Audio, hãy tạo một `ObservableObject` Singleton hoặc Injectable tên là `ListeningAudioPlayer`:
- **Chức năng:** Load file mp3, Play/Pause, tua lùi 5s, chỉnh tốc độ 0.75x.
- **Tính năng đặc biệt (Crucial):** Hàm `playSegment(startTime: Double, endTime: Double)`. Khi user ở Trạm 1, nó chỉ phát từ giây 0.0 đến 10.5 rồi TỰ ĐỘNG DỪNG (Pause).
- **Memory Safety:** Hủy instance và audio session khi thoát module.

## 4. ĐẶC TẢ GIAO DIỆN & LOGIC 4 TRẠM (THE 4 STATIONS)

### 🔴 Station 1: Micro-Dictation
- **UI:** TextEditor để nhập văn bản. Dưới cùng là nút Check.
- **Scoring Logic (`DictationScorer`):** Chuẩn hóa chuỗi (lowercase, trim, xóa dấu câu ngoại trừ dấu nháy đơn `'`). So khớp Exact Match với `exact_text`. Bôi đỏ viền nếu sai.

### 🟡 Station 2: Transcript Detective
- **UI:** Hiển thị `transcript_text`. Giao diện phải chia chuỗi thành các từ (Word Tokens) có thể Tap (Chạm) được (Tái sử dụng logic `FlowLayout` hoặc `TappableParagraphView` nếu có).
- **Logic:** Khi nghe audio, user thấy từ nào trên màn hình bị sai lệch so với audio thì Tap vào. Tap trúng từ nằm trong mảng `wrong_words_in_transcript` -> Từ đó đổi màu Xanh. Tap sai -> Đổi màu Đỏ. Pass trạm khi tìm đủ số từ sai.

### 🟠 Station 3: Visual Mapping
- **UI:** Nửa trên hiển thị hình ảnh bản đồ (`map_image_asset`). Phủ lên bản đồ là các Drop Zones dựa trên tọa độ `x_percent`, `y_percent`. Nửa dưới là các viên gạch (Labels) draggable.
- **Logic:** Sử dụng `DragGesture` (hoặc `.draggable()` API của iOS 16+) để người dùng kéo thả label vào Drop Zone. Kiểm tra `correct_label` của từng zone. Khớp 100% các zones mới được qua trạm.

### 🔵 Station 4: Summary Gap-fill
- **UI:** Đoạn văn bản có chứa các ô `TextField` đan xen vào giữa luồng chữ (Inline TextFields). 
- **Logic:** User gõ từ vào các ô trống. So khớp chuỗi (đã chuẩn hóa) với mảng đáp án trong `answers`. Chấp nhận nhiều biến thể đáp án (ví dụ "free" hoặc "nothing" đều được điểm).



---

## TASK
Xây dựng trọn vẹn Trạm 1: Micro-Dictation (Nghe chép chính tả vi mô). 
Hệ thống lấy dữ liệu từ file tĩnh JSON (Local Bundle), parse ra DTO, map sang Model để View hiển thị. Audio được phát bằng `AVFoundation` từ file local. Chấm điểm hoàn toàn trên thiết bị bằng thuật toán xử lý chuỗi.

## 2. DATA SCHEMA (STATIC JSON)
Tạo file `Listening_Dictation.json` trong Bundle và viết cấu trúc `Codable` tương ứng:

```json
{
  "category_id": "list_ielts_01",
  "category_title": "Science & Nature",
  "topics": [
    {
      "topic_id": "topic_space_01",
      "topic_title": "The Enigma of Black Holes",
      "audio_file": "dict_space_01.mp3",
      "total_duration": 45.5,
      "drills": [
        {
          "drill_id": "drill_space_01_01",
          "drill_type": "micro_dictation",
          "start_time": 0.0,
          "end_time": 15,
          "exact_text": "The massive stars collapsed unexpectedly, creating a powerful gravitational pull. Scientists have observed these phenomena for decades, yet many mysteries remain unsolved. Whenever light attempts to escape, it is instantly trapped within the dark boundaries.",
          "vietnamese_translation": "Những ngôi sao khổng lồ bất ngờ sụp đổ, tạo ra một lực hút hấp dẫn mạnh mẽ. Các nhà khoa học đã quan sát những hiện tượng này trong nhiều thập kỷ, song nhiều bí ẩn vẫn chưa được giải đáp. Bất cứ khi nào ánh sáng cố gắng thoát ra, nó ngay lập tức bị mắc kẹt bên trong những ranh giới tối tăm."
        }
      ]
    }
  ]
}
```

## 3. CORE BUSINESS LOGIC: `DictationScorer`
Đây là trái tim của ứng dụng. Viết class/struct `DictationScorer` để xử lý so khớp chuỗi (String Matching).

**Text Normalization (Chuẩn hóa chữ):** Trước khi so sánh `user_input` và `exact_text`, CẢ 2 CHUỖI phải được:
1. Lowercased.
2. Trimming khoảng trắng 2 đầu.
3. Xóa double spaces thành single space.
4. Xóa dấu câu (.,?!;) NHƯNG GIỮ LẠI dấu nháy đơn (apostrophe) để các từ như "don't", "it's" không bị sai logic.

**Scoring Logic:**
- Nếu 2 chuỗi chuẩn hóa giống nhau 100% -> Trả về `isCorrect = true`.
- Nâng cao (Tùy chọn): Áp dụng Levenshtein Distance để tìm ra TỪ BỊ SAI (Typo) nhằm tô đỏ từ đó trên UI thay vì đánh trượt cả câu.

## 4. QUẢN LÝ AUDIO: `AudioPlayerViewModel`
- Sử dụng `AVAudioPlayer` để phát `audio_file` từ Bundle.
- **Cấu hình bắt buộc:** `AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)` để tiếng phát ra to, rõ ngay cả khi gạt nút Silent.
- **Tính năng:** Play/Pause, tua lại 5 giây (Rewind 5s), giảm tốc độ phát (0.75x rate).
- **Memory Safety:** Phải gọi `.stop()` và giải phóng bộ nhớ ngay khi View kích hoạt `onDisappear`.

## 5. ĐẶC TẢ GIAO DIỆN & USER FLOW: `MicroDictationView`
Tạo giao diện Focus Mode (ẩn Tab Bar, ẩn Navigation Bar mặc định). Chia màn hình làm 3 phần:

**Top Bar:** - Nút [X] bên trái để thoát. Cảnh báo mất dữ liệu nếu đang làm dở.
- Progress bar (hoặc Text) hiển thị "Station 1/4 - Micro-Dictation".
  
**Middle (Audio Control):**
- Nút Play/Pause to, rõ ràng ở giữa. Có hiệu ứng Waveform animation (tỏa sóng âm) mờ mờ khi đang phát nhạc.
- 2 nút phụ hai bên: "Rewind 5s" và "0.75x".
  
**Bottom (Input & Action):**
- `TextEditor` rộng rãi để người dùng gõ text. (Autocorrect: OFF để ép người dùng tự nhớ chính tả).
- Nút CTA (Call to Action) tràn viền dưới cùng. Sử dụng Keyboard Avoidance để đẩy nút này lên khi bàn phím mở.
- **Trạng thái CTA:** - Mặc định: Xám (Disabled).
  - Có text: Xanh (Enabled) -> Text: "Check Answer".
  - Bấm Check -> Sai: Rung Haptic, viền TextEditor đỏ, nút đổi thành "Try Again". Hiện tooltip (bóng thoại nhỏ) chứa `vietnamese_translation` nếu sai quá 3 lần.
  - Bấm Check -> Đúng: Nổ Confetti (nếu có thư viện hoặc hiệu ứng tự làm), nút thành màu Xanh lá -> Text: "Next Station".

## 6. YÊU CẦU THỰC THI CHO CLAUDE CODE
1. Bắt đầu bằng việc tạo Data Models và DTOs.
2. Viết `DictationScorer` với logic chuẩn hóa chuỗi chặt chẽ.
3. Setup `AudioPlayerViewModel`.
4. Lắp ráp UI vào `MicroDictationView` theo đúng Flow đã đặc tả. 
5. Tách code thành các View nhỏ (VD: `AudioControlBar`, `DictationInputArea`) để file không bị quá 400 dòng.