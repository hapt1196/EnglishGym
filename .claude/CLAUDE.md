# CLAUDE.md

File này cung cấp hướng dẫn cho Claude Code (claude.ai/code) khi làm việc với codebase này.

## Tổng quan dự án

**English All-skills Gym** — Ứng dụng iOS học tiếng Anh gồm 6 kỹ năng: Speaking, Listening, Reading, Writing, Grammar, Vocabulary. Được xây dựng bằng SwiftUI, SwiftData và các framework của Apple (Speech, AVFoundation, Swift Charts). Ràng buộc zero-server: toàn bộ nội dung nằm trong các file JSON đi kèm bundle.

- **Nền tảng**: iOS 18.6+
- **Kiến trúc**: `@MainActor` MVVM, lập trình hướng Protocol
- **Lưu trữ**: SwiftData (không dùng Core Data, không có backend)

## Build & Chạy

```bash
xcodebuild -project "English All-skills Gym.xcodeproj" \
  -scheme "English All-skills Gym" \
  -configuration Debug build
```

Mở `.xcodeproj` trong Xcode và nhấn ⌘R để chạy trên simulator hoặc thiết bị. Không dùng CocoaPods, SPM hay XcodeGen — các file nguồn được tự động nhận diện qua `PBXFileSystemSynchronizedRootGroup`.

**Chưa có test target.** Nếu thêm test, dùng `@MainActor` và `XCTest` với async/await.

## Các quy ước chính

### Thứ tự file
Luôn viết file theo thứ tự phụ thuộc: **Model → ViewModel → View**. Tuyệt đối không gộp nhiều lớp vào một file.

### SwiftData Models
- Tất cả `@Model` nằm trong `Models/`, được đăng ký trong `EnglishGymApp.swift` qua `Schema([...])`
- Seed dữ liệu từ JSON qua các service idempotent `upsert()` (`ReadingDataSeedingService`, `WritingDataSeedingService`) — an toàn khi gọi mỗi lần khởi động
- Không bao giờ giả sử database trống; luôn kiểm tra `id` trước khi insert

### State Machines
Module Writing dùng state machine drill 4 trạm trong `WritingDrillViewModel`, điều khiển bởi `WritingStationType`. Các chuyển trạm được quản lý tại đó — các view chỉ là nhận state, không chứa logic.

### Pure Scoring
Logic chấm điểm nằm trong `Scoring/Writing/WritingScorer.swift` dạng stateless struct. Giữ tách biệt khỏi SwiftUI và `ObservableObject` để dễ test.

### Speech & Audio
- Nhận diện giọng nói dùng `SFSpeechRecognizer.requiresOnDeviceRecognition = true` (offline, trên thiết bị)
- Luôn cấu hình `AVAudioSession` qua `AudioSessionManager` trước khi ghi hoặc phát âm thanh
- Xử lý audio nền phải off main thread; mọi thao tác `AVAudioEngine` chạy trên thread riêng

### Quyền riêng tư
Khi thêm tính năng dùng microphone hoặc nhận diện giọng nói, cần thêm các key `NSMicrophoneUsageDescription` / `NSSpeechRecognitionUsageDescription` vào `Info.plist`.

## Ghi chú kiến trúc

### Module Reading
Dùng model `ReadingTask` đa hình với các trường optional và enum discriminator `TaskType` (không cần protocol inheritance cho SwiftData). Chọn token cấp độ từ trong Station 1 dùng `FlowLayout` tự custom conforming SwiftUI `Layout` protocol.

### Module Vocabulary
Triển khai thuật toán spaced repetition SM-2 trong `VocabularyViewModel`. Ngưỡng graduation và logic hàng đợi hàng ngày nằm trong `Vocab_Business_Requirements.md`.

### Module Writing
Drill 4 trạm: Topic → Vocabulary → Draft → Review. Feedback và haptic nằm trong `Utils/Writing/WritingFeedback.swift`. Chuẩn hóa chuỗi (trim, lowercase, collapse whitespace) được tập trung trong `Utils/Writing/TextNormalizer.swift`.

## Tài nguyên

Nội dung đi kèm bundle nằm trong `Resources/Data/` và `Resources/ReadingData/`. Schema nội dung Reading được ghi chú trong `task/reading_module_architecture.md`. Design spec tổng quan và quy tắc code cho AI agent nằm trong `ProjectContext.md`.
