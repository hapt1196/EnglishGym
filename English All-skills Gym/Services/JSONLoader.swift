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
    
    /// Lấy danh sách lesson theo kỹ năng (ví dụ: category)
    func getLessons(for skillPrefix: String) -> [Lesson] {
        let all = loadLessons()
        return all.filter { $0.id.hasPrefix(skillPrefix) }
    }

    /// Đọc danh sách bài Listening
    func loadListeningLessons() -> [ListeningCategory] {
        ListeningDataSeedingService.shared.loadCategories()
    }
}
