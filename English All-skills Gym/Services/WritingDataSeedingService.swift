import Foundation
import os.log

// MARK: - Writing Data Seeding Service

/// Seed Writing topics & exercises từ JSON files.
/// Non-SwiftData: data là Codable structs, không cần ModelContext.
final class WritingDataSeedingService {

    static let shared = WritingDataSeedingService()
    private init() {}

    private let logger = Logger(subsystem: "com.englishgym", category: "WritingSeeding")
    private var cache: [String: WritingTopic] = [:]

    /// Load all Writing topics.
    func loadTopics() -> [WritingTopic] {
        let fileNames = [
            "Writing_AcademicVocabulary",
            "Writing_FormalLetters",
            "Writing_IELTSTask2"
        ]

        return fileNames.compactMap { loadTopic(named: $0) }
    }

    /// Load a single topic by file name (without .json).
    func loadTopic(named fileName: String) -> WritingTopic? {
        if let cached = cache[fileName] { return cached }

        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            logger.error("Khong tim thay \(fileName).json trong bundle.")
            return nil
        }

        let decoder = JSONDecoder()
        do {
            let topic = try decoder.decode(WritingTopic.self, from: data)
            cache[fileName] = topic
            logger.info("Loaded Writing topic: \(topic.title)")
            return topic
        } catch {
            logger.error("Loi parse JSON \(fileName): \(error.localizedDescription)")
            return nil
        }
    }

    /// Load a single topic by ID.
    func loadTopic(id: String) -> WritingTopic? {
        loadTopics().first { $0.id == id }
    }

    /// Load a single exercise by ID across all topics.
    func loadExercise(id: String) -> WritingExercise? {
        loadTopics().flatMap { $0.exercises }.first { $0.id == id }
    }
}
