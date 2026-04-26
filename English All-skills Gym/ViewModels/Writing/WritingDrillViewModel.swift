import SwiftUI
import SwiftData
import Combine

// MARK: - Writing Drill ViewModel

/// Quản lý toàn bộ luồng 4 trạm viết + kết quả.
@Observable @MainActor
final class WritingDrillViewModel {

    // MARK: - Dependencies

    let exercise: WritingExercise

    // MARK: - Navigation State

    var showQuitAlert = false

    // MARK: - Station State

    var currentStation: WritingStationType = .translation
    var feedbackState: StationFeedbackState = .none
    var isChecking = false

    // MARK: - Station Inputs

    var translationInput: String = ""
    var expansionInput: String = ""
    var paraphrasingInput: String = ""
    var blockBuildingInputs: [String] = ["", "", ""]

    // MARK: - Word Bank State (Station 1)

    var wordBankTokens: [WritingWordToken] = []
    var selectedTokenOrder: [UUID] = []

    // MARK: - Consecutive Fails (for auto-show answer)

    var consecutiveFails: Int = 0
    var showAnswerHighlighted: Bool = false

    // MARK: - Feedback

    var feedbackMessage: String = ""
    var detailedFeedback: [String] = []
    var showConfetti = false

    // MARK: - Animation

    var inputBorderColor: Color = .gray
    var ctaButtonText: String = "Check"
    var isCTADisabled: Bool = true

    // MARK: - Drill Result

    var drillResult: WritingDrillResult?

    // MARK: - Computed Properties

    var stationProgress: Double {
        Double(currentStation.rawValue) / 4.0
    }

    var currentStationText: String {
        currentStation.stationNumber
    }

    var hasAnyInput: Bool {
        switch currentStation {
        case .translation:
            return !selectedTokenOrder.isEmpty
        case .expansion:
            return !expansionInput.trimmed.isEmpty
        case .paraphrasing:
            return !paraphrasingInput.trimmed.isEmpty
        case .blockBuilding:
            return blockBuildingInputs.allSatisfy { !$0.trimmed.isEmpty }
        }
    }

    var canProceedToResult: Bool {
        blockBuildingInputs.allSatisfy { $0.wordCount >= 5 }
    }

    // MARK: - Init

    init(exercise: WritingExercise) {
        self.exercise = exercise
        initializeWordBank()
        updateCTAState()
    }

    // MARK: - Word Bank Initialization

    func initializeWordBank() {
        guard let correctSentence = exercise.translation.acceptableAnswers?.first else {
            return
        }
        let allTokens = WordBankTokenizer.tokenize(correctSentence)
        wordBankTokens = WordBankTokenizer.shuffle(allTokens)
    }

    // MARK: - Word Bank Actions

    func addTokenToWordBank(_ tokenId: UUID) {
        guard !selectedTokenOrder.contains(tokenId) else { return }
        selectedTokenOrder.append(tokenId)
        translationInput = WordBankTokenizer.buildAnswer(from: wordBankTokens)
        onInputChanged()
    }

    func removeTokenFromWordBank(_ tokenId: UUID) {
        selectedTokenOrder.removeAll { $0 == tokenId }
        translationInput = WordBankTokenizer.buildAnswer(from: wordBankTokens)
        onInputChanged()
    }

    var allTokensSelected: Bool {
        selectedTokenOrder.count == wordBankTokens.count
    }

    // MARK: - CTA Button Action

    func ctaButtonTapped() {
        switch currentStation {
        case .translation: checkTranslation()
        case .expansion: checkExpansion()
        case .paraphrasing: checkParaphrasing()
        case .blockBuilding: submitBlockBuilding()
        }
    }

    // MARK: - Station 1: Translation Check (Word Bank)

    private func checkTranslation() {
        guard !isChecking else { return }
        isChecking = true

        guard let correctSentence = exercise.translation.acceptableAnswers?.first else {
            feedbackState = .error(message: "No correct answer defined")
            isChecking = false
            return
        }

        let result = WritingScorer.checkWordBankAnswer(
            selectedTokenIds: selectedTokenOrder,
            allTokens: wordBankTokens,
            correctSentence: correctSentence
        )

        handleResult(result)
        isChecking = false
    }

