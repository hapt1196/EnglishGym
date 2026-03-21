import SwiftUI
import Combine

// MARK: - Writing Drill ViewModel

/// Quản lý toàn bộ luồng 4 trạm viết + kết quả.
/// @MainActor: tất cả state updates đều trên main thread.
@MainActor
class WritingDrillViewModel: ObservableObject {

    // MARK: - Dependencies

    let exercise: WritingExercise

    // MARK: - Navigation State

    @Published var showQuitAlert = false

    // MARK: - Station State

    @Published private(set) var currentStation: WritingStationType = .translation
    @Published var feedbackState: StationFeedbackState = .none
    @Published private(set) var isChecking = false

    // MARK: - Station Inputs

    @Published var translationInput: String = ""
    @Published var expansionInput: String = ""
    @Published var paraphrasingInput: String = ""
    @Published var blockBuildingInputs: [String] = ["", "", ""]

    // MARK: - Feedback

    @Published var feedbackMessage: String = ""
    @Published var detailedFeedback: [String] = []
    @Published var showConfetti = false

    // MARK: - Animation

    @Published var inputBorderColor: Color = .gray
    @Published var ctaButtonText: String = "Check"
    @Published var isCTADisabled: Bool = true

    // MARK: - Focus State (Keyboard)

    @Published var focusedStation: WritingStationType? = nil

    // MARK: - Drill Result

    private(set) var drillResult: WritingDrillResult?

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
            return !translationInput.trimmed.isEmpty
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
        updateCTAState()
    }

    // MARK: - CTA Button Action

    func ctaButtonTapped() {
        switch currentStation {
        case .translation:
            checkTranslation()
        case .expansion:
            checkExpansion()
        case .paraphrasing:
            checkParaphrasing()
        case .blockBuilding:
            submitBlockBuilding()
        }
    }

    // MARK: - Station 1: Translation Check

    private func checkTranslation() {
        guard !isChecking else { return }
        isChecking = true

        let result = WritingScorer.checkTranslation(
            input: translationInput,
            exercise: exercise.translation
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

            // Auto-dismiss confetti
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.showConfetti = false
            }
        } else {
            feedbackState = .error(message: result.feedbackMessage)
            inputBorderColor = .red
            ctaButtonText = "Try Again"
            isCTADisabled = false
            WritingHaptic.error()
        }
    }

    // MARK: - Navigation: Next Station

    func moveToNextStation() {
        guard currentStation != .blockBuilding else {
            return
        }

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
        if hasAnyInput {
            showQuitAlert = true
        }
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

    // MARK: - CTA Text for Current Station

    func ctaTextForCurrentState(isCorrect: Bool) -> String {
        if currentStation == .blockBuilding {
            return "Assemble & Submit"
        }
        return isCorrect ? "Next Station" : ctaButtonText
    }

    // MARK: - Private Helpers

    private func resetForNewStation() {
        feedbackState = .none
        feedbackMessage = ""
        detailedFeedback = []
        inputBorderColor = .gray
        ctaButtonText = "Check"
        isCTADisabled = true
        updateCTAState()
    }

    private func updateCTAState() {
        isCTADisabled = !hasAnyInput
    }

    /// Gọi mỗi khi input thay đổi để cập nhật CTA state
    func onInputChanged() {
        updateCTAState()

        // Reset error state when user starts typing
        if feedbackState.isError {
            feedbackState = .none
            inputBorderColor = .gray
            ctaButtonText = "Check"
        }
    }

    // MARK: - Block Building Helpers

    func blockBuildingBinding(at index: Int) -> Binding<String> {
        Binding(
            get: { self.blockBuildingInputs[index] },
            set: { newValue in
                self.blockBuildingInputs[index] = newValue
                self.onInputChanged()
            }
        )
    }

    var allBlocksFilled: Bool {
        blockBuildingInputs.allSatisfy { $0.trimmed.isNotEmpty }
    }
}

// MARK: - String Extension for convenience

private extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isNotEmpty: Bool {
        !trimmed.isEmpty
    }
}
