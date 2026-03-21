import Foundation
import os.log

// MARK: - Listening Data Seeding Service

/// Seed Listening categories & drills từ JSON files.
/// Non-SwiftData: data là Codable structs.
final class ListeningDataSeedingService {

    static let shared = ListeningDataSeedingService()
    private init() {}

    private let logger = Logger(subsystem: "com.englishgym", category: "ListeningSeeding")
    private var cache: [String: [ListeningCategory]] = [:]

    // MARK: - Load All Categories

    func loadCategories() -> [ListeningCategory] {
        let fileNames = [
            "SampleListeningLessons"
        ]
        print("🔵 ListeningDataSeedingService.loadCategories() called")
        let result = fileNames.flatMap { loadCategories(named: $0) }
        print("🔵 Loaded \(result.count) listening categories")
        return result
    }

    func loadCategories(named fileName: String) -> [ListeningCategory] {
        if let cached = cache[fileName] { return cached }

        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            logger.error("Khong tim thay \(fileName).json trong bundle.")
            return []
        }

        let decoder = JSONDecoder()
        do {
            let categories = try decoder.decode([ListeningCategory].self, from: data)
            cache[fileName] = categories
            logger.info("Loaded \(categories.count) Listening categories.")
            return categories
        } catch {
            logger.error("Loi parse JSON \(fileName): \(error.localizedDescription)")
            return []
        }
    }

    // MARK: - Load by ID

    func loadCategory(id: String) -> ListeningCategory? {
        loadCategories().first { $0.id == id }
    }

    func loadTopic(id: String) -> ListeningTopic? {
        loadCategories().flatMap { $0.topics }.first { $0.id == id }
    }

    func loadDrill(drillId: String) -> ListeningDrill? {
        loadCategories().flatMap { $0.topics.flatMap { $0.drills } }.first { $0.id == drillId }
    }
}
