import Foundation

// MARK: - Skeleton Generator

/// Generates skeleton hints from sentences by replacing non-keyword words with underscores.
enum SkeletonGenerator {

    // MARK: - Standard Skeleton (Station 2)

    /// Generates a skeleton hint for Station 2 (Expansion).
    /// - Parameters:
    ///   - sentence: The target sentence
    ///   - keywords: Words to display intact
    /// - Returns: A skeleton string like "D__ t_ t__ bad weather, t__ f____ w__ cancelled."
    static func generateSkeletonHint(from sentence: String, keywords: [String]) -> String {
        let words = sentence.components(separatedBy: " ")
        let keywordSet = Set(keywords.map { $0.lowercased() })

        return words.map { word in
            let cleanWord = word.lowercased().trimmingCharacters(in: .punctuationCharacters)

            if keywordSet.contains(cleanWord) {
                return word // Keep keyword intact (preserve original case and punctuation)
            } else {
                return skeletonize(word)
            }
        }.joined(separator: " ")
    }

    // MARK: - Dense Skeleton (Station 3)

    /// Generates a dense skeleton hint for Station 3 (Paraphrasing).
    /// More aggressive skeletonization - only keeps first letter.
    /// - Parameters:
    ///   - sentence: The target sentence (after prefix)
    ///   - keywords: Words to display intact
    /// - Returns: A dense skeleton string
    static func generateDenseSkeletonHint(from sentence: String, keywords: [String]) -> String {
        let words = sentence.components(separatedBy: " ")
        let keywordSet = Set(keywords.map { $0.lowercased() })

        return words.map { word in
            let cleanWord = word.lowercased().trimmingCharacters(in: .punctuationCharacters)

            if keywordSet.contains(cleanWord) {
                return word
            } else {
                return denseSkeletonize(word)
            }
        }.joined(separator: " ")
    }

    // MARK: - Template Skeleton (Station 4)

    /// Generates a template skeleton for Station 4 (Block Building).
    /// Includes prefix + skeleton hint + free space markers.
    static func generateTemplateSkeleton(
        from sentence: String,
        keywords: [String],
        prefix: String
    ) -> TemplateSkeleton {
        let words = sentence.components(separatedBy: " ")
        let keywordSet = Set(keywords.map { $0.lowercased() })

        var prefixIncluded = false
        var prefixText = prefix
        var skeletonParts: [SkeletonPart] = []

        for word in words {
            let cleanWord = word.lowercased().trimmingCharacters(in: .punctuationCharacters)

            // Check if this word is part of the prefix
            if !prefixIncluded && prefixText.lowercased().hasPrefix(cleanWord) {
                prefixText = String(prefixText.dropFirst(cleanWord.count)).trimmingCharacters(in: .whitespaces)
                if prefixText.isEmpty {
                    prefixIncluded = true
                }
                skeletonParts.append(.keyword(word))
                continue
            }

            if !prefixIncluded {
                // Skip words until prefix is complete
                if prefixText.lowercased().hasPrefix(cleanWord) {
                    prefixText = String(prefixText.dropFirst(cleanWord.count)).trimmingCharacters(in: .whitespaces)
                }
                continue
            }

            // After prefix, process normally
            if keywordSet.contains(cleanWord) {
                skeletonParts.append(.keyword(word))
            } else {
                skeletonParts.append(.skeleton(denseSkeletonize(word)))
            }
        }

        return TemplateSkeleton(prefix: prefix, parts: skeletonParts)
    }

    // MARK: - Private Helpers

    /// Converts a word to skeleton format: first letter + underscores
    /// Preserves punctuation at the end.
    private static func skeletonize(_ word: String) -> String {
        guard !word.isEmpty else { return word }

        let punctuation = extractTrailingPunctuation(word)
        let letters = word.filter { $0.isLetter }

        guard letters.count > 1 else {
            return word // Single letter word stays as is
        }

        let firstLetter = letters.first!
        let underscoreCount = letters.count - 1

        return String(firstLetter) + String(repeating: "_", count: underscoreCount) + punctuation
    }

