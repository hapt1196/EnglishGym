import SwiftUI

// MARK: - Writing Drill View (Core Screen)

struct WritingDrillView: View {
    @State private var viewModel: WritingDrillViewModel
    let onDismiss: () -> Void

    @State private var showResult = false
    @State private var showQuitSheet = false

    init(exercise: WritingExercise, onDismiss: @escaping () -> Void = {}) {
        _viewModel = State(initialValue: WritingDrillViewModel(exercise: exercise))
        self.onDismiss = onDismiss
    }

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Bar
                writingTopBar

                // Progress Bar
                progressBar

                // Station Content
                stationContent
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))

                // Feedback Area
                if viewModel.feedbackState != .none {
                    feedbackView
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .opacity
                        ))
                }

                // Bottom CTA
                ctaButton
            }

            // Confetti overlay
            if viewModel.showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .fullScreenCover(isPresented: $showResult) {
            WritingResultView(
                result: viewModel.buildDrillResult(),
                exercise: viewModel.exercise,
                onDismiss: {
                    showResult = false
                    onDismiss()
                }
            )
        }
        .sheet(isPresented: $showQuitSheet) {
            VStack(spacing: 20) {
                Text("writing.quitTitle".localized())
                    .font(.headline)
                Text("writing.progressLost".localized())
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                HStack(spacing: 16) {
                    Button("shared.cancel".localized()) {
                        showQuitSheet = false
                    }
                    .buttonStyle(.bordered)

                    Button("shared.quit".localized()) {
                        showQuitSheet = false
                        onDismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                }
            }
            .padding(30)
        }
        .onChange(of: viewModel.feedbackState) { _, newValue in
            if newValue.isCorrect && viewModel.currentStation == .blockBuilding {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showResult = true
                }
            }
        }
        .onAppear { ScreenLogger.log("WritingDrillView", details: viewModel.exercise.title) }
    }

    // MARK: - Top Bar

    private var writingTopBar: some View {
        HStack {
            Button(action: {
                if viewModel.hasAnyInput {
                    showQuitSheet = true
                } else {
                    onDismiss()
                }
            }) {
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
                        ? Color(hex: WritingStationType(rawValue: index)?.colorHex ?? "#ccc")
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
        case .translation:
            WordBankStationView(
                viewModel: viewModel,
                exercise: viewModel.exercise.translation
            )

        case .expansion:
            ExpansionStationView(
                exercise: viewModel.exercise.expansion,
                inputText: $viewModel.expansionInput,
                feedbackState: $viewModel.feedbackState,
                onInputChanged: { viewModel.onInputChanged() }
            )

        case .paraphrasing:
            ParaphrasingStationView(
                exercise: viewModel.exercise.paraphrasing,
                inputText: $viewModel.paraphrasingInput,
                feedbackState: $viewModel.feedbackState,
                onInputChanged: { viewModel.onInputChanged() },
                showAnswerHighlighted: viewModel.showAnswerHighlighted,
                onShowAnswer: {
                    viewModel.consecutiveFails = 0
                    viewModel.showAnswerHighlighted = false
                }
            )

        case .blockBuilding:
            BlockBuildingStationView(
                exercise: viewModel.exercise.blockBuilding,
                blockInputs: $viewModel.blockBuildingInputs,
                feedbackState: $viewModel.feedbackState,
                isCTAEnabled: $viewModel.isCTADisabled,
                onInputChanged: { viewModel.onInputChanged() }
            )
        }
    }

    // MARK: - Feedback View

    private var feedbackView: some View {
        HStack(spacing: 12) {
            Image(systemName: feedbackIcon)
                .font(.system(size: 18))
                .foregroundColor(feedbackColor)

            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.feedbackMessage)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(feedbackColor)

                if !viewModel.detailedFeedback.isEmpty {
                    Text(viewModel.detailedFeedback.joined(separator: " "))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                }
            }

            Spacer()
        }
        .padding(.horizontal, 20).padding(.vertical, 12)
        .background(feedbackColor.opacity(0.08))
        .cornerRadius(12)
        .padding(.horizontal, 20)
    }

    private var feedbackIcon: String {
        if viewModel.feedbackState.isSoftPass {
            return "exclamationmark.circle.fill"
        }
        return viewModel.feedbackState.isCorrect ? "checkmark.circle.fill" : "exclamationmark.circle.fill"
    }

    private var feedbackColor: Color {
        if viewModel.feedbackState.isSoftPass {
            return Color.App.writingOrange
        }
        return viewModel.feedbackState.isCorrect ? Color.App.accentGreen : Color.App.accentRed
    }

    // MARK: - CTA Button

    private var ctaButton: some View {
        VStack(spacing: 0) {
            Divider()

            Button(action: {
                if viewModel.feedbackState.isCorrect {
                    if viewModel.currentStation == .blockBuilding {
                        showResult = true
                    } else {
                        viewModel.moveToNextStation()
                    }
                } else if viewModel.ctaButtonText == "Try Again" {
                    viewModel.onInputChanged()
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
