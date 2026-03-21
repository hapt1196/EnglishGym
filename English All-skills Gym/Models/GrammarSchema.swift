import Foundation

// MARK: - Grammar Deck (top-level container)

struct GrammarDeck: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String
    let topics: [GrammarTopic]

    var totalTopics: Int { topics.count }

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, topics
        case iconName = "icon_name"
    }
}

// MARK: - Grammar Topic (bài học trong deck)

struct GrammarTopic: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let estimatedMinutes: Int
    let theoryCards: [TheoryCard]
    let exercises: GrammarExercises

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, exercises
        case estimatedMinutes = "estimated_minutes"
        case theoryCards = "theory_cards"
    }
}

// MARK: - Step 0: Theory Cards

struct TheoryCard: Codable, Identifiable {
    let id: String
    let cardType: TheoryCardType
    let title: String
    let body: String
    let exampleSentence: String?
    let formulaHighlights: [String]?

    enum CodingKeys: String, CodingKey {
        case id, title, body
        case cardType = "card_type"
        case exampleSentence = "example_sentence"
        case formulaHighlights = "formula_highlights"
    }
}

enum TheoryCardType: String, Codable {
    case formula  // Công thức
    case signal   // Dấu hiệu nhận biết
    case example  // Câu ví dụ
}

// MARK: - Exercises Container

struct GrammarExercises: Codable {
    let errorCorrections: [ErrorCorrectionExercise]
    let sentenceBuildings: [SentenceBuildingExercise]
    let transformations: [TransformationExercise]

    enum CodingKeys: String, CodingKey {
        case errorCorrections = "error_corrections"
        case sentenceBuildings = "sentence_buildings"
        case transformations = "transformations"
    }
}

// MARK: - Step 1: Error Correction

/// Người dùng tap vào từ sai → gõ lại từ đúng
struct ErrorCorrectionExercise: Codable, Identifiable {
    let id: String
    let sentence: String           // "She go to school every day."
    let wrongWord: String          // "go"
    let wrongWordIndex: Int        // vị trí từ (0-indexed khi split theo khoảng trắng)
    let correctWord: String        // "goes"
    let explanation: String

    enum CodingKeys: String, CodingKey {
        case id, sentence, explanation
        case wrongWord = "wrong_word"
        case wrongWordIndex = "wrong_word_index"
        case correctWord = "correct_word"
    }
}

// MARK: - Step 2: Sentence Building (Drag & Drop)

/// Người dùng kéo thả các tokens thành câu hoàn chỉnh
struct SentenceBuildingExercise: Codable, Identifiable {
    let id: String
    let vietnameseMeaning: String  // "Cô ấy đi học mỗi ngày."
    let correctSentence: String    // "She goes to school every day ."

    /// Tokens được shuffle lúc runtime từ correctSentence
    var shuffledTokens: [String] {
        correctSentence.split(separator: " ").map(String.init).shuffled()
    }

    enum CodingKeys: String, CodingKey {
        case id
        case vietnameseMeaning = "vietnamese_meaning"
        case correctSentence = "correct_sentence"
    }
}

// MARK: - Step 3: Contextual Transformation

/// Người dùng điền vào ô trống — hỗ trợ nhiều đáp án chấp nhận được
struct TransformationExercise: Codable, Identifiable {
    let id: String
    let promptSentence: String     // "She ___ (not/finish) her work yet."
    let hint: String               // "(not/finish)"
    let acceptedAnswers: [String]  // ["has not finished", "hasn't finished"]
    let answerRegex: String?       // Optional: "has(n't| not) finished"
    let explanation: String

    enum CodingKeys: String, CodingKey {
        case id, hint, explanation
        case promptSentence = "prompt_sentence"
        case acceptedAnswers = "accepted_answers"
        case answerRegex = "answer_regex"
    }
}
