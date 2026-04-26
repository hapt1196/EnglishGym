import Foundation
import SwiftUI
import SwiftData

// MARK: - Reading Drill ViewModel

/// Quản lý luồng drill với 4 stations: Scanning → Skimming → Reference → Comprehension.
/// Giống WritingDrillViewModel - đơn giản hóa UX.
@Observable @MainActor
final class ReadingDrillViewModel {

    // MARK: - Station Types

    enum Station: Int, CaseIterable {
        case scanning = 1
        case skimming = 2
        case reference = 3
        case comprehension = 4

        var title: String {
            switch self {
            case .scanning: return "Station 1"
            case .skimming: return "Station 2"
            case .reference: return "Station 3"
            case .comprehension: return "Station 4"
            }
        }

        var colorHex: String {
            switch self {
            case .scanning: return "#5856D6"
            case .skimming: return "#007AFF"
            case .reference: return "#FF9500"
            case .comprehension: return "#34C759"
            }
        }
    }

    // MARK: - CTA State

    enum FeedbackState {
        case none
        case correct
        case incorrect

        var isCorrect: Bool {
            self == .correct
        }
    }

    // MARK: - Properties

    let article: ReadingArticle

    var currentStation: Station = .scanning
    var feedbackState: FeedbackState = .none
    var feedbackMessage: String = ""

    // Scanning
    var selectedRange: Range<String.Index>?
    var isScanningAnswerRevealed = false

    // Skimming
    var currentSkimmingIndex = 0
    var skimmingCorrectCount = 0

    // Reference
    var selectedReferenceOption: String?

    // Comprehension
    var currentComprehensionIndex = 0
    var comprehensionCorrectCount = 0

    // Score tracking
    private(set) var stationScores: [Station: Int] = [:]

    // MARK: - Computed Properties

    var currentStationText: String {
        switch currentStation {
        case .scanning: return "Scanning"
        case .skimming: return "Skimming"
        case .reference: return "Reference"
        case .comprehension: return "Comprehension"
        }
    }

    var ctaButtonText: String {
        switch feedbackState {
        case .none:
            return "Check"
        case .correct:
            return currentStation == .comprehension ? "Finish" : "Next"
        case .incorrect:
            return "Try Again"
        }
    }

    var isCTADisabled: Bool {
        switch currentStation {
        case .scanning:
            return selectedRange == nil
        case .skimming:
            return currentStation == .skimming && true
        case .reference:
            return selectedReferenceOption == nil
        case .comprehension:
            return true
        }
    }

    var progressText: String {
        "\(currentStation.rawValue)/4"
    }

    var totalScore: Int {
        guard !stationScores.isEmpty else { return 0 }
        return stationScores.values.reduce(0, +) / stationScores.count
    }

    var hasAnyInput: Bool {
        selectedRange != nil || selectedReferenceOption != nil
    }

    // MARK: - Task Accessors

    var scanningTask: ReadingTask? {
        article.tasks.first { $0.taskType == TaskType.scanning.rawValue }
    }

    var scanningParagraph: ReadingParagraph? {
        guard let task = scanningTask else { return nil }
        return article.paragraphs.first { $0.id == task.paragraphID }
    }

    var skimmingTasks: [ReadingTask] {
        article.tasks.filter { $0.taskType == TaskType.skimming.rawValue }
    }

    var currentSkimmingTask: ReadingTask? {
        guard currentSkimmingIndex < skimmingTasks.count else { return nil }
        return skimmingTasks[currentSkimmingIndex]
    }

    var currentSkimmingParagraph: ReadingParagraph? {
        guard let task = currentSkimmingTask else { return nil }
        return article.paragraphs.first { $0.id == task.paragraphID }
    }

    var referenceTask: ReadingTask? {
        article.tasks.first { $0.taskType == TaskType.reference.rawValue }
    }

    var referenceParagraph: ReadingParagraph? {
        guard let task = referenceTask else { return nil }
        return article.paragraphs.first { $0.id == task.paragraphID }
    }

    var comprehensionTasks: [ReadingTask] {
        article.tasks.filter { $0.taskType == TaskType.comprehension.rawValue }
    }

    var currentComprehensionTask: ReadingTask? {
        guard currentComprehensionIndex < comprehensionTasks.count else { return nil }
        return comprehensionTasks[currentComprehensionIndex]
    }

    var currentComprehensionParagraph: ReadingParagraph? {
        guard let task = currentComprehensionTask else { return nil }
        return article.paragraphs.first { $0.id == task.paragraphID }
    }

    // MARK: - Init

    init(article: ReadingArticle) {
        self.article = article
    }

    // MARK: - Actions

    func onInputChanged() {
        // Called when user input changes - for scanning this validates selection
        if currentStation == .scanning && selectedRange != nil {
            // Selection made, CTA will be enabled
        }
    }

