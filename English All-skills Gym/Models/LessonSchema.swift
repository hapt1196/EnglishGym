import Foundation

// MARK: - Lesson + LessonContent (both Hashable for NavigationLink)

struct Lesson: Codable, Identifiable, Hashable {
    let id: String
    let category: String
    let title: String
    let content: LessonContent

    enum CodingKeys: String, CodingKey {
        case id = "lesson_id"
        case category, title, content
    }
}

struct LessonContent: Codable, Hashable {
    let audioUrl: String?
    let targetTranscript: String?
    let vocabulary: [VocabularyItem]?
    let grammar: GrammarPoint?
    let writingPrompt: String?
    let writingAnswer: String?
    let speakingStages: SpeakingStages?

    enum CodingKeys: String, CodingKey {
        case audioUrl = "audio_url"
        case targetTranscript = "target_transcript"
        case vocabulary, grammar
        case writingPrompt = "writing_prompt"
        case writingAnswer = "writing_answer"
        case speakingStages = "stages"
    }
}

struct VocabularyItem: Codable, Identifiable, Hashable {
    var id: String
    let word: String
    let ipa: String
    let meaning: String
    let exampleSentence: String?
    let partOfSpeech: String?
    let wordRoot: String?

    init(word: String, ipa: String, meaning: String, exampleSentence: String? = nil, partOfSpeech: String? = nil, wordRoot: String? = nil) {
        self.id = word
        self.word = word
        self.ipa = ipa
        self.meaning = meaning
        self.exampleSentence = exampleSentence
        self.partOfSpeech = partOfSpeech
        self.wordRoot = wordRoot
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.word = try container.decode(String.self, forKey: .word)
        self.ipa = try container.decode(String.self, forKey: .ipa)
        self.meaning = try container.decode(String.self, forKey: .meaning)
        self.exampleSentence = try container.decodeIfPresent(String.self, forKey: .exampleSentence)
            ?? {
                // Fallback: check for flat "example" key used in A1 vocabulary decks
                let altContainer = try decoder.container(keyedBy: AltCodingKeys.self)
                return try altContainer.decodeIfPresent(String.self, forKey: .example)
            }()
        self.partOfSpeech = try container.decodeIfPresent(String.self, forKey: .partOfSpeech)
        self.wordRoot = try container.decodeIfPresent(String.self, forKey: .wordRoot)
        self.id = self.word  // id mirrors word
    }

    enum CodingKeys: String, CodingKey {
        case word, ipa, meaning
        case exampleSentence = "example_sentence"
        case partOfSpeech = "part_of_speech"
        case wordRoot = "word_root"
    }

    // swiftlint:disable:next indentation_width
    enum AltCodingKeys: String, CodingKey {
        case example = "example"
    }
}

struct GrammarPoint: Codable, Hashable {
    let point: String
    let question: String
    let correctAnswer: String

    enum CodingKeys: String, CodingKey {
        case point, question
        case correctAnswer = "correct_answer"
    }
}

// MARK: - Speaking Gym Schema

struct SpeakingStages: Codable, Hashable {
    let stage1Words: [SpeakingWordStage]
    let stage2Chunks: [SpeakingChunkStage]
    let stage3Sentences: [SpeakingSentenceStage]
    let stage4Monologue: SpeakingMonologueStage

    enum CodingKeys: String, CodingKey {
        case stage1Words = "stage_1_words"
        case stage2Chunks = "stage_2_chunks"
        case stage3Sentences = "stage_3_sentences"
        case stage4Monologue = "stage_4_monologue"
    }
}

struct SpeakingWordStage: Codable, Hashable {
    let id: String
    let target: String
    let ipa: String
    let audioUrl: String?
    let homophones: [String]?

    enum CodingKeys: String, CodingKey {
        case id, target, ipa, homophones
        case audioUrl = "audio_url"
    }
}

struct SpeakingChunkStage: Codable, Hashable {
    let id: String
    let target: String
    let audioUrl: String?
    let criticalPoints: [String]?

    enum CodingKeys: String, CodingKey {
        case id, target
        case audioUrl = "audio_url"
        case criticalPoints = "critical_points"
    }
}

struct SpeakingSentenceStage: Codable, Hashable {
    let id: String
    let target: String
    let audioUrl: String?

    enum CodingKeys: String, CodingKey {
        case id, target
        case audioUrl = "audio_url"
    }
}

struct SpeakingMonologueStage: Codable, Hashable {
    let id: String
    let prompt: String
    let targetKeywords: [String]
    let timeLimitSec: Int

    enum CodingKeys: String, CodingKey {
        case id, prompt
        case targetKeywords = "target_keywords"
        case timeLimitSec = "time_limit_sec"
    }
}
