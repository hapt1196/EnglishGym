import Foundation

// MARK: - Dictation Scorer
/// Stateless struct — fully unit-testable, no SwiftUI dependencies.

struct DictationScorer {

    // MARK: - Station 1: Micro-Dictation

    /// Check exact match with normalization.
    /// Returns DictationResult with wrongWordIndices for per-word highlighting.
    static func checkMicroDictation(userInput: String, exactText: String) -> DictationResult {
        let normalizedUser = normalizeForScoring(userInput)
        let normalizedCorrect = normalizeForScoring(exactText)

        if normalizedUser == normalizedCorrect {
            return DictationResult(
                passed: true,
                score: 100,
                feedbackMessage: "Perfect! You nailed every word. 🎉",
                wrongWordIndices: []
            )
        }

        // Levenshtein: find which words are wrong for per-word highlighting
        let userWords = normalizedUser.split(separator: " ").map(String.init)
        let correctWords = normalizedCorrect.split(separator: " ").map(String.init)
        let wrongIndices = findWrongWordIndices(userWords: userWords, correctWords: correctWords)

        return DictationResult(
            passed: false,
            score: 0,
            feedbackMessage: "Not quite right. Check your spelling and try again.",
            wrongWordIndices: wrongIndices
        )
    }

    // MARK: - Station 2: Transcript Detective

    /// Count how many wrong words user correctly identified.
    /// tappedIDs: IDs of words user tapped
    /// wrongWordTexts: The actual wrong words in the transcript
    static func checkTranscriptDetective(tappedIDs: Set<String>, transcript: [TranscriptWord]) -> DictationResult {
        let wrongWords = transcript.filter { $0.isWrong }
        let correctlyFound = wrongWords.filter { tappedIDs.contains($0.id) }
        let wronglyTapped = tappedIDs.filter { id in
            !wrongWords.contains { $0.id == id }
        }

        let totalWrong = wrongWords.count
        let found = correctlyFound.count
        let falsePositives = wronglyTapped.count

        // Must find all wrong words with no false positives
        let passed = found == totalWrong && falsePositives == 0

        if passed {
            return DictationResult(
                passed: true,
                score: 100,
                feedbackMessage: "Excellent! You found all \(totalWrong) wrong word(s). ✨",
                wrongWordIndices: []
            )
        } else {
            let missing = totalWrong - found
            var msg = "Found \(found)/\(totalWrong) wrong words."
            if missing > 0 { msg += " \(missing) still hidden." }
            if falsePositives > 0 { msg += " \(falsePositives) false tap(s)." }
            return DictationResult(
                passed: false,
                score: 0,
                feedbackMessage: msg,
                wrongWordIndices: []
            )
        }
    }

    // MARK: - Station 3: Visual Mapping

    /// All-or-nothing: every drop zone must have the correct label.
    static func checkVisualMapping(drops: [String: String], dropZones: [DropZone]) -> DictationResult {
        var incorrectZones: [String] = []
        for zone in dropZones {
            if let dropped = drops[zone.id], dropped != zone.correctLabel {
                incorrectZones.append(zone.id)
            } else if drops[zone.id] == nil {
                incorrectZones.append(zone.id)
            }
        }

        let passed = incorrectZones.isEmpty
        let allZones = dropZones.count
        let correctCount = allZones - incorrectZones.count

        return DictationResult(
            passed: passed,
            score: passed ? 100 : 0,
            feedbackMessage: passed
                ? "All labels placed correctly! 🗺️"
                : "\(correctCount)/\(allZones) zones correct. Keep trying!",
            wrongWordIndices: []
        )
    }

    // MARK: - Station 4: Gap-Fill

    /// Each gap accepts any of the provided accepted answers (per-gap).
    static func checkGapFill(inputs: [String], acceptedPerGap: [[String]]) -> DictationResult {
        guard inputs.count == acceptedPerGap.count else {
            return DictationResult(
                passed: false,
                score: 0,
                feedbackMessage: "Please fill in all blanks.",
                wrongWordIndices: []
            )
        }

        var incorrectGaps: [Int] = []
        for (i, userInput) in inputs.enumerated() {
            let accepted = acceptedPerGap[i]
            let normalizedUser = normalizeForScoring(userInput)
            let matched = accepted.contains { normalizeForScoring($0) == normalizedUser }
            if !matched { incorrectGaps.append(i) }
        }

        let passed = incorrectGaps.isEmpty
        let total = acceptedPerGap.count
        let correctCount = total - incorrectGaps.count

        return DictationResult(
            passed: passed,
            score: passed ? 100 : 0,
            feedbackMessage: passed
                ? "All gaps filled correctly! 🌟"
                : "\(correctCount)/\(total) gaps correct.",
            wrongWordIndices: incorrectGaps
        )
    }

    // MARK: - Full Drill Scoring

