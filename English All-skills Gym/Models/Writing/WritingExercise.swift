import Foundation

// MARK: - Writing Topic (Category)

struct WritingTopic: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String
    let colorHex: String
    let difficultyLevel: Int
    let estimatedMinutes: Int
    let exercises: [WritingExercise]

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, exercises
        case iconName = "icon_name"
        case colorHex = "color_hex"
        case difficultyLevel = "difficulty_level"
        case estimatedMinutes = "estimated_minutes"
    }
}

// MARK: - Writing Exercise (1 bài luyện tập = 4 trạm)

struct WritingExercise: Codable, Identifiable {
    let id: String
    let topicID: String
    let title: String
    let prompt: String

    // Each station's content
    let translation: TranslationExercise
    let expansion: ExpansionExercise
    let paraphrasing: ParaphrasingExercise
    let blockBuilding: BlockBuildingExercise

    // Optional: sample answer for result view
    let sampleAnswer: String?

    // Scoring weights (sum = 100)
    let scoringWeights: ScoringWeights?

    enum CodingKeys: String, CodingKey {
        case id, title, prompt
        case topicID = "topic_id"
        case translation
        case expansion
        case paraphrasing
        case blockBuilding = "block_building"
        case sampleAnswer = "sample_answer"
        case scoringWeights = "scoring_weights"
    }

    /// Returns station content by type
    func stationContent(for type: WritingStationType) -> StationContent {
        switch type {
        case .translation: return .translation(translation)
        case .expansion: return .expansion(expansion)
        case .paraphrasing: return .paraphrasing(paraphrasing)
        case .blockBuilding: return .blockBuilding(blockBuilding)
        }
    }

    /// All 4 stations in order
    var allStations: [WritingStationType] {
        [.translation, .expansion, .paraphrasing, .blockBuilding]
    }
}

// MARK: - Scoring Weights

struct ScoringWeights: Codable {
    let translation: Int
    let expansion: Int
    let paraphrasing: Int
    let blockBuilding: Int

    enum CodingKeys: String, CodingKey {
        case translation
        case expansion
        case paraphrasing
        case blockBuilding = "block_building"
    }

    /// Default weights: equal distribution
    static let equal = ScoringWeights(
        translation: 25,
        expansion: 25,
        paraphrasing: 25,
        blockBuilding: 25
    )

    /// Default weights for IELTS-style: heavier on block building
    static let ieltsStyle = ScoringWeights(
        translation: 20,
        expansion: 20,
        paraphrasing: 20,
        blockBuilding: 40
    )
}

// MARK: - User's Attempt Result (for persistence)

struct WritingAttempt: Codable, Identifiable {
    let id: String
    let exerciseID: String
    let startedAt: Date
    var completedAt: Date?

    // Station answers
    var translationAnswer: String?
    var expansionAnswer: String?
    var paraphrasingAnswer: String?
    var blockBuildingAnswers: [String]

    // Per-station results
    var translationPassed: Bool?
    var expansionPassed: Bool?
    var paraphrasingPassed: Bool?
    var blockBuildingPassed: Bool?

    // Total score (0-100)
    var totalScore: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case exerciseID = "exercise_id"
        case startedAt = "started_at"
        case completedAt = "completed_at"
        case translationAnswer = "translation_answer"
        case expansionAnswer = "expansion_answer"
        case paraphrasingAnswer = "paraphrasing_answer"
        case blockBuildingAnswers = "block_building_answers"
        case translationPassed = "translation_passed"
        case expansionPassed = "expansion_passed"
        case paraphrasingPassed = "paraphrasing_passed"
        case blockBuildingPassed = "block_building_passed"
        case totalScore = "total_score"
    }

    var isCompleted: Bool { completedAt != nil }

    var passedStationsCount: Int {
        [translationPassed, expansionPassed, paraphrasingPassed, blockBuildingPassed]
            .compactMap { $0 }
            .filter { $0 }
            .count
    }
}
