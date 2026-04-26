import Foundation
import UIKit

// MARK: - Writing Feedback Messages

enum WritingFeedbackMessage {
    static func translationError(missingKeywords: [String], hasWrongStructure: Bool = false) -> String {
        if !missingKeywords.isEmpty {
            let keywordList = missingKeywords.map { "[\($0)]" }.joined(separator: ", ")
            return "Missing required keyword(s): \(keywordList)"
        }
        if hasWrongStructure {
            return "The sentence structure needs adjustment. Try again!"
        }
        return "Not quite right. Check the grammar and try again."
    }

    static let translationCorrect = "Perfect! ✅"

    static func expansionError(missingKeywords: [String]) -> String {
        if !missingKeywords.isEmpty {
            let keywordList = missingKeywords.map { "[\($0)]" }.joined(separator: ", ")
            return "Remember to include: \(keywordList)"
        }
        return "Keep expanding! Add more detail to the sentence."
    }

    static let expansionCorrect = "Great expansion! 🌟"
    static let expansionIncorrect = "Not quite right. Check the spelling, capitalization, and punctuation."

    static func paraphrasingError(missingKeywords: [String] = []) -> String {
        if !missingKeywords.isEmpty {
            return "Try a different paraphrase. Check the keyword usage."
        }
        return "That's not quite a good paraphrase. Try rewriting with different structure."
    }

    static let paraphrasingCorrect = "Well paraphrased! ✨"

    static func blockBuildingError(emptyBlocks: [Int]) -> String {
        if emptyBlocks.isEmpty {
            return "Each paragraph needs at least 5 words."
        }
        let blockNames = ["Topic Sentence", "Explanation", "Example"]
        let emptyBlockNames = emptyBlocks.compactMap { $0 < blockNames.count ? blockNames[$0] : nil }
        return "Please fill in: \(emptyBlockNames.joined(separator: ", "))"
    }

    static let blockBuildingCorrect = "Excellent paragraph structure! 📝"
    static let tryAgain = "Try again!"
    static let noInput = "Please enter your answer."
}

// MARK: - Writing Haptic Feedback

enum WritingHaptic {
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    static func medium() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}

// MARK: - Progress Config

enum WritingProgressConfig {
    static let totalStations = 4

    static func progressFraction(for station: WritingStationType) -> Double {
        Double(station.rawValue) / Double(totalStations)
    }

    static func progressFraction(for index: Int) -> Double {
        Double(index + 1) / Double(totalStations)
    }
}
