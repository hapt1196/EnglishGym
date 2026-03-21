import Foundation

// MARK: - Text Normalizer

/// Chuẩn hóa input text TRƯỚC khi chấm điểm
/// Đảm bảo scoring không bị ảnh hưởng bởi:
/// - Khoảng trắng thừa ở 2 đầu
/// - Khoảng trắng kép
/// - Dấu câu thừa ở cuối câu
enum TextNormalizer {
    // MARK: - Main Entry

    /// Normalize text: trim + collapse spaces + strip trailing punctuation
    static func normalize(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let collapsed = collapseMultipleSpaces(trimmed)
        return stripTrailingPunctuation(collapsed)
    }

    // MARK: - Individual Steps

    /// Trim whitespace from both ends
    static func trim(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Collapse multiple spaces into single space
    static func collapseMultipleSpaces(_ text: String) -> String {
        var result = text
        while result.contains("  ") {
            result = result.replacingOccurrences(of: "  ", with: " ")
        }
        return result
    }

    /// Strip trailing punctuation (.,;:!?-)
    static func stripTrailingPunctuation(_ text: String) -> String {
        var result = text
        while let last = result.last, isPunctuation(Character(String(last))) {
            result.removeLast()
        }
        return result
    }

    /// Strip leading punctuation
    static func stripLeadingPunctuation(_ text: String) -> String {
        var result = text
        while let first = result.first, isPunctuation(Character(String(first))) {
            result.removeFirst()
        }
        return result
    }

    // MARK: - Word Counting

    /// Count words in text (normalized first)
    static func wordCount(_ text: String) -> Int {
        normalize(text).split(separator: " ").count
    }

    /// Check if text has minimum word count
    static func hasMinimumWords(_ text: String, count: Int) -> Bool {
        wordCount(text) >= count
    }

    // MARK: - Keyword Checking

    /// Check if all keywords are present in the normalized text
    /// Keywords are case-insensitive
    static func containsAllKeywords(_ text: String, keywords: [String]) -> Bool {
        let normalized = normalize(text).lowercased()
        return keywords.allSatisfy { keyword in
            normalized.contains(keyword.lowercased())
        }
    }

    /// Check if any keyword is present in the normalized text
    static func containsAnyKeyword(_ text: String, keywords: [String]) -> Bool {
        let normalized = normalize(text).lowercased()
        return keywords.contains { keyword in
            normalized.contains(keyword.lowercased())
        }
    }

    /// Check if text contains an exact keyword (word boundary aware)
    static func containsExactKeyword(_ text: String, keyword: String) -> Bool {
        let normalized = normalize(text).lowercased()
        let target = keyword.lowercased()

        // Split into words and compare
        let words = normalized.split(separator: " ").map(String.init)
        return words.contains(target)
    }

    // MARK: - Answer Matching

    /// Check if normalized user answer matches any accepted answer
    /// (after normalization)
    static func matchesAcceptedAnswer(
        _ userAnswer: String,
        acceptedAnswers: [String],
        exactMatch: Bool = false
    ) -> Bool {
        let normalized = normalize(userAnswer).lowercased()

        if exactMatch {
            return acceptedAnswers.contains { normalize($0).lowercased() == normalized }
        }

        // Partial match: check if user's normalized text contains any accepted answer
        return acceptedAnswers.contains { accepted in
            normalized.contains(normalize(accepted).lowercased())
        }
    }

    /// Check if normalized user answer matches a single accepted answer exactly
    static func matchesExactly(_ userAnswer: String, acceptedAnswer: String) -> Bool {
        normalize(userAnswer).lowercased() == normalize(acceptedAnswer).lowercased()
    }

    // MARK: - Helpers

    private static func isPunctuation(_ char: Character) -> Bool {
        let punctuation = CharacterSet(charactersIn: ".,;:!?'\"-()[]{}\n\t")
        return punctuation.contains(char.unicodeScalars.first!)
    }
}

// MARK: - String Extension Convenience

extension String {
    /// Returns a normalized version of this string
    var normalized: String {
        TextNormalizer.normalize(self)
    }

    /// Returns word count of this string
    var wordCount: Int {
        TextNormalizer.wordCount(self)
    }

    /// Returns true if string has minimum word count
    func hasMinimumWords(_ count: Int) -> Bool {
        TextNormalizer.hasMinimumWords(self, count: count)
    }

    /// Collapses multiple spaces into single space
    var collapsedSpaces: String {
        TextNormalizer.collapseMultipleSpaces(self)
    }

    /// Strips trailing punctuation
    var strippedTrailingPunctuation: String {
        TextNormalizer.stripTrailingPunctuation(self)
    }

    /// Strips leading punctuation
    var strippedLeadingPunctuation: String {
        TextNormalizer.stripLeadingPunctuation(self)
    }
}
