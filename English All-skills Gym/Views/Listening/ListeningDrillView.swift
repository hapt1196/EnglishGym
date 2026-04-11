import SwiftUI

// MARK: - Listening Drill View (Shell)

struct ListeningDrillView: View {
    @State private var viewModel: ListeningDrillViewModel
    let onDismiss: () -> Void

    @State private var showResult = false

    init(drill: ListeningDrill, topic: ListeningTopic, onDismiss: @escaping () -> Void = {}) {
        _viewModel = State(initialValue: ListeningDrillViewModel(drill: drill, topic: topic))
        self.onDismiss = onDismiss
    }

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            VStack(spacing: 0) {
                listeningTopBar
                progressBar
                stationContent
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))

                if viewModel.feedbackState != .none {
                    feedbackView
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .opacity
                        ))
                }

                ctaButton
            }

            if viewModel.showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            ScreenLogger.log("ListeningDrillView", details: viewModel.topic.title)
            viewModel.onStationAppear()
        }
        .onDisappear { viewModel.audioPlayer.stopAndCleanup() }
        .fullScreenCover(isPresented: $showResult) {
            ListeningResultView(
                result: viewModel.buildDrillResult(),
                topicTitle: viewModel.topic.title,
                onDismiss: {
                    showResult = false
                    onDismiss()
                }
            )
        }
        .alert("listening.quitTitle".localized(), isPresented: $viewModel.showQuitAlert) {
            Button("listening.cancel".localized(), role: .cancel) {}
            Button("listening.quit".localized(), role: .destructive) { onDismiss() }
        } message: {
            Text("listening.progressLost".localized())
        }
    }

    // MARK: - Top Bar

    private var listeningTopBar: some View {
        HStack {
            Button(action: { viewModel.quitButtonTapped() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(Color.App.surface)
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
            }

            Spacer()

            Text(viewModel.currentStationText)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)

            Spacer()

            Circle()
                .fill(Color(hex: viewModel.currentStation.colorHex))
                .frame(width: 36, height: 36)
                .overlay(
                    Text("\(viewModel.currentStation.rawValue)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                )
        }
        .padding(.horizontal, 20).padding(.vertical, 12)
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        HStack(spacing: 6) {
            ForEach(1...4, id: \.self) { index in
                Rectangle()
                    .fill(
                        index <= viewModel.currentStation.rawValue
                        ? Color(hex: ListeningStationType(rawValue: index)?.colorHex ?? "#ccc")
                        : Color.App.textSecondary.opacity(0.2)
                    )
                    .frame(height: 4)
                    .cornerRadius(2)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }

    // MARK: - Station Content

    @ViewBuilder
    private var stationContent: some View {
        switch viewModel.currentStation {
        case .microDictation:
            Station1_MicroDictationView(
                drill: viewModel.drill,
                audioPlayer: viewModel.audioPlayer,
                inputText: $viewModel.dictationInput,
                feedbackState: $viewModel.feedbackState,
                wrongWordIndices: viewModel.wrongWordIndices,
                showHint: $viewModel.showHint,
                onInputChanged: { viewModel.ctaButtonTapped() }
            )

        case .transcriptDetective:
            Station2_TranscriptDetectiveView(
                drill: viewModel.drill,
                audioPlayer: viewModel.audioPlayer,
                tappedIDs: $viewModel.tappedWordIDs,
                onToggleTap: { id in viewModel.toggleWordTap(id: id) }
            )

        case .visualMapping:
            Station3_VisualMappingView(
                drill: viewModel.drill,
                audioPlayer: viewModel.audioPlayer,
                dropMappings: $viewModel.dropMappings,
                onDrop: { labelID, zoneID in viewModel.handleDrop(labelID: labelID, ontoZoneID: zoneID) }
            )

        case .summaryGapfill:
            Station4_SummaryGapfillView(
                drill: viewModel.drill,
                audioPlayer: viewModel.audioPlayer,
                gapInputs: $viewModel.gapInputs,
                feedbackState: $viewModel.feedbackState,
                incorrectGapIndices: viewModel.incorrectGapIndices,
                onInputChanged: { viewModel.onGapInputChanged() }
            )
        }
    }

    // MARK: - Feedback View

    private var feedbackView: some View {
        HStack(spacing: 12) {
            Image(systemName: viewModel.feedbackState.isCorrect ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(viewModel.feedbackState.isCorrect ? Color.App.accentGreen : Color.App.accentRed)

            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.feedbackMessage)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(viewModel.feedbackState.isCorrect ? Color.App.accentGreen : Color.App.accentRed)
            }

            Spacer()
        }
        .padding(.horizontal, 20).padding(.vertical, 12)
        .background(
            (viewModel.feedbackState.isCorrect ? Color.App.accentGreen : Color.App.accentRed)
                .opacity(0.08)
        )
        .cornerRadius(12)
        .padding(.horizontal, 20)
    }

    // MARK: - CTA Button

    private var ctaButton: some View {
        VStack(spacing: 0) {
            Divider()

            Button(action: {
                if viewModel.feedbackState.isCorrect {
                    if viewModel.currentStation == .summaryGapfill {
                        showResult = true
                    } else {
                        viewModel.moveToNextStation()
                    }
                } else {
                    viewModel.ctaButtonTapped()
                }
            }) {
                Text(viewModel.ctaButtonText)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        viewModel.isCTADisabled
                        ? Color.App.textSecondary.opacity(0.3)
                        : Color(hex: viewModel.currentStation.colorHex)
                    )
                    .cornerRadius(16)
            }
            .disabled(viewModel.isCTADisabled)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
        .background(Color.App.surface)
    }
}
