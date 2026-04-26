import Foundation

// MARK: - Writing Station Type

enum WritingStationType: Int, Codable, CaseIterable, Identifiable {
    case translation = 1
    case expansion = 2
    case paraphrasing = 3
    case blockBuilding = 4

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .translation: return "Translation"
        case .expansion: return "Expansion"
        case .paraphrasing: return "Paraphrasing"
        case .blockBuilding: return "Block-Building"
        }
    }

    var instruction: String {
        switch self {
        case .translation: return "Translate this sentence to English."
        case .expansion: return "Expand this sentence using the suggested words."
        case .paraphrasing: return "Rewrite the sentence."
        case .blockBuilding: return "Build a logical paragraph."
        }
    }

    var colorHex: String {
        switch self {
        case .translation: return "#EF4444"    // Red
        case .expansion: return "#F59E0B"      // Amber
        case .paraphrasing: return "#F97316"   // Orange
        case .blockBuilding: return "#3B82F6"  // Blue
        }
    }

    var stationNumber: String {
        "Station \(rawValue)/4"
    }
}

// MARK: - Station 1: Precision Translation

struct TranslationExercise: Codable, Identifiable {
    let id: String
    let promptVietnamese: String
    let requiredKeywords: [String]
    let acceptableAnswers: [String]?

    enum CodingKeys: String, CodingKey {
        case id
        case promptVietnamese = "prompt_vietnamese"
        case requiredKeywords = "required_keywords"
        case acceptableAnswers = "acceptable_answers"
    }
}

// MARK: - Station 2: Sentence Expansion

struct ExpansionExercise: Codable, Identifiable {
    let id: String
    let resultSentence: String
    let targetKeywords: [String]
    let hint: String?
    let vietnameseMeaning: String

    enum CodingKeys: String, CodingKey {
        case id
        case resultSentence = "result_sentence"
        case targetKeywords = "target_keywords"
        case hint
        case vietnameseMeaning = "vietnamese_meaning"
    }
}

// MARK: - Station 3: Paraphrasing

struct ParaphrasingExercise: Codable, Identifiable {
    let id: String
    let originalSentence: String
    let prefixText: String
    let acceptedAnswers: [String]

    enum CodingKeys: String, CodingKey {
        case id
        case originalSentence = "original_sentence"
        case prefixText = "prefix_text"
        case acceptedAnswers = "accepted_answers"
    }
}

// MARK: - Station 4: Block-Building

struct BlockBuildingExercise: Codable, Identifiable {
    let id: String
    let topic: String
    let topicSentenceHint: String
    let explanationHint: String
    let exampleHint: String
    let minimumWordsPerBlock: Int
    let sampleAnswer: String?

    enum CodingKeys: String, CodingKey {
        case id
        case topic
        case topicSentenceHint = "topic_sentence_hint"
        case explanationHint = "explanation_hint"
        case exampleHint = "example_hint"
        case minimumWordsPerBlock = "minimum_words_per_block"
        case sampleAnswer = "sample_answer"
    }
}

// MARK: - Polymorphic Station Content

enum StationContent: Codable, Identifiable {
    case translation(TranslationExercise)
    case expansion(ExpansionExercise)
    case paraphrasing(ParaphrasingExercise)
    case blockBuilding(BlockBuildingExercise)

    var id: String {
        switch self {
        case .translation(let ex): return ex.id
        case .expansion(let ex): return ex.id
        case .paraphrasing(let ex): return ex.id
        case .blockBuilding(let ex): return ex.id
        }
    }

    private enum CodingKeys: String, CodingKey {
        case type
        case data
    }

    private enum ContentType: String, Codable {
        case translation
        case expansion
        case paraphrasing
        case blockBuilding = "block_building"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(ContentType.self, forKey: .type)

        switch type {
        case .translation:
            let data = try container.decode(TranslationExercise.self, forKey: .data)
            self = .translation(data)
        case .expansion:
            let data = try container.decode(ExpansionExercise.self, forKey: .data)
            self = .expansion(data)
        case .paraphrasing:
            let data = try container.decode(ParaphrasingExercise.self, forKey: .data)
            self = .paraphrasing(data)
        case .blockBuilding:
            let data = try container.decode(BlockBuildingExercise.self, forKey: .data)
            self = .blockBuilding(data)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        switch self {
        case .translation(let ex):
            try container.encode(ContentType.translation, forKey: .type)
            try container.encode(ex, forKey: .data)
        case .expansion(let ex):
            try container.encode(ContentType.expansion, forKey: .type)
            try container.encode(ex, forKey: .data)
        case .paraphrasing(let ex):
            try container.encode(ContentType.paraphrasing, forKey: .type)
            try container.encode(ex, forKey: .data)
        case .blockBuilding(let ex):
            try container.encode(ContentType.blockBuilding, forKey: .type)
            try container.encode(ex, forKey: .data)
        }
    }
}
