import Foundation
import SwiftData

// MARK: - Task Type Enum

enum TaskType: String, Codable {
    case scanning
    case skimming
    case reference
    case comprehension
}

// MARK: - Reading Category (Tầng 1)

@Model
final class ReadingCategory {
    @Attribute(.unique) var id: String
    var title: String
    var subtitle: String
    var iconName: String
    var colorHex: String
    var displayOrder: Int
    var totalArticles: Int

    @Relationship(deleteRule: .cascade)
    var articles: [ReadingArticle] = []

    init(id: String, title: String, subtitle: String,
         iconName: String, colorHex: String, displayOrder: Int) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.iconName = iconName
        self.colorHex = colorHex
        self.displayOrder = displayOrder
        self.totalArticles = 0
    }
}

// MARK: - Reading Article (Tầng 2)

@Model
final class ReadingArticle {
    @Attribute(.unique) var id: String
    var title: String
    var teaser: String
    var difficultyLevel: Int
    var estimatedMinutes: Int
    var coverImageName: String
    var isCompleted: Bool = false
    var bestScore: Int = 0
    var lastAccessedAt: Date?

    @Relationship(inverse: \ReadingCategory.articles)
    var category: ReadingCategory?

    @Relationship(deleteRule: .cascade)
    var paragraphs: [ReadingParagraph] = []

    @Relationship(deleteRule: .cascade)
    var tasks: [ReadingTask] = []

    init(id: String, title: String, teaser: String,
         difficultyLevel: Int, estimatedMinutes: Int,
         coverImageName: String) {
        self.id = id
        self.title = title
        self.teaser = teaser
        self.difficultyLevel = difficultyLevel
        self.estimatedMinutes = estimatedMinutes
        self.coverImageName = coverImageName
    }
}

// MARK: - Reading Paragraph (Tầng 3a)

@Model
final class ReadingParagraph {
    @Attribute(.unique) var id: String
    var sequenceIndex: Int
    var body: String

    @Relationship(inverse: \ReadingArticle.paragraphs)
    var article: ReadingArticle?

    init(id: String, sequenceIndex: Int, body: String) {
        self.id = id
        self.sequenceIndex = sequenceIndex
        self.body = body
    }
}

// MARK: - Reading Task (Polymorphic wrapper)

@Model
final class ReadingTask {
    @Attribute(.unique) var id: String
    var taskType: String
    var paragraphID: String

    // Scanning task fields
    var questionText: String?
    var correctAnswer: String?
    var explanation: String?
    var vietnameseExplanation: String?

    // Skimming task fields
    var correctHeading: String?
    var distractorHeadings: [String]?
    var vietnameseHint: String?

    // Reference task fields
    var highlightedPronoun: String?
    var optionA: String?
    var optionB: String?
    var optionC: String?
    var correctOption: String?

    // Comprehension task fields
    var statement: String?
    var correctVerdict: String?

    // User answer state
    var userAnswer: String?
    var userVerdict: String?
    var isCorrect: Bool?

    @Relationship(inverse: \ReadingArticle.tasks)
    var article: ReadingArticle?

    init(id: String, taskType: TaskType, paragraphID: String) {
        self.id = id
        self.taskType = taskType.rawValue
        self.paragraphID = paragraphID
    }

    var type: TaskType? {
        TaskType(rawValue: taskType)
    }
}

// MARK: - Convenience Initializers

extension ReadingTask {
    // Scanning task
    static func scanning(id: String, paragraphID: String,
                        question: String, correctAnswer: String,
                        explanation: String, vietnameseExplanation: String) -> ReadingTask {
        let task = ReadingTask(id: id, taskType: .scanning, paragraphID: paragraphID)
        task.questionText = question
        task.correctAnswer = correctAnswer
        task.explanation = explanation
        task.vietnameseExplanation = vietnameseExplanation
        return task
    }

    // Skimming task
    static func skimming(id: String, paragraphID: String,
                        correctHeading: String, distractorHeadings: [String],
                        vietnameseHint: String) -> ReadingTask {
        let task = ReadingTask(id: id, taskType: .skimming, paragraphID: paragraphID)
        task.correctHeading = correctHeading
        task.distractorHeadings = distractorHeadings
        task.vietnameseHint = vietnameseHint
        return task
    }

    // Reference task
    static func reference(id: String, paragraphID: String,
                         pronoun: String, optionA: String, optionB: String, optionC: String,
                         correctOption: String, explanation: String, vietnameseExplanation: String) -> ReadingTask {
        let task = ReadingTask(id: id, taskType: .reference, paragraphID: paragraphID)
        task.highlightedPronoun = pronoun
        task.optionA = optionA
        task.optionB = optionB
        task.optionC = optionC
        task.correctOption = correctOption
        task.explanation = explanation
        task.vietnameseExplanation = vietnameseExplanation
        return task
    }

    // Comprehension task
    static func comprehension(id: String, paragraphID: String,
                              statement: String, correctVerdict: String,
                              explanation: String, vietnameseExplanation: String) -> ReadingTask {
        let task = ReadingTask(id: id, taskType: .comprehension, paragraphID: paragraphID)
        task.statement = statement
        task.correctVerdict = correctVerdict
        task.explanation = explanation
        task.vietnameseExplanation = vietnameseExplanation
        return task
    }
}