    // MARK: - Station 2: Expansion Check

    private func checkExpansion() {
        guard !isChecking else { return }
        isChecking = true

        let result = WritingScorer.checkExpansion(
            input: expansionInput,
            exercise: exercise.expansion
        )

        handleResult(result)
        isChecking = false
    }

    // MARK: - Station 3: Paraphrasing Check

    private func checkParaphrasing() {
        guard !isChecking else { return }
        isChecking = true

        let result = WritingScorer.checkParaphrasing(
            input: paraphrasingInput,
            exercise: exercise.paraphrasing
        )

        handleResult(result)
        isChecking = false
    }

    // MARK: - Station 4: Block Building Submit

    private func submitBlockBuilding() {
        guard canProceedToResult else {
            feedbackState = .error(message: WritingFeedbackMessage.blockBuildingError(emptyBlocks: []))
            feedbackMessage = WritingFeedbackMessage.blockBuildingError(emptyBlocks: [])
            WritingHaptic.error()
            return
        }

        let result = WritingScorer.checkBlockBuilding(
            inputs: blockBuildingInputs,
            exercise: exercise.blockBuilding
        )

        handleResult(result)
    }

    // MARK: - Shared Result Handler

    private func handleResult(_ result: WritingScoreResult) {
        feedbackMessage = result.feedbackMessage
        detailedFeedback = result.detailedFeedback

        if result.passed {
            feedbackState = .correct
            inputBorderColor = .green
            ctaButtonText = currentStation == .blockBuilding ? "Assemble & Submit" : "Next Station"
            isCTADisabled = false
            showConfetti = true
            WritingHaptic.success()

            // Reset consecutive fails on success
            consecutiveFails = 0
            showAnswerHighlighted = false

            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                self.showConfetti = false
            }
        } else {
            feedbackState = .error(message: result.feedbackMessage)
            inputBorderColor = .red
            ctaButtonText = "Try Again"
            isCTADisabled = false
            WritingHaptic.error()

            // Increment consecutive fails
            consecutiveFails += 1

            // Auto-highlight show answer after 3 fails (for paraphrasing)
            if currentStation == .paraphrasing && consecutiveFails >= 3 {
                showAnswerHighlighted = true
            }
        }
    }

    // MARK: - Navigation: Next Station

    func moveToNextStation() {
        guard currentStation != .blockBuilding else { return }

        WritingHaptic.medium()

        withAnimation(.easeInOut(duration: 0.35)) {
            if let next = WritingStationType(rawValue: currentStation.rawValue + 1) {
                currentStation = next
                resetForNewStation()
            }
        }
    }

    // MARK: - Navigation: Quit

    func quitButtonTapped() {
        if hasAnyInput { showQuitAlert = true }
    }

    func confirmQuit() {
        showQuitAlert = false
    }

    // MARK: - Result Generation

    func buildDrillResult() -> WritingDrillResult {
        WritingScorer.scoreDrill(
            exercise: exercise,
            station1Answer: translationInput,
            station2Answer: expansionInput,
            station3Answer: paraphrasingInput,
            station4Answers: blockBuildingInputs
        )
    }

    // MARK: - Private Helpers

    private func resetForNewStation() {
        feedbackState = .none
        feedbackMessage = ""
        detailedFeedback = []
        inputBorderColor = .gray
        ctaButtonText = "Check"
        isCTADisabled = true

        // Reset consecutive fails
        consecutiveFails = 0
        showAnswerHighlighted = false

        // Reset Word Bank for Station 1
        if currentStation == .translation {
            initializeWordBank()
        }

        updateCTAState()
    }

    private func updateCTAState() {
        isCTADisabled = !hasAnyInput
    }

    func onInputChanged() {
        updateCTAState()

        if feedbackState.isError {
            feedbackState = .none
            inputBorderColor = .gray
            ctaButtonText = "Check"
        }
    }

    func blockBuildingBinding(at index: Int) -> Binding<String> {
        Binding(
            get: { self.blockBuildingInputs[index] },
            set: { newValue in
                self.blockBuildingInputs[index] = newValue
                self.onInputChanged()
            }
        )
    }
}

// MARK: - String Extension
// ✅ `trimmed` đã được tách ra Utils/Shared/String+Trimmed.swift
