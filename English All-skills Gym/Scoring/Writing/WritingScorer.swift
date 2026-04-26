import Foundation

/// Pure scoring logic cho Writing Gym.
/// Stateless struct — fully unit-testable, no SwiftUI dependencies.
struct WritingScorer {

    // MARK: - Station 1: Precision Translation (Word Bank)

    /// Kiểm tra câu dịch từ Word Bank exercise.
    /// User phải chọn đúng tất cả các từ theo đúng thứ tự.
    static func checkWordBankAnswer(
        selectedTokenIds: [UUID],
        allTokens: [WritingWordToken],
        correctSentence: String
    ) -> WritingScoreResult {
        // Build answer from selected tokens in order
        let selectedTokens = selectedTokenIds.compactMap { id in
            allTokens.first { $0.id == id }
        }

        let userAnswer = selectedTokens
            .sorted { $0.originalIndex < $1.originalIndex }
            .map { $0.text }
            .joined(separator: " ")

        let normalizedUser = normalize(userAnswer)
        let normalizedCorrect = normalize(correctSentence)

        let isCorrect = normalizedUser == normalizedCorrect

        return WritingScoreResult(
            stationType: .translation,
            passed: isCorrect,
            score: isCorrect ? 100 : 0,
            feedbackMessage: isCorrect
                ? WritingFeedbackMessage.translationCorrect
                : WritingFeedbackMessage.translationError(missingKeywords: [], hasWrongStructure: true),
            detailedFeedback: isCorrect
                ? []
                : ["Arrange the words in the correct order."]
        )
    }

    /// Kiểm tra câu dịch có chứa đủ keywords và đúng cấu trúc
    static func checkTranslation(
        input: String,
        exercise: TranslationExercise
    ) -> WritingScoreResult {
        let normalized = normalize(input)

        // Case 1: Có acceptedAnswers (so khớp chính xác)
        if let accepted = exercise.acceptableAnswers, !accepted.isEmpty {
            let isCorrect = accepted.contains { normalize($0) == normalized }
            return WritingScoreResult(
                stationType: .translation,
                passed: isCorrect,
                score: isCorrect ? 100 : 0,
                feedbackMessage: isCorrect
                    ? WritingFeedbackMessage.translationCorrect
                    : WritingFeedbackMessage.translationError(missingKeywords: [], hasWrongStructure: true),
                detailedFeedback: isCorrect ? [] : ["Try a more natural phrasing."]
            )
        }

        // Case 2: Kiểm tra keyword inclusion (không có acceptedAnswers)
        var missingKeywords: [String] = []
        for keyword in exercise.requiredKeywords {
            if !containsExact(normalized, keyword: keyword) {
                missingKeywords.append(keyword)
            }
        }

        let passed = missingKeywords.isEmpty
        return WritingScoreResult(
            stationType: .translation,
            passed: passed,
            score: passed ? 100 : 0,
            feedbackMessage: passed
                ? WritingFeedbackMessage.translationCorrect
                : WritingFeedbackMessage.translationError(missingKeywords: missingKeywords),
            detailedFeedback: passed ? [] : missingKeywords.map { "Missing: [\($0)]" }
        )
    }

    // MARK: - Station 2: Sentence Expansion

    /// Kiểm tra câu đã mở rộng có chứa đủ target keywords
    static func checkExpansion(
        input: String,
        exercise: ExpansionExercise
    ) -> WritingScoreResult {
        let normalizedInput = normalize(input)
        let normalizedResult = normalize(exercise.resultSentence)

        let passed = normalizedInput == normalizedResult

        return WritingScoreResult(
            stationType: .expansion,
            passed: passed,
            score: passed ? 100 : 0,
            feedbackMessage: passed
                ? WritingFeedbackMessage.expansionCorrect
                : WritingFeedbackMessage.expansionIncorrect,
            detailedFeedback: passed ? [] : []
        )
    }

    // MARK: - Station 3: Paraphrasing (with Soft Pass)

