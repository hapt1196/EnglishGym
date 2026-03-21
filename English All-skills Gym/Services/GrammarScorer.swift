import Foundation

/// Pure scoring logic cho Grammar Gym.
/// Stateless struct — fully unit-testable, no SwiftUI dependencies.
struct GrammarScorer {

    // MARK: - Step 1: Error Correction

    static func checkErrorCorrection(
        tappedWordIndex: Int,
        typedReplacement: String,
        exercise: ErrorCorrectionExercise
    ) -> Bool {
        tappedWordIndex == exercise.wrongWordIndex &&
        normalize(typedReplacement) == normalize(exercise.correctWord)
    }

    // MARK: - Step 2: Sentence Building

    static func checkSentenceBuilding(
        arrangedTokens: [String],
        exercise: SentenceBuildingExercise
    ) -> Bool {
        let userSentence = arrangedTokens.joined(separator: " ")
        return normalize(userSentence) == normalize(exercise.correctSentence)
    }

    // MARK: - Step 3: Transformation

    /// Layer 1 — direct match + contraction expansion
    /// Layer 2 — optional regex từ JSON
    static func checkTransformation(
        input: String,
        exercise: TransformationExercise
    ) -> Bool {
        let normalized = normalize(input)

        // Layer 1: so sánh trực tiếp với accepted answers (+ expand contractions)
        for accepted in exercise.acceptedAnswers {
            if normalize(accepted) == normalized { return true }
            if normalize(expandContractions(accepted)) == normalized { return true }
            if normalize(accepted) == normalize(expandContractions(normalized)) { return true }
        }

        // Layer 2: optional regex pattern
        if let pattern = exercise.answerRegex {
            return checkWithRegex(input: normalized, pattern: pattern)
        }

        return false
    }

    // MARK: - Session Score Builder

    /// Tính mảng [step0, step1, step2, step3] (max 100 tổng)
    /// - Parameters:
    ///   - theoryCompleted: đã xem hết theory cards
    ///   - ec: số câu Error Correction đúng / tổng
    ///   - sb: số câu Sentence Building đúng / tổng
    ///   - tr: số câu Transformation đúng / tổng
    static func calculateStepScores(
        theoryCompleted: Bool,
        ecCorrect: Int, ecTotal: Int,
        sbCorrect: Int, sbTotal: Int,
        trCorrect: Int, trTotal: Int
    ) -> [Int] {
        let step0 = theoryCompleted ? 10 : 0
        let step1 = ecTotal > 0 ? Int(Double(ecCorrect) / Double(ecTotal) * 30) : 0
        let step2 = sbTotal > 0 ? Int(Double(sbCorrect) / Double(sbTotal) * 30) : 0
        let step3 = trTotal > 0 ? Int(Double(trCorrect) / Double(trTotal) * 30) : 0
        return [step0, step1, step2, step3]
    }

    // MARK: - Private Helpers

    private static func normalize(_ s: String) -> String {
        s.lowercased()
         .trimmingCharacters(in: .whitespacesAndNewlines)
         .components(separatedBy: .whitespaces)
         .filter { !$0.isEmpty }
         .joined(separator: " ")
    }

    private static func checkWithRegex(input: String, pattern: String) -> Bool {
        guard let regex = try? NSRegularExpression(
            pattern: "^\\s*\(pattern)\\s*$",
            options: [.caseInsensitive]
        ) else { return false }
        let range = NSRange(input.startIndex..., in: input)
        return regex.firstMatch(in: input, range: range) != nil
    }

    private static let contractionMap: [String: String] = [
        "hasn't":    "has not",
        "haven't":   "have not",
        "hadn't":    "had not",
        "isn't":     "is not",
        "aren't":    "are not",
        "wasn't":    "was not",
        "weren't":   "were not",
        "won't":     "will not",
        "wouldn't":  "would not",
        "can't":     "cannot",
        "couldn't":  "could not",
        "didn't":    "did not",
        "doesn't":   "does not",
        "don't":     "do not",
        "shouldn't": "should not",
        "mustn't":   "must not",
        "i'm":       "i am",
        "you're":    "you are",
        "he's":      "he is",
        "she's":     "she is",
        "it's":      "it is",
        "we're":     "we are",
        "they're":   "they are",
        "i've":      "i have",
        "you've":    "you have",
        "we've":     "we have",
        "they've":   "they have",
        "i'll":      "i will",
        "you'll":    "you will",
        "he'll":     "he will",
        "she'll":    "she will",
        "we'll":     "we will",
        "they'll":   "they will",
    ]

    private static func expandContractions(_ s: String) -> String {
        var result = s.lowercased()
        for (contraction, full) in contractionMap {
            result = result.replacingOccurrences(
                of: contraction, with: full,
                options: [.caseInsensitive]
            )
        }
        return result
    }
}
