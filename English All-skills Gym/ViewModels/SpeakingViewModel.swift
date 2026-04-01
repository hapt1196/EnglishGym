import SwiftUI
import SwiftData
import Combine

// MARK: - Speaking Stage Types

enum SpeakingStageType {
    case word
    case chunk
    case sentence
    case monologue
}

// MARK: - Word Alignment Status

struct WordAlignmentStatus: Identifiable {
    let id = UUID()
    let word: String
    var status: AlignmentState

    enum AlignmentState {
        case pending
        case matched
        case missed
        case wrong
    }
}

// MARK: - Speaking ViewModel

@Observable @MainActor
final class SpeakingViewModel {

    // MARK: - State

    var currentStageType: SpeakingStageType = .word
    var currentStageIndex: Int = 0
    var isFinished = false

    // MARK: - Karaoke

    var karaokeWords: [WordAlignmentStatus] = []
    var rawTranscript: String = ""
    var accuracyScore: Double = 0.0
    var hasPassedCurrentStage = false
    var hasScored = false

    // MARK: - Stage 4

    var keywordHits: Set<String> = []

    private let lesson: Lesson
    private let modelContext: ModelContext
    private let progressService: ProgressTrackingService
    let speechManager = SpeechRecognizerManager()

    // MARK: - Session Tracking