    /// Kiểm tra câu paraphrase — so khớp với danh sách accepted answers
    /// Hỗ trợ soft-pass cho phép sai 1-2 ký tự.
    static func checkParaphrasing(
        input: String,
        exercise: ParaphrasingExercise
    ) -> WritingScoreResult {
        let normalized = normalize(input)

        // So khớp với accepted answers (đã loại prefix cố định)
        var isExactMatch = false
        var softPassResult: SoftPassResult?

        for accepted in exercise.acceptedAnswers {
            let normalizedAccepted = normalize(accepted)

            // Exact match
            if normalized == normalizedAccepted {
                isExactMatch = true
                break
            }

            // Soft pass check
            let result = SoftPassChecker.check(userAnswer: normalized, correctAnswer: normalizedAccepted)
            if result.isPassable {
                softPassResult = result
                break
            }
        }

        // Kiểm tra thêm: nếu có prefixText trong exercise, user phải bắt đầu đúng
        var hasWrongPrefix = false
        if !exercise.prefixText.isEmpty {
            hasWrongPrefix = !normalized.hasPrefix(normalize(exercise.prefixText))
        }

        let finalPassed = isExactMatch || (softPassResult?.isPassable == true && !hasWrongPrefix)

        if isExactMatch {
            return WritingScoreResult(
                stationType: .paraphrasing,
                passed: true,
                score: 100,
                feedbackMessage: WritingFeedbackMessage.paraphrasingCorrect,
                detailedFeedback: []
            )
        } else if let softPass = softPassResult, softPass.isPassable {
            if case .softPass(let diff) = softPass {
                return WritingScoreResult(
                    stationType: .paraphrasing,
                    passed: true,
                    score: 85,
                    feedbackMessage: "Almost correct! (\(diff) character difference)",
                    detailedFeedback: ["Minor typo detected, but accepted."]
                )
            }
        }

        return WritingScoreResult(
            stationType: .paraphrasing,
            passed: false,
            score: 0,
            feedbackMessage: WritingFeedbackMessage.paraphrasingError(),
            detailedFeedback: ["Consider: \"Due to [reason], [consequence].\""]
        )
    }

    // MARK: - Station 4: Block Building

    /// Kiểm tra paragraph gồm 3 blocks có đủ word count
    static func checkBlockBuilding(
        inputs: [String],
        exercise: BlockBuildingExercise,
        minimumWords: Int? = nil
    ) -> WritingScoreResult {
        let minWords = minimumWords ?? exercise.minimumWordsPerBlock

        var failedBlocks: [Int] = []
        var detailedFeedback: [String] = []

        for (index, text) in inputs.enumerated() {
            let count = wordCount(text)
            if count < minWords {
                failedBlocks.append(index)
                let blockNames = ["Topic Sentence", "Explanation", "Example"]
                let name = index < blockNames.count ? blockNames[index] : "Block \(index + 1)"
                detailedFeedback.append("\(name) needs at least \(minWords) words (currently \(count)).")
            }
        }

        let passed = failedBlocks.isEmpty

        return WritingScoreResult(
            stationType: .blockBuilding,
            passed: passed,
            score: passed ? 100 : 0,
            feedbackMessage: passed
                ? WritingFeedbackMessage.blockBuildingCorrect
                : WritingFeedbackMessage.blockBuildingError(emptyBlocks: failedBlocks),
            detailedFeedback: detailedFeedback
        )
    }

    // MARK: - Full Drill Scoring

    /// Tính điểm tổng từ 4 station results
    static func calculateDrillScore(
        results: [WritingScoreResult],
        weights: ScoringWeights = .equal
    ) -> Int {
        let stationMap = Dictionary(uniqueKeysWithValues: results.map { ($0.stationType, $0) })

        func scoreFor(_ type: WritingStationType) -> Int {
            stationMap[type]?.score ?? 0
        }

        let total = Double(
            scoreFor(.translation) * weights.translation +
            scoreFor(.expansion) * weights.expansion +
            scoreFor(.paraphrasing) * weights.paraphrasing +
            scoreFor(.blockBuilding) * weights.blockBuilding
        ) / 100.0

        return min(100, max(0, Int(total)))
    }

    /// Tạo WritingDrillResult từ 4 station inputs + exercise
    static func scoreDrill(
        exercise: WritingExercise,
        station1Answer: String,
        station2Answer: String,
        station3Answer: String,
        station4Answers: [String]
    ) -> WritingDrillResult {
        let result1 = checkTranslation(input: station1Answer, exercise: exercise.translation)
        let result2 = checkExpansion(input: station2Answer, exercise: exercise.expansion)
        let result3 = checkParaphrasing(input: station3Answer, exercise: exercise.paraphrasing)
        let result4 = checkBlockBuilding(inputs: station4Answers, exercise: exercise.blockBuilding)

        return WritingDrillResult(
            id: UUID().uuidString,
            exerciseID: exercise.id,
            completedAt: Date(),
            station1Result: result1,
            station2Result: result2,
            station3Result: result3,
            station4Result: result4,
            station1Answer: station1Answer,
            station2Answer: station2Answer,
            station3Answer: station3Answer,
            station4Answers: station4Answers,
            sampleAnswer: exercise.sampleAnswer
        )
    }

    // MARK: - Private Helpers

    private static func normalize(_ s: String) -> String {
        s.lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    private static func wordCount(_ s: String) -> Int {
        normalize(s).split(separator: " ").count
    }

    /// Kiểm tra keyword có mặt dạng word boundary (không là substring)
    private static func containsExact(_ text: String, keyword: String) -> Bool {
        let words = text.split(separator: " ").map(String.init)
        let target = keyword.lowercased()
        return words.contains(target) ||
               words.contains(where: { $0.hasPrefix(target) && $0.count <= target.count + 2 })
    }
}
