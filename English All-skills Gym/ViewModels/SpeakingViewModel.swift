import SwiftUI
import SwiftData
import Combine

enum SpeakingStageType {
    case word
    case chunk
    case sentence
    case monologue
}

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

@MainActor
class SpeakingViewModel: ObservableObject {
    @Published var currentStageType: SpeakingStageType = .word
    @Published var currentStageIndex: Int = 0
    @Published var isFinished: Bool = false
    
    // Karaoke Highlight Text
    @Published var karaokeWords: [WordAlignmentStatus] = []
    @Published var rawTranscript: String = ""
    @Published var accuracyScore: Double = 0.0
    @Published var hasPassedCurrentStage: Bool = false
    @Published var hasScored: Bool = false
    
    // For Stage 4
    @Published var keywordHits: Set<String> = []
    
    private let lesson: Lesson
    private let modelContext: ModelContext
    private let progressService = ProgressTrackingService.shared
    let speechManager = SpeechRecognizerManager()
    private var cancellables = Set<AnyCancellable>()
    
    // Session tracking
    private var sessionStartTime: Date = Date()
    private var stageScores: [Double] = []  // Accuracy per stage
    private var totalStages: Int = 0
    private var passedStages: Int = 0
    
    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        self.modelContext = modelContext
        self.sessionStartTime = Date()
        setupKaraokeWordsForCurrentStage()
        bindSpeechManager()
    }
    
    private func bindSpeechManager() {
        speechManager.$currentTranscript
            .receive(on: RunLoop.main)
            .sink { [weak self] transcript in
                guard let self = self else { return }
                
                let cleaned = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
                // Filter out trailing empty events that erase the legit transcript just before scoring
                if !cleaned.isEmpty {
                    self.rawTranscript = transcript
                    self.processTranscriptAndUpdateUI(transcript: transcript)
                }
            }
            .store(in: &cancellables)
            
        speechManager.$finalResultReady
            .receive(on: RunLoop.main)
            .sink { [weak self] isReady in
                guard let self = self, isReady else { return }
                self.evaluateFinalScore()
            }
            .store(in: &cancellables)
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
        
        // Session score = average of all stage scores × 100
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
        hasPassedCurrentStage = false
        hasScored = false
        keywordHits.removeAll()
        setupKaraokeWordsForCurrentStage()
    }
    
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
            // Stage 4 doesn't use target text for karaoke, it uses free regex logic
            targetText = ""
        }
        
        karaokeWords = targetText.components(separatedBy: .whitespacesAndNewlines)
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
        let recognizedWords = transcript.lowercased().components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
        var targetWords = karaokeWords.map { $0.word.lowercased().trimmingCharacters(in: .punctuationCharacters) }
        
        // Very basic Greedy Alignment for visually updating Karaoke (Needleman-Wunsch is heavy for live sync on SwiftUI, so we use sequential cursor)
        var recogIndex = 0
        var targetIndex = 0
        
        for i in 0..<karaokeWords.count {
            karaokeWords[i].status = .pending
        }
        
        while recogIndex < recognizedWords.count && targetIndex < targetWords.count {
            let rWord = recognizedWords[recogIndex]
            let tWord = targetWords[targetIndex]
            
            // Tolerant Matching for Stage 1 inside Karaoke
            var isMatch = (rWord == tWord)
            if !isMatch && currentStageType == .word {
                if let stages = lesson.content.speakingStages, currentStageIndex < stages.stage1Words.count {
                    let homophones = stages.stage1Words[currentStageIndex].homophones ?? []
                    if homophones.contains(rWord) {
                        isMatch = true
                    }
                }
            }
            
            if isMatch {
                karaokeWords[targetIndex].status = .matched
                recogIndex += 1
                targetIndex += 1
            } else {
                // If wrong, we mark it wrong and skip a recognized word to try to re-align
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
            hasPassedCurrentStage = true // Monologue always passes if completed time
            return
        }
        
        let targetString = karaokeWords.map { $0.word }.joined(separator: " ").lowercased().trimmingCharacters(in: .punctuationCharacters)
        let recogString = rawTranscript.lowercased().trimmingCharacters(in: .punctuationCharacters)
        
        if currentStageType == .word {
            if targetString == recogString {
                accuracyScore = 1.0
            } else if targetString.isEmpty {
                accuracyScore = 0.0
            } else if recogString.isEmpty {
                accuracyScore = 0.0
            } else if let stages = lesson.content.speakingStages, currentStageIndex < stages.stage1Words.count {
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
        
        if accuracyScore >= 0.8 {
            hasPassedCurrentStage = true
            passedStages += 1
        } else {
            hasPassedCurrentStage = false
        }
        hasScored = true
        
        // Track stage scores and log ReviewEvent
        totalStages += 1
        stageScores.append(accuracyScore)
        
        let stageItem = getCurrentStageItemId()
        progressService.logReviewEvent(
            modelContext: modelContext,
            skillName: "Speaking",
            lessonId: lesson.id,
            itemId: stageItem,
            stepType: currentStageType == .word ? "word" :
                      currentStageType == .chunk ? "chunk" :
                      currentStageType == .sentence ? "sentence" : "monologue",
            isCorrect: hasPassedCurrentStage,
            userAnswer: rawTranscript,
            correctAnswer: karaokeWords.map { $0.word }.joined(separator: " "),
            score: accuracyScore
        )
    }
    
    // MARK: - Algorithms
    
    // Character Levenshtein for Word Stage (Tolerant errors like 'cat' / 'cut')
    private func levenshteinDistance(_ s1: String, _ s2: String) -> Int {
        if s1.isEmpty { return s2.count }
        if s2.isEmpty { return s1.count }
        
        var last = Array(0...s2.count)
        
        for (i, char1) in s1.enumerated() {
            var cur = [Int](repeating: 0, count: s2.count + 1)
            cur[0] = i + 1
            for (j, char2) in s2.enumerated() {
                cur[j + 1] = char1 == char2 ? last[j] : Swift.min(last[j], last[j + 1], cur[j]) + 1
            }
            last = cur
        }
        return last.last ?? 0
    }
    
    // Word Levenshtein for Chunks/Sentences
    private func wordLevenshteinDistance(_ s1: [String], _ s2: [String]) -> Int {
        if s1.isEmpty { return s2.count }
        if s2.isEmpty { return s1.count }
        
        var last = Array(0...s2.count)
        
        for (i, word1) in s1.enumerated() {
            var cur = [Int](repeating: 0, count: s2.count + 1)
            cur[0] = i + 1
            for (j, word2) in s2.enumerated() {
                cur[j + 1] = word1 == word2 ? last[j] : Swift.min(last[j], last[j + 1], cur[j]) + 1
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
                ? stages.stage1Words[currentStageIndex].id : "word_\(currentStageIndex)"
        case .chunk:
            return currentStageIndex < stages.stage2Chunks.count
                ? stages.stage2Chunks[currentStageIndex].id : "chunk_\(currentStageIndex)"
        case .sentence:
            return currentStageIndex < stages.stage3Sentences.count
                ? stages.stage3Sentences[currentStageIndex].id : "sentence_\(currentStageIndex)"
        case .monologue:
            return stages.stage4Monologue.id
        }
    }
}