    private var sessionStartTime: Date = Date()
    private var stageScores: [Double] = []
    private var totalStages: Int = 0
    private var passedStages: Int = 0

    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        self.modelContext = modelContext
        self.progressService = ProgressTrackingService.shared
        self.sessionStartTime = Date()
        setupKaraokeWordsForCurrentStage()
    }

    // MARK: - Navigation

    func moveToNextStage() {
        guard let stages = lesson.content.speakingStages else { return }

        switch currentStageType {
        case .word:
            if currentStageIndex < stages.stage1Words.count - 1 {
                currentStageIndex += 1
            } else {
                currentStageType = .chunk
                currentStageIndex = 0
            }
        case .chunk:
            if currentStageIndex < stages.stage2Chunks.count - 1 {
                currentStageIndex += 1
            } else {
                currentStageType = .sentence
                currentStageIndex = 0
            }
        case .sentence:
            if currentStageIndex < stages.stage3Sentences.count - 1 {
                currentStageIndex += 1
            } else {
                currentStageType = .monologue
                currentStageIndex = 0
            }
        case .monologue:
            finishSpeakingSession()
            return
        }

        resetStageState()
    }

    private func finishSpeakingSession() {
        let timeSpent = Int(Date().timeIntervalSince(sessionStartTime))

        let sessionScore = stageScores.isEmpty
            ? 0.0
            : (stageScores.reduce(0.0, +) / Double(stageScores.count)) * 100.0

        progressService.completeSession(
            modelContext: modelContext,
            skillName: "Speaking",
            lessonId: lesson.id,
            score: sessionScore,
            timeSpentInSeconds: timeSpent,
            totalQuestions: totalStages,
            correctAnswers: passedStages
        )

        isFinished = true
    }

    private func resetStageState() {
        rawTranscript = ""
        accuracyScore = 0.0
        keywordHits.removeAll()
        setupKaraokeWordsForCurrentStage()
    }

    // MARK: - Karaoke Setup

    func setupKaraokeWordsForCurrentStage() {
        guard let stages = lesson.content.speakingStages else { return }
        var targetText = ""

        switch currentStageType {
        case .word:
            if currentStageIndex < stages.stage1Words.count {
                targetText = stages.stage1Words[currentStageIndex].target
            }
        case .chunk:
            if currentStageIndex < stages.stage2Chunks.count {
                targetText = stages.stage2Chunks[currentStageIndex].target
            }
        case .sentence:
            if currentStageIndex < stages.stage3Sentences.count {
                targetText = stages.stage3Sentences[currentStageIndex].target
            }
        case .monologue:
            targetText = ""
        }

        karaokeWords = targetText
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .map { WordAlignmentStatus(word: $0, status: .pending) }
    }

    // MARK: - STT Processing

    func processTranscriptAndUpdateUI(transcript: String) {
        if currentStageType == .monologue {
            processKeywordSpotting(transcript: transcript)
        } else {
            processKaraokeAlignment(transcript: transcript)
        }
    }

    private func processKaraokeAlignment(transcript: String) {
        let recognizedWords = transcript.lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }

        var targetWords = karaokeWords.map { $0.word.lowercased().trimmingCharacters(in: .punctuationCharacters) }

        for i in 0..<karaokeWords.count {
            karaokeWords[i].status = .pending
        }

        var recogIndex = 0
        var targetIndex = 0

        while recogIndex < recognizedWords.count && targetIndex < targetWords.count {
            let rWord = recognizedWords[recogIndex]
            let tWord = targetWords[targetIndex]

            var isMatch = rWord == tWord
            if !isMatch && currentStageType == .word {
                if let stages = lesson.content.speakingStages,
                   currentStageIndex < stages.stage1Words.count {
                    let homophones = stages.stage1Words[currentStageIndex].homophones ?? []
                    if homophones.contains(rWord) { isMatch = true }
                }
            }

            if isMatch {
                karaokeWords[targetIndex].status = .matched
                recogIndex += 1
                targetIndex += 1
            } else {
                karaokeWords[targetIndex].status = .wrong
                recogIndex += 1
            }
        }
    }

    private func processKeywordSpotting(transcript: String) {
        guard let stages = lesson.content.speakingStages else { return }
        let keywords = stages.stage4Monologue.targetKeywords
        let lowerTranscript = transcript.lowercased()

        for kw in keywords {
            if lowerTranscript.contains(kw.lowercased()) {
                keywordHits.insert(kw)
            }
        }
    }

    // MARK: - Final Scoring

    func evaluateFinalScore() {
        if currentStageType == .monologue {
            guard let stages = lesson.content.speakingStages else { return }
            let total = stages.stage4Monologue.targetKeywords.count
            accuracyScore = total > 0 ? Double(keywordHits.count) / Double(total) : 0
            stageScores.append(accuracyScore)
            totalStages += 1
            passedStages += 1
            return
        }

        let targetString = karaokeWords.map { $0.word }.joined(separator: " ").lowercased()
            .trimmingCharacters(in: .punctuationCharacters)
        let recogString = rawTranscript.lowercased().trimmingCharacters(in: .punctuationCharacters)

        if currentStageType == .word {
            if targetString == recogString {
                accuracyScore = 1.0
            } else if recogString.isEmpty {
                accuracyScore = 0.0
            } else if let stages = lesson.content.speakingStages,
                      currentStageIndex < stages.stage1Words.count {
                let homophones = stages.stage1Words[currentStageIndex].homophones ?? []
                if homophones.contains(recogString) {
                    accuracyScore = 1.0
                } else {
                    let lev = levenshteinDistance(targetString, recogString)
                    let len = max(targetString.count, recogString.count)
                    accuracyScore = len > 0 ? max(0.0, 1.0 - (Double(lev) / Double(len))) : 0.0
                }
            } else {
                let lev = levenshteinDistance(targetString, recogString)
                let len = max(targetString.count, recogString.count)
                accuracyScore = len > 0 ? max(0.0, 1.0 - (Double(lev) / Double(len))) : 0.0
            }
        } else {
            let tWords = targetString.components(separatedBy: " ").filter { !$0.isEmpty }
            let rWords = recogString.components(separatedBy: " ").filter { !$0.isEmpty }

            if tWords.isEmpty || rWords.isEmpty {
                accuracyScore = 0.0
            } else {
                let lev = wordLevenshteinDistance(tWords, rWords)
                let len = max(tWords.count, rWords.count)
                accuracyScore = len > 0 ? max(0.0, 1.0 - (Double(lev) / Double(len))) : 0.0
            }
        }

        let passed = accuracyScore >= 0.8
        if passed { passedStages += 1 }

        totalStages += 1
        stageScores.append(accuracyScore)

        let stageItem = getCurrentStageItemId()
        progressService.logReviewEvent(
            modelContext: modelContext,
            skillName: "Speaking",
            lessonId: lesson.id,
            itemId: stageItem,
            stepType: stageTypeName,
            isCorrect: passed,
            userAnswer: rawTranscript,
            correctAnswer: karaokeWords.map { $0.word }.joined(separator: " "),
            score: accuracyScore
        )
    }

    private var stageTypeName: String {
        switch currentStageType {
        case .word: return "word"
        case .chunk: return "chunk"
        case .sentence: return "sentence"
        case .monologue: return "monologue"
        }
    }

    // MARK: - Algorithms

    private func levenshteinDistance(_ s1: String, _ s2: String) -> Int {
        if s1.isEmpty { return s2.count }
        if s2.isEmpty { return s1.count }

        var last = Array(0...s2.count)

        for (i, char1) in s1.enumerated() {
            var cur = [Int](repeating: 0, count: s2.count + 1)
            cur[0] = i + 1
            for (j, char2) in s2.enumerated() {
                cur[j + 1] = char1 == char2
                    ? last[j]
                    : Swift.min(last[j], last[j + 1], cur[j]) + 1
            }
            last = cur
        }
        return last.last ?? 0
    }

    private func wordLevenshteinDistance(_ s1: [String], _ s2: [String]) -> Int {
        if s1.isEmpty { return s2.count }
        if s2.isEmpty { return s1.count }

        var last = Array(0...s2.count)

        for (i, word1) in s1.enumerated() {
            var cur = [Int](repeating: 0, count: s2.count + 1)
            cur[0] = i + 1
            for (j, word2) in s2.enumerated() {
                cur[j + 1] = word1 == word2
                    ? last[j]
                    : Swift.min(last[j], last[j + 1], cur[j]) + 1
            }
            last = cur
        }
        return last.last ?? 0
    }

    // MARK: - Helpers

    private func getCurrentStageItemId() -> String {
        guard let stages = lesson.content.speakingStages else { return "unknown" }
        switch currentStageType {
        case .word:
            return currentStageIndex < stages.stage1Words.count
                ? stages.stage1Words[currentStageIndex].id
                : "word_\(currentStageIndex)"
        case .chunk:
            return currentStageIndex < stages.stage2Chunks.count
                ? stages.stage2Chunks[currentStageIndex].id
                : "chunk_\(currentStageIndex)"
        case .sentence:
            return currentStageIndex < stages.stage3Sentences.count
                ? stages.stage3Sentences[currentStageIndex].id
                : "sentence_\(currentStageIndex)"
        case .monologue:
            return stages.stage4Monologue.id
        }
    }
}
