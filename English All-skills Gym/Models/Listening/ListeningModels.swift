import Foundation

// MARK: - Listening Station Type

enum ListeningStationType: Int, Codable, CaseIterable, Identifiable {
    case microDictation = 1
    case transcriptDetective = 2
    case visualMapping = 3
    case summaryGapfill = 4

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .microDictation: return "Micro-Dictation"
        case .transcriptDetective: return "Transcript Detective"
        case .visualMapping: return "Visual Mapping"
        case .summaryGapfill: return "Summary Gap-Fill"
        }
    }

    var instruction: String {
        switch self {
        case .microDictation: return "Listen and type exactly what you hear."
        case .transcriptDetective: return "Tap all the wrong words in the transcript."
        case .visualMapping: return "Drag each label to the correct zone on the map."
        case .summaryGapfill: return "Fill in the blanks with the keywords you heard."
        }
    }

    var colorHex: String {
        switch self {
        case .microDictation: return "#EF4444"    // Red
        case .transcriptDetective: return "#F59E0B" // Amber
        case .visualMapping: return "#8B5CF6"      // Purple
        case .summaryGapfill: return "#3B82F6"      // Blue
        }
    }

    var stationNumber: String {
        "Station \(rawValue)/4"
    }
}

// MARK: - Listening Category

struct ListeningCategory: Codable, Identifiable {
    let id: String
    let title: String
    let topics: [ListeningTopic]

    enum CodingKeys: String, CodingKey {
        case id = "category_id"
        case title = "category_title"
        case topics
    }
}

// MARK: - Listening Topic

struct ListeningTopic: Codable, Identifiable {
    let id: String
    let title: String
    let audioFile: String
    let totalDuration: Double
    let drills: [ListeningDrill]

    enum CodingKeys: String, CodingKey {
        case id = "topic_id"
        case title = "topic_title"
        case audioFile = "audio_file"
        case totalDuration = "total_duration"
        case drills
    }
}

// MARK: - Listening Drill

struct ListeningDrill: Codable, Identifiable {
    let id: String
    let drillType: ListeningDrillType
    let startTime: Double
    let endTime: Double

    // Station 1: Micro-Dictation
    let exactText: String?
    let vietnameseTranslation: String?

    // Station 2: Transcript Detective
    let transcriptText: String?
    let wrongWordsInTranscript: [String]?

    // Station 3: Visual Mapping
    let mapImageAsset: String?
    let dropZones: [DropZone]?
    let labels: [MapLabel]?

    // Station 4: Summary Gap-Fill
    let summaryText: String?
    let answers: [String]?

    enum CodingKeys: String, CodingKey {
        case id = "drill_id"
        case drillType = "drill_type"
        case startTime = "start_time"
        case endTime = "end_time"
        case exactText = "exact_text"
        case vietnameseTranslation = "vietnamese_translation"
        case transcriptText = "transcript_text"
        case wrongWordsInTranscript = "wrong_words_in_transcript"
        case mapImageAsset = "map_image_asset"
        case dropZones = "drop_zones"
        case labels
        case summaryText = "summary_text"
        case answers
    }
}

enum ListeningDrillType: String, Codable {
    case microDictation = "micro_dictation"
    case transcriptDetective = "transcript_detective"
    case visualMapping = "visual_mapping"
    case summaryGapfill = "summary_gap_fill"

    var stationType: ListeningStationType {
        switch self {
        case .microDictation: return .microDictation
        case .transcriptDetective: return .transcriptDetective
        case .visualMapping: return .visualMapping
        case .summaryGapfill: return .summaryGapfill
        }
    }
}

// MARK: - Visual Mapping: Drop Zone

struct DropZone: Codable, Identifiable {
    let id: String
    let xPercent: Double
    let yPercent: Double
    let correctLabel: String

    enum CodingKeys: String, CodingKey {
        case id
        case xPercent = "x_percent"
        case yPercent = "y_percent"
        case correctLabel = "correct_label"
    }
}

// MARK: - Visual Mapping: Map Label

struct MapLabel: Codable, Identifiable {
    let id: String
    let text: String

    enum CodingKeys: String, CodingKey {
        case id
        case text
    }
}

// MARK: - Feedback State (shared, already in WritingScore but scoped here for Listening)

enum ListeningFeedbackState: Equatable {
    case none
    case error(message: String)
    case correct

    var isCorrect: Bool {
        if case .correct = self { return true }
        return false
    }

    var isError: Bool {
        if case .error = self { return true }
        return false
    }
}

// MARK: - Dictation Result (per-station)

struct DictationResult {
    let passed: Bool
    let score: Int
    let feedbackMessage: String
    let wrongWordIndices: [Int]  // For highlighting wrong words

    static let zero = DictationResult(passed: false, score: 0, feedbackMessage: "", wrongWordIndices: [])
}

// MARK: - Listening Drill Result (full drill)

struct ListeningDrillResult: Identifiable {
    let id: String
    let drillID: String
    let completedAt: Date

    let station1Result: DictationResult
    let station2Result: DictationResult
    let station3Result: DictationResult
    let station4Result: DictationResult

    let station1Answer: String
    let station2TappedWrongIDs: [String]
    let station3DroppedMappings: [String: String]
    let station4Answers: [String]

    var totalScore: Int {
        (station1Result.score + station2Result.score +
         station3Result.score + station4Result.score) / 4
    }

    var passedStationsCount: Int {
        [station1Result, station2Result, station3Result, station4Result]
            .filter { $0.passed }.count
    }

    var allPassed: Bool {
        station1Result.passed && station2Result.passed &&
        station3Result.passed && station4Result.passed
    }

    var grade: ScoreGrade {
        switch totalScore {
        case 90...100: return .excellent
        case 70..<90: return .good
        case 50..<70: return .fair
        default: return .needsPractice
        }
    }
}