    func ctaButtonTapped() {
        switch currentStation {
        case .scanning:
            checkScanningAnswer()
        case .skimming:
            // Handled by submitSkimmingAnswer
            break
        case .reference:
            checkReferenceAnswer()
        case .comprehension:
            // Handled by submitComprehensionAnswer
            break
        }
    }

    // MARK: - Scanning

    func checkScanningAnswer() {
        guard let task = scanningTask,
              let range = selectedRange,
              let paragraph = scanningParagraph else {
            feedbackState = .incorrect
            feedbackMessage = "Please select the answer"
            return
        }

        let selected = String(paragraph.body[range]).trimmingCharacters(in: .whitespacesAndNewlines)
        let correct = task.correctAnswer ?? ""
        let isCorrect = selected == correct || selected.contains(correct)

        task.isCorrect = isCorrect
        task.userAnswer = selected
        isScanningAnswerRevealed = true

        if isCorrect {
            feedbackState = .correct
            feedbackMessage = "Correct!"
        } else {
            feedbackState = .incorrect
            feedbackMessage = "Incorrect. The answer is: \(correct)"
        }
    }

    // MARK: - Skimming

    func submitSkimmingAnswer(_ heading: String) {
        guard let task = currentSkimmingTask else { return }

        let isCorrect = heading == task.correctHeading
        task.isCorrect = isCorrect
        task.userAnswer = heading

        if isCorrect {
            skimmingCorrectCount += 1
        }

        if currentSkimmingIndex < skimmingTasks.count - 1 {
            currentSkimmingIndex += 1
        } else {
            // Finished all skimming tasks
            let score = skimmingTasks.isEmpty ? 0 : Int((Double(skimmingCorrectCount) / Double(skimmingTasks.count)) * 100)
            stationScores[.skimming] = score
            feedbackState = .correct
            feedbackMessage = "Completed skimming!"
        }
    }

    // MARK: - Reference

    func checkReferenceAnswer() {
        guard let task = referenceTask,
              let option = selectedReferenceOption else {
            feedbackState = .incorrect
            feedbackMessage = "Please select an answer"
            return
        }

        let isCorrect = option == task.correctOption
        task.isCorrect = isCorrect
        task.userAnswer = option

        if isCorrect {
            feedbackState = .correct
            feedbackMessage = "Correct!"
            stationScores[.reference] = 100
        } else {
            feedbackState = .incorrect
            feedbackMessage = "Incorrect. The correct answer is \(task.correctOption ?? "B")."
        }
    }

    // MARK: - Comprehension

    func submitComprehensionAnswer(_ verdict: String) {
        guard let task = currentComprehensionTask else { return }

        let isCorrect = verdict == task.correctVerdict
        task.isCorrect = isCorrect
        task.userVerdict = verdict

        if isCorrect {
            comprehensionCorrectCount += 1
        }

        if currentComprehensionIndex < comprehensionTasks.count - 1 {
            currentComprehensionIndex += 1
        } else {
            // Finished all comprehension tasks
            let score = comprehensionTasks.isEmpty ? 0 : Int((Double(comprehensionCorrectCount) / Double(comprehensionTasks.count)) * 100)
            stationScores[.comprehension] = score
            feedbackState = .correct
            feedbackMessage = "Completed comprehension!"
        }
    }

    // MARK: - Navigation

    func moveToNextStation() {
        feedbackState = .none
        feedbackMessage = ""

        switch currentStation {
        case .scanning:
            // Record scanning score
            if let task = scanningTask {
                let score = (task.isCorrect == true) ? 100 : 0
                stationScores[.scanning] = score
            }
            currentStation = .skimming
            currentSkimmingIndex = 0
            skimmingCorrectCount = 0

        case .skimming:
            currentStation = .reference
            selectedReferenceOption = nil

        case .reference:
            currentStation = .comprehension
            currentComprehensionIndex = 0
            comprehensionCorrectCount = 0

        case .comprehension:
            // Will be handled by caller to show result
            break
        }

        resetStationState()
    }

    func resetStationState() {
        selectedRange = nil
        isScanningAnswerRevealed = false
    }

    // MARK: - Finish

    func buildDrillResult() -> ReadingDrillResult {
        let scanningScore = stationScores[.scanning] ?? 0
        let skimmingScore = stationScores[.skimming] ?? 0
        let referenceScore = stationScores[.reference] ?? 0
        let comprehensionScore = stationScores[.comprehension] ?? 0

        return ReadingDrillResult(
            article: article,
            totalScore: totalScore,
            scanningScore: scanningScore,
            skimmingScore: skimmingScore,
            referenceScore: referenceScore,
            comprehensionScore: comprehensionScore,
            allPassed: totalScore >= 70
        )
    }
}

// MARK: - Result Model

struct ReadingDrillResult {
    let article: ReadingArticle
    let totalScore: Int
    let scanningScore: Int
    let skimmingScore: Int
    let referenceScore: Int
    let comprehensionScore: Int
    let allPassed: Bool
}
