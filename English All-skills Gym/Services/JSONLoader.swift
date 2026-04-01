import Foundation
import os.log

/// Singleton service để đọc và parse dữ liệu tử Master JSON (SampleLessons.json)
class JSONLoader {
    static let shared = JSONLoader()
    private let logger = Logger(subsystem: "com.englishgym", category: "JSONLoader")
    
    private init() {}
    
    /// Đọc toàn bộ danh sách bài học
    func loadLessons() -> [Lesson] {
        guard let url = Bundle.main.url(forResource: "SampleLessons", withExtension: "json") else {
            logger.error("Không tìm thấy file SampleLessons.json trong Bundle.")
            return []
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let lessons = try decoder.decode([Lesson].self, from: data)
            logger.info("Load thành công \(lessons.count) bài học.")
            return lessons
        } catch {
            logger.error("Lỗi parse JSON: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Lấy danh sách lesson theo kỹ năng (ví dụ: "vocab" → "vocab_01")
    func getLessons(for skillPrefix: String) -> [Lesson] {
        let all = loadLessons()
        return all.filter { lesson in
            // Match by category field OR by id prefix
            lesson.category.lowercased().contains(skillPrefix.lowercased())
            || lesson.id.lowercased().hasPrefix(skillPrefix.lowercased())
        }
    }

    /// Đọc danh sách bài Listening
    func loadListeningLessons() -> [ListeningCategory] {
        ListeningDataSeedingService.shared.loadCategories()
    }
}