    static func scoreDrill(
        drill: ListeningDrill,
        station1Answer: String,
        station2TappedIDs: Set<String>,
        station3Drops: [String: String],
        station4Answers: [String]
    ) -> ListeningDrillResult {
        // Station 1
        let r1: DictationResult
        if let exact = drill.exactText {
            r1 = checkMicroDictation(userInput: station1Answer, exactText: exact)
        } else {
            r1 = .zero
        }

        // Station 2
        let r2: DictationResult
        if let transcript = drill.transcriptText {
            let words = parseTranscript(transcript, wrongTexts: drill.wrongWordsInTranscript ?? [])
            r2 = checkTranscriptDetective(tappedIDs: station2TappedIDs, transcript: words)
        } else {
            r2 = .zero
        }

        // Station 3
        let r3: DictationResult
        if let zones = drill.dropZones {
            r3 = checkVisualMapping(drops: station3Drops, dropZones: zones)
        } else {
            r3 = .zero
        }

        // Station 4
        let r4: DictationResult
        if let answers = drill.answers {
            let perGap = answers.map { [$0] }
            r4 = checkGapFill(inputs: station4Answers, acceptedPerGap: perGap)
        } else {
            r4 = .zero
        }

        return ListeningDrillResult(
            id: UUID().uuidString,
            drillID: drill.id,
            completedAt: Date(),
            station1Result: r1,
            station2Result: r2,
            station3Result: r3,
            station4Result: r4,
            station1Answer: station1Answer,
            station2TappedWrongIDs: Array(station2TappedIDs),
            station3DroppedMappings: station3Drops,
            station4Answers: station4Answers
        )
    }

    // MARK: - Normalization

    /// Normalize for scoring: lowercase, trim, collapse whitespace, strip punctuation EXCEPT apostrophe.
    static func normalizeForScoring(_ text: String) -> String {
        let lowercased = text.lowercased()
        let trimmed = lowercased.trimmingCharacters(in: .whitespacesAndNewlines)
        let collapsed = collapseWhitespace(trimmed)
        return stripPunctuationKeepingApostrophe(collapsed)
    }

    private static func collapseWhitespace(_ text: String) -> String {
        var result = ""
        var lastWasSpace = false
        for char in text {
            if char.isWhitespace {
                if !lastWasSpace { result.append(" ") }
                lastWasSpace = true
            } else {
                result.append(char)
                lastWasSpace = false
            }
        }
        return result
    }

    private static func stripPunctuationKeepingApostrophe(_ text: String) -> String {
        var result = ""
        for char in text {
            if char == "'" { result.append(char); continue }
            if char.isPunctuation { continue }
            result.append(char)
        }
        return result
    }

    // MARK: - Levenshtein-based per-word matching

    /// Returns indices of user words that are wrong (relative to correct word array).
    /// Uses a simple edit-distance approach to align words.
    private static func findWrongWordIndices(userWords: [String], correctWords: [String]) -> [Int] {
        var wrong: [Int] = []

        // Simple word-level alignment using LCS-like approach
        // If counts match, compare index-by-index
        if userWords.count == correctWords.count {
            for i in 0..<userWords.count {
                if userWords[i] != correctWords[i] {
                    wrong.append(i)
                }
            }
            return wrong
        }

        // If counts differ, use Levenshtein distance to find best alignment
        let dist = levenshteinDistance(from: userWords, to: correctWords)
        if dist == 0 { return [] }

        // Mark words at Levenshtein edit boundaries
        // Simple approach: mark any word position where alignment differs
        let maxLen = max(userWords.count, correctWords.count)
        var dp = Array(repeating: Array(repeating: 0, count: correctWords.count + 1), count: userWords.count + 1)

        for i in 0...userWords.count { dp[i][0] = i }
        for j in 0...correctWords.count { dp[0][j] = j }

        for i in 1...userWords.count {
            for j in 1...correctWords.count {
                if userWords[i-1] == correctWords[j-1] {
                    dp[i][j] = dp[i-1][j-1]
                } else {
                    dp[i][j] = 1 + min(dp[i-1][j], dp[i][j-1], dp[i-1][j-1])
                }
            }
        }

        // Backtrack to find aligned pairs
        var i = userWords.count
        var j = correctWords.count
        var alignedUserIndices: [Int: Int] = [:]

        while i > 0 && j > 0 {
            if userWords[i-1] == correctWords[j-1] {
                alignedUserIndices[i-1] = j-1
                i -= 1; j -= 1
            } else if dp[i-1][j] <= dp[i][j-1] && dp[i-1][j] <= dp[i-1][j-1] {
                i -= 1
            } else if dp[i][j-1] <= dp[i-1][j] && dp[i][j-1] <= dp[i-1][j-1] {
                j -= 1
            } else {
                i -= 1; j -= 1
            }
        }

        // Words not aligned to any correct word are "wrong"
        for idx in 0..<userWords.count {
            if alignedUserIndices[idx] == nil {
                wrong.append(idx)
            }
        }

        return wrong
    }

    /// Standard Levenshtein distance between two word arrays.
    private static func levenshteinDistance(from a: [String], to b: [String]) -> Int {
        var dp = Array(repeating: Array(repeating: 0, count: b.count + 1), count: a.count + 1)
        for i in 0...a.count { dp[i][0] = i }
        for j in 0...b.count { dp[0][j] = j }

        for i in 1...a.count {
            for j in 1...b.count {
                if a[i-1] == b[j-1] {
                    dp[i][j] = dp[i-1][j-1]
                } else {
                    dp[i][j] = 1 + min(dp[i-1][j], dp[i][j-1], dp[i-1][j-1])
                }
            }
        }
        return dp[a.count][b.count]
    }

    // MARK: - Transcript Parsing

    /// Parse transcript text into words with wrong-word flags.
    static func parseTranscript(_ text: String, wrongTexts: [String]) -> [TranscriptWord] {
        // Split by whitespace, preserve structure
        let words = text.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
        let wrongSet = Set(wrongTexts.map { $0.lowercased() })

        return words.enumerated().map { index, word in
            TranscriptWord(
                id: "word_\(index)",
                text: word,
                isWrong: wrongSet.contains(word.lowercased())
            )
        }
    }
}

// MARK: - Transcript Word

struct TranscriptWord: Identifiable {
    let id: String
    let text: String
    let isWrong: Bool
}
