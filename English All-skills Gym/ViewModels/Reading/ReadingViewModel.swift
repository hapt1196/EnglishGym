import Foundation
import SwiftData
import Combine

// MARK: - Reading ViewModel

@MainActor
class ReadingViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var currentArticle: ReadingArticle?
    @Published var currentStation: Int = 0 // 0-3 for 4 stations
    @Published var isLoading = false

    // Scanning station
    @Published var scanningTask: ReadingTask?
    @Published var scanningParagraph: ReadingParagraph?
    @Published var selectedRange: Range<String.Index>?
    @Published var isScanningAnswerRevealed = false

    // Skimming station
    @Published var skimmingTasks: [ReadingTask] = []
    @Published var currentSkimmingIndex = 0

    // Reference station
    @Published var referenceTask: ReadingTask?
    @Published var referenceParagraph: ReadingParagraph?
    @Published var selectedReferenceOption: String?

    // Comprehension station
    @Published var comprehensionTasks: [ReadingTask] = []
    @Published var currentComprehensionIndex = 0

    // Score tracking
    @Published var stationScores: [Int: Int] = [:] // station -> score

    // MARK: - Private Properties

    private let modelContext: ModelContext

    // MARK: - Initialization

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Load Article

    func loadArticle(_ article: ReadingArticle) {
        currentArticle = article
        currentStation = 0

        // Reset state
        resetStationState()

        // Update last accessed
        article.lastAccessedAt = Date()

        // Load first station
        loadStation(0)
    }

    // MARK: - Station Navigation

    func loadStation(_ station: Int) {
        resetStationState()
        currentStation = station

        guard let article = currentArticle else { return }

        switch station {
        case 0: // Scanning
            loadScanningTask(from: article)
        case 1: // Skimming
            loadSkimmingTasks(from: article)
        case 2: // Reference
            loadReferenceTask(from: article)
        case 3: // Comprehension
            loadComprehensionTasks(from: article)
        default:
            break
        }
    }

    func nextStation() {
        let next = currentStation + 1
        if next < 4 {
            recordStationScore()
            loadStation(next)
        } else {
            finishArticle()
        }
    }

    func previousStation() {
        if currentStation > 0 {
            loadStation(currentStation - 1)
        }
    }

    // MARK: - Scanning Methods

    private func loadScanningTask(from article: ReadingArticle) {
        let scanningTasks = article.tasks.filter { $0.taskType == TaskType.scanning.rawValue }
        scanningTask = scanningTasks.first

        if let task = scanningTask,
           let paragraph = article.paragraphs.first(where: { $0.id == task.paragraphID }) {
            scanningParagraph = paragraph
        }
    }

    func checkScanningAnswer() {
        guard let task = scanningTask,
              let range = selectedRange,
              let paragraph = scanningParagraph else { return }

        let selected = String(paragraph.body[range])
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let correct = task.correctAnswer ?? ""

        let isCorrect = selected == correct || selected.contains(correct)
        task.isCorrect = isCorrect
        task.userAnswer = selected
        isScanningAnswerRevealed = true

        saveContext()
    }

    // MARK: - Skimming Methods

    private func loadSkimmingTasks(from article: ReadingArticle) {
        skimmingTasks = article.tasks.filter { $0.taskType == TaskType.skimming.rawValue }
        currentSkimmingIndex = 0
    }

    func submitSkimmingAnswer(_ heading: String) {
        guard currentSkimmingIndex < skimmingTasks.count else { return }

        let task = skimmingTasks[currentSkimmingIndex]
        let isCorrect = heading == task.correctHeading
        task.isCorrect = isCorrect
        task.userAnswer = heading

        saveContext()

        // Auto advance after submission
        if currentSkimmingIndex < skimmingTasks.count - 1 {
            currentSkimmingIndex += 1
        }
    }

    var currentSkimmingTask: ReadingTask? {
        guard currentSkimmingIndex < skimmingTasks.count else { return nil }
        return skimmingTasks[currentSkimmingIndex]
    }

    var currentSkimmingParagraph: ReadingParagraph? {
        guard let task = currentSkimmingTask,
              let article = currentArticle else { return nil }
        return article.paragraphs.first(where: { $0.id == task.paragraphID })
    }

    // MARK: - Reference Methods

    private func loadReferenceTask(from article: ReadingArticle) {
        let refTasks = article.tasks.filter { $0.taskType == TaskType.reference.rawValue }
        referenceTask = refTasks.first

        if let task = referenceTask,
           let paragraph = article.paragraphs.first(where: { $0.id == task.paragraphID }) {
            referenceParagraph = paragraph
        }
    }

    func submitReferenceAnswer(_ option: String) {
        guard let task = referenceTask else { return }

        let isCorrect = option == task.correctOption
        task.isCorrect = isCorrect
        task.userAnswer = option
        selectedReferenceOption = option

        saveContext()
    }

    // MARK: - Comprehension Methods

    private func loadComprehensionTasks(from article: ReadingArticle) {
        comprehensionTasks = article.tasks.filter { $0.taskType == TaskType.comprehension.rawValue }
        currentComprehensionIndex = 0
    }

    func submitComprehensionAnswer(_ verdict: String) {
        guard currentComprehensionIndex < comprehensionTasks.count else { return }

        let task = comprehensionTasks[currentComprehensionIndex]
        let isCorrect = verdict == task.correctVerdict
        task.isCorrect = isCorrect
        task.userVerdict = verdict

        saveContext()

        // Auto advance
        if currentComprehensionIndex < comprehensionTasks.count - 1 {
            currentComprehensionIndex += 1
        }
    }

    var currentComprehensionTask: ReadingTask? {
        guard currentComprehensionIndex < comprehensionTasks.count else { return nil }
        return comprehensionTasks[currentComprehensionIndex]
    }

    var currentComprehensionParagraph: ReadingParagraph? {
        guard let task = currentComprehensionTask,
              let article = currentArticle else { return nil }
        return article.paragraphs.first(where: { $0.id == task.paragraphID })
    }

    // MARK: - Score Calculation

    private func recordStationScore() {
        guard let article = currentArticle else { return }

        let tasks = article.tasks.filter { $0.taskType == stationTaskType(currentStation).rawValue }
        let correctCount = tasks.filter { $0.isCorrect == true }.count
        let score = tasks.isEmpty ? 0 : Int((Double(correctCount) / Double(tasks.count)) * 100)

        stationScores[currentStation] = score
    }

    private func stationTaskType(_ station: Int) -> TaskType {
        switch station {
        case 0: return .scanning
        case 1: return .skimming
        case 2: return .reference
        case 3: return .comprehension
        default: return .scanning
        }
    }

    var totalScore: Int {
        guard !stationScores.isEmpty else { return 0 }
        let total = stationScores.values.reduce(0, +)
        return total / stationScores.count
    }

    // MARK: - Finish Article

    private func finishArticle() {
        recordStationScore()

        guard let article = currentArticle else { return }

        article.bestScore = totalScore
        article.isCompleted = true

        // Create skill record for progress tracking
        let record = SkillRecord(
            skillName: "Reading",
            lessonId: article.id,
            score: Double(totalScore),
            xpEarned: totalScore
        )
        modelContext.insert(record)

        saveContext()
    }

    // MARK: - Reset State

    private func resetStationState() {
        selectedRange = nil
        isScanningAnswerRevealed = false
        selectedReferenceOption = nil
        // Keep skimming and comprehension indexes for review
    }

    // MARK: - Save Context

    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }

    // MARK: - Computed Properties

    var currentParagraph: ReadingParagraph? {
        switch currentStation {
        case 0: return scanningParagraph
        case 2: return referenceParagraph
        case 3: return currentComprehensionParagraph
        default: return nil
        }
    }

    var canGoNext: Bool {
        switch currentStation {
        case 0: return isScanningAnswerRevealed
        case 1: return currentSkimmingIndex >= skimmingTasks.count
        case 2: return selectedReferenceOption != nil
        case 3: return currentComprehensionIndex >= comprehensionTasks.count
        default: return false
        }
    }

    var stationTitle: String {
        switch currentStation {
        case 0: return "Scanning"
        case 1: return "Skimming"
        case 2: return "Reference"
        case 3: return "Comprehension"
        default: return ""
        }
    }
}
