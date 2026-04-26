
import Foundation

// MARK: - Word Token (for Station 1 - Word Bank)

/// Represents a single word token in the Word Bank exercise.
/// Each token has a unique ID to handle duplicate words.
struct WritingWordToken: Identifiable, Equatable, Hashable {
    let id: UUID
    let text: String
    var isSelected: Bool
    let originalIndex: Int

    init(id: UUID = UUID(), text: String, isSelected: Bool = false, originalIndex: Int) {
        self.id = id
        self.text = text
        self.isSelected = isSelected
        self.originalIndex = originalIndex
    }

    /// Display text with preserved punctuation
    var displayText: String { text }

    /// The word without trailing punctuation (for comparison)
    var cleanText: String {
        var result = text
        while let last = result.last, last.isPunctuation {
            result.removeLast()
        }
        return result
    }
}

// MARK: - Word Bank Tokenizer

/// Generates tokens from a sentence for Word Bank exercises.
enum WordBankTokenizer {
    /// Tokenize a sentence into WritingWordToken array.
    /// Each token has a unique UUID to handle duplicate words.
    static func tokenize(_ sentence: String) -> [WritingWordToken] {
        let words = sentence.components(separatedBy: " ")

        return words.enumerated().map { index, word in
            WritingWordToken(
                id: UUID(),
                text: word,
                isSelected: false,
                originalIndex: index
            )
        }
    }

    /// Shuffle tokens while preserving each token's unique ID.
    static func shuffle(_ tokens: [WritingWordToken]) -> [WritingWordToken] {
        var shuffled = tokens
        for i in shuffled.indices.reversed() {
            let j = Int.random(in: 0...i)
            shuffled.swapAt(i, j)
        }
        return shuffled
    }

    /// Build the user's answer from selected tokens (in order of selection).
    static func buildAnswer(from tokens: [WritingWordToken]) -> String {
        tokens
            .filter { $0.isSelected }
            .sorted { $0.originalIndex < $1.originalIndex }
            .map { $0.text }
            .joined(separator: " ")
    }

    /// Check if the user's answer matches the correct sentence.
    static func checkAnswer(userTokens: [WritingWordToken], correctSentence: String) -> Bool {
        let userAnswer = buildAnswer(from: userTokens)
        return userAnswer.lowercased().trimmingCharacters(in: .whitespaces) ==
               correctSentence.lowercased().trimmingCharacters(in: .whitespaces)
    }
}
