import Foundation

// MARK: - Feedback State

enum StationFeedbackState: Equatable {
    case none
    case error(message: String)
    case correct
    case softPass(charDifference: Int)

    var isCorrect: Bool {
        if case .correct = self { return true }
        return false
    }

    var isError: Bool {
        if case .error = self { return true }
        return false
    }

    var isSoftPass: Bool {
        if case .softPass = self { return true }
        return false
    }
}

// MARK: - Writing Score Result

struct WritingScoreResult {
    let stationType: WritingStationType
    let passed: Bool
    let score: Int
    let feedbackMessage: String
    let detailedFeedback: [String]

    static func zero(for type: WritingStationType) -> WritingScoreResult {
        WritingScoreResult(
            stationType: type,
            passed: false,
            score: 0,
            feedbackMessage: "",
            detailedFeedback: []
        )
    }
}

// MARK: - Writing Drill Result (full drill result)

struct WritingDrillResult: Identifiable {
    let id: String
    let exerciseID: String
    let completedAt: Date

    // Per-station results
    let station1Result: WritingScoreResult
    let station2Result: WritingScoreResult
    let station3Result: WritingScoreResult
    let station4Result: WritingScoreResult

    // User answers
    let station1Answer: String
    let station2Answer: String
    let station3Answer: String
    let station4Answers: [String]

    // Sample answer for reference
    let sampleAnswer: String?

    // Computed total score
    var totalScore: Int {
        (station1Result.score + station2Result.score +
         station3Result.score + station4Result.score) / 4
    }

    // Computed pass rate
    var passRate: Double {
        let passed = [station1Result, station2Result, station3Result, station4Result]
            .filter { $0.passed }
            .count
        return Double(passed) / 4.0 * 100.0
    }

    // Number of stations passed
    var passedStationsCount: Int {
        [station1Result, station2Result, station3Result, station4Result]
            .filter { $0.passed }
            .count
    }

    // All stations passed?
    var allPassed: Bool {
        station1Result.passed && station2Result.passed &&
        station3Result.passed && station4Result.passed
    }

    // Score grade
    var grade: ScoreGrade {
        switch totalScore {
        case 90...100: return .excellent
        case 70..<90: return .good
        case 50..<70: return .fair
        default: return .needsPractice
        }
    }

    // Combined paragraph from block building
    var combinedParagraph: String {
        station4Answers.joined(separator: " ")
    }
}

// MARK: - Score Grade

enum ScoreGrade: String {
    case excellent = "Excellent"
    case good = "Good"
    case fair = "Fair"
    case needsPractice = "Needs Practice"

    var colorHex: String {
        switch self {
        case .excellent: return "#22C55E"   // Green
        case .good: return "#3B82F6"         // Blue
        case .fair: return "#F59E0B"         // Amber
        case .needsPractice: return "#EF4444" // Red
        }
    }

    var emoji: String {
        switch self {
        case .excellent: return "🏆"
        case .good: return "👍"
        case .fair: return "📝"
        case .needsPractice: return "💪"
        }
    }

    var encouragementMessage: String {
        switch self {
        case .excellent: return "Outstanding work! You've mastered this topic."
        case .good: return "Great job! You're on the right track."
        case .fair: return "Not bad! Keep practicing to improve."
        case .needsPractice: return "Don't give up! Practice makes perfect."
        }
    }
}

// MARK: - Writing Drill Progress (transient state during drill)

struct WritingDrillProgress {
    var currentStation: WritingStationType = .translation
    var stationInputs: [WritingStationType: String] = [:]
    var blockBuildingInputs: [String] = ["", "", ""]

    var currentInput: String {
        get {
            if currentStation == .blockBuilding { return "" }
            return stationInputs[currentStation] ?? ""
        }
        set {
            if currentStation != .blockBuilding {
                stationInputs[currentStation] = newValue
            }
        }
    }

    var feedbackState: StationFeedbackState = .none

    mutating func reset() {
        currentStation = .translation
        stationInputs.removeAll()
        blockBuildingInputs = ["", "", ""]
        feedbackState = .none
    }

    mutating func moveToNextStation() {
        guard let nextStation = WritingStationType(rawValue: currentStation.rawValue + 1) else {
            return
        }
        currentStation = nextStation
        feedbackState = .none
    }

    var isLastStation: Bool {
        currentStation == .blockBuilding
    }

    var stationProgress: Int {
        currentStation.rawValue
    }

    var allBlockInputsFilled: Bool {
        blockBuildingInputs.allSatisfy { $0.split(separator: " ").count >= 5 }
    }

    var hasAnyInput: Bool {
        if currentStation == .blockBuilding {
            return allBlockInputsFilled
        }
        return !currentInput.trimmingCharacters(in: .whitespaces).isEmpty
    }
}
