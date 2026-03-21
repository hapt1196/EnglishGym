import SwiftUI
import SwiftData

// MARK: - Listening Drill ViewModel

/// Manages the full 4-station Listening drill flow.
@Observable
@MainActor
final class ListeningDrillViewModel {

    // MARK: - Dependencies

    let drill: ListeningDrill
    let topic: ListeningTopic

    // MARK: - Navigation State

    var showQuitAlert = false

    // MARK: - Station State

    var currentStation: ListeningStationType = .microDictation
    var feedbackState: ListeningFeedbackState = .none

    // MARK: - Station Inputs

    var dictationInput: String = ""
    var tappedWordIDs: Set<String> = []
    var dropMappings: [String: String] = [:]
    var gapInputs: [String] = []

    // MARK: - Feedback

    var feedbackMessage: String = ""
    var showConfetti = false

    // MARK: - Animation / UI State

    var inputBorderColor: Color = .gray
    var ctaButtonText: String = "Check"
    var isCTADisabled: Bool = true
    var wrongWordIndices: [Int] = []
    var incorrectGapIndices: [Int] = []
    var showHint: Bool = false

    // MARK: - Audio

    let audioPlayer = ListeningAudioPlayer.shared

    // MARK: - Drill Result

    var drillResult: ListeningDrillResult?
    private var stationResults: [ListeningStationType: DictationResult] = [:]

    // MARK: - Computed

    var stationProgress: Double {
        Double(currentStation.rawValue) / 4.0
    }

    var currentStationText: String {
        currentStation.stationNumber
    }

    var hasAnyInput: Bool {
        switch currentStation {
        case .microDictation:
            return !dictationInput.trimmed.isEmpty
        case .transcriptDetective:
            return !tappedWordIDs.isEmpty
        case .visualMapping:
            return dropMappings.count == (drill.dropZones?.count ?? 0)
        case .summaryGapfill:
            return gapInputs.allSatisfy { !$0.trimmed.isEmpty }
        }
    }

    // MARK: - Init

    init(drill: ListeningDrill, topic: ListeningTopic) {
        self.drill = drill
        self.topic = topic
        setupGapInputs()
        updateCTAState()
    }

    private func setupGapInputs() {
        guard let summary = drill.summaryText else { return }
        let count = summary.components(separatedBy: "{{gap_").count - 1
        gapInputs = Array(repeating: "", count: count)
    }

    // MARK: - Audio Control

    func playCurrentSegment() {
        audioPlayer.loadAudio(fileName: topic.audioFile)
        audioPlayer.playSegment(start: drill.startTime, end: drill.endTime)
    }

    func onStationAppear() {
        if currentStation == .microDictation {
            playCurrentSegment()
        }
    }

    // MARK: - CTA Button

    func ctaButtonTapped() {
        switch currentStation {
        case .microDictation: checkDictation()
        case .transcriptDetective: checkTranscript()
        case .visualMapping: checkVisualMapping()
        case .summaryGapfill: checkGapFill()
        }
    }

    // MARK: - Station 1: Dictation

    private func checkDictation() {
        guard let exact = drill.exactText else { return }
        let result = DictationScorer.checkMicroDictation(
            userInput: dictationInput,
            exactText: exact
        )
        handleResult(result)
        wrongWordIndices = result.wrongWordIndices
    }

    // MARK: - Station 2: Transcript Detective

    func toggleWordTap(id: String) {
        if tappedWordIDs.contains(id) {
            tappedWordIDs.remove(id)
        } else {
            tappedWordIDs.insert(id)
            ListeningHaptic.light()
        }
        updateCTAState()
    }

    private func checkTranscript() {
        guard let transcript = drill.transcriptText else { return }
        let words = DictationScorer.parseTranscript(
            transcript,
            wrongTexts: drill.wrongWordsInTranscript ?? []
        )
        let result = DictationScorer.checkTranscriptDetective(
            tappedIDs: tappedWordIDs,
            transcript: words
        )
        handleResult(result)
    }

    // MARK: - Station 3: Visual Mapping

    func handleDrop(labelID: String, ontoZoneID: String) {
        dropMappings = dropMappings.filter { $0.value != labelID }
        dropMappings[ontoZoneID] = labelID
        ListeningHaptic.light()
        updateCTAState()
    }

    func labelPosition(for labelID: String) -> CGPoint? {
        guard let zoneID = dropMappings.first(where: { $0.value == labelID })?.key,
              let zone = drill.dropZones?.first(where: { $0.id == zoneID }) else {
            return nil
        }
        return CGPoint(x: zone.xPercent, y: zone.yPercent)
    }

    private func checkVisualMapping() {
        guard let zones = drill.dropZones else { return }
        let result = DictationScorer.checkVisualMapping(drops: dropMappings, dropZones: zones)
        handleResult(result)
    }

    // MARK: - Station 4: Gap Fill

    func onGapInputChanged() {
        updateCTAState()
    }

    private func checkGapFill() {
        guard let answers = drill.answers else { return }
        let perGap = answers.map { [$0] }
        let result = DictationScorer.checkGapFill(inputs: gapInputs, acceptedPerGap: perGap)
        handleResult(result)
        incorrectGapIndices = result.wrongWordIndices
    }

    // MARK: - Shared Result Handler

    private func handleResult(_ result: DictationResult) {
        stationResults[currentStation] = result
        feedbackMessage = result.feedbackMessage

        if result.passed {
            feedbackState = .correct
            inputBorderColor = Color.App.accentGreen
            ctaButtonText = currentStation == .summaryGapfill ? "Finish Drill" : "Next Station"
            isCTADisabled = false
            showConfetti = true
            ListeningHaptic.success()

            // Dismiss confetti after 2s — use Task to avoid closure issues
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                self.showConfetti = false
            }
        } else {
            feedbackState = .error(message: result.feedbackMessage)
            inputBorderColor = Color.App.accentRed
            ctaButtonText = "Try Again"
            isCTADisabled = false
            ListeningHaptic.error()
        }
    }

    // MARK: - Navigation: Next Station

    func moveToNextStation() {
        ListeningHaptic.medium()
        withAnimation(.easeInOut(duration: 0.35)) {
            if let next = ListeningStationType(rawValue: currentStation.rawValue + 1) {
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

    // MARK: - Result Generation

    func buildDrillResult() -> ListeningDrillResult {
        DictationScorer.scoreDrill(
            drill: drill,
            station1Answer: dictationInput,
            station2TappedIDs: tappedWordIDs,
            station3Drops: dropMappings,
            station4Answers: gapInputs
        )
    }

    // MARK: - Private Helpers

    private func resetForNewStation() {
        feedbackState = .none
        feedbackMessage = ""
        inputBorderColor = .gray
        ctaButtonText = "Check"
        isCTADisabled = true
        wrongWordIndices = []
        incorrectGapIndices = []
        showHint = false
        updateCTAState()
    }

    private func updateCTAState() {
        isCTADisabled = !hasAnyInput
    }
}

// MARK: - String Extension

private extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