    /// Converts a word to dense skeleton format: first letter + underscores (even for single letters)
    /// Used for Station 3.
    static func denseSkeletonize(_ word: String) -> String {
        guard !word.isEmpty else { return word }

        let punctuation = extractTrailingPunctuation(word)
        let letters = word.filter { $0.isLetter }

        guard !letters.isEmpty else {
            return word // No letters, return as is
        }

        let firstLetter = letters.first!
        let underscoreCount = letters.count - 1

        if underscoreCount == 0 {
            return String(firstLetter) + "_" + punctuation
        }

        return String(firstLetter) + String(repeating: "_", count: underscoreCount) + punctuation
    }

    /// Extracts trailing punctuation from a word.
    private static func extractTrailingPunctuation(_ word: String) -> String {
        var punctuation = ""
        for char in word.reversed() {
            if char.isPunctuation {
                punctuation = String(char) + punctuation
            } else {
                break
            }
        }
        return punctuation
    }
}

// MARK: - Template Skeleton Types

/// Represents a part of a template skeleton.
enum SkeletonPart: Identifiable {
    case keyword(String)
    case skeleton(String)
    case freeSpace
    case prefix(String)

    var id: String {
        switch self {
        case .keyword(let s): return "kw_\(s)"
        case .skeleton(let s): return "sk_\(s)"
        case .freeSpace: return "free"
        case .prefix(let s): return "pre_\(s)"
        }
    }

    var displayText: String {
        switch self {
        case .keyword(let s): return s
        case .skeleton(let s): return s
        case .freeSpace: return "[...]"
        case .prefix(let s): return s
        }
    }

    var isEditable: Bool {
        switch self {
        case .keyword, .prefix: return false
        case .skeleton, .freeSpace: return true
        }
    }
}

/// Represents a complete template skeleton with prefix and parts.
struct TemplateSkeleton {
    let prefix: String
    let parts: [SkeletonPart]

    var displayText: String {
        var result = prefix.isEmpty ? "" : prefix + " "
        for part in parts {
            result += part.displayText + " "
        }
        return result.trimmingCharacters(in: .whitespaces)
    }
}

// MARK: - Soft Pass Checker

/// Checks if user's answer is close enough to accept (for Station 3).
enum SoftPassChecker {
    /// Maximum allowed character difference for soft pass.
    static let maxCharacterDifference = 2

    /// Checks if the user's answer is close enough to accept.
    /// - Parameters:
    ///   - userAnswer: The user's typed answer
    ///   - correctAnswer: The correct answer
    /// - Returns: SoftPassResult indicating match quality
    static func check(userAnswer: String, correctAnswer: String) -> SoftPassResult {
        let normalizedUser = userAnswer.lowercased().trimmingCharacters(in: .whitespaces)
        let normalizedCorrect = correctAnswer.lowercased().trimmingCharacters(in: .whitespaces)

        // Exact match
        if normalizedUser == normalizedCorrect {
            return .exact
        }

        // Character difference check
        let difference = levenshteinDistance(normalizedUser, normalizedCorrect)

        if difference <= maxCharacterDifference {
            return .softPass(charDifference: difference)
        }

        return .fail
    }

    /// Calculates Levenshtein distance between two strings.
    private static func levenshteinDistance(_ s1: String, _ s2: String) -> Int {
        let s1Array = Array(s1)
        let s2Array = Array(s2)

        let m = s1Array.count
        let n = s2Array.count

        if m == 0 { return n }
        if n == 0 { return m }

        var matrix = [[Int]](repeating: [Int](repeating: 0, count: n + 1), count: m + 1)

        for i in 0...m { matrix[i][0] = i }
        for j in 0...n { matrix[0][j] = j }

        for i in 1...m {
            for j in 1...n {
                let cost = s1Array[i - 1] == s2Array[j - 1] ? 0 : 1
                matrix[i][j] = min(
                    matrix[i - 1][j] + 1,      // deletion
                    matrix[i][j - 1] + 1,       // insertion
                    matrix[i - 1][j - 1] + cost // substitution
                )
            }
        }

        return matrix[m][n]
    }
}

/// Result of soft pass checking.
enum SoftPassResult {
    case exact
    case softPass(charDifference: Int)
    case fail

    var isPassable: Bool {
        switch self {
        case .exact, .softPass: return true
        case .fail: return false
        }
    }
}
