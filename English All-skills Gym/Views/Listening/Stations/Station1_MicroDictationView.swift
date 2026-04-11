import SwiftUI

// MARK: - Station 1: Micro-Dictation View

struct Station1_MicroDictationView: View {
    let drill: ListeningDrill
    let audioPlayer: ListeningAudioPlayer
    @Binding var inputText: String
    @Binding var feedbackState: ListeningFeedbackState
    let wrongWordIndices: [Int]
    @Binding var showHint: Bool
    let onInputChanged: () -> Void

    @State private var attemptCount = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Instruction
                instructionHeader

                // Audio Controls
                audioControlsSection

                // Text Input
                textInputSection

                // Hint (shown after 3 wrong attempts)
                if showHint, let translation = drill.vietnameseTranslation {
                    hintSection(translation)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .onAppear {
            ScreenLogger.log("Station1_MicroDictationView")
        }
    }

    // MARK: - Instruction Header

    private var instructionHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("listening.microDictation".localized())
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color.App.textPrimary)

            Text("listening.mdInstruction".localized())
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Audio Controls

    private var audioControlsSection: some View {
        VStack(spacing: 16) {
            // Waveform
            ListeningAudioWaveformView(
                isPlaying: audioPlayer.isPlaying,
                color: Color(hex: ListeningStationType.microDictation.colorHex)
            )
            .frame(height: 40)

            // Playback controls
            HStack(spacing: 32) {
                // Rewind
                Button(action: { audioPlayer.rewind(seconds: 5) }) {
                    Image(systemName: "gobackward.5")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                        .frame(width: 44, height: 44)
                        .background(Color.App.surface)
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
                }

                // Play/Pause
                Button(action: {
                    if audioPlayer.isPlaying {
                        audioPlayer.togglePlayPause()
                    } else {
                        audioPlayer.playSegment(start: drill.startTime, end: drill.endTime)
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: ListeningStationType.microDictation.colorHex))
                            .frame(width: 64, height: 64)
                            .shadow(color: Color(hex: ListeningStationType.microDictation.colorHex).opacity(0.4), radius: 8, x: 0, y: 4)

                        Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.white)
                    }
                }

                // Speed
                Button(action: {
                    let newRate: Float = audioPlayer.playbackRate == 1.0 ? 0.75 : 1.0
                    audioPlayer.setPlaybackRate(newRate)
                }) {
                    Text(audioPlayer.playbackRate == 0.75 ? "0.75×" : "1×")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color.App.textSecondary)
                        .frame(width: 44, height: 44)
                        .background(Color.App.surface)
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
                }
            }

            // Time label
            Text("listening.tapPlay".localized())
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
    }

    // MARK: - Text Input

    private var textInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("listening.yourAnswer".localized())
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
                .textCase(.uppercase)

            ZStack(alignment: .topLeading) {
                TextEditor(text: $inputText)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color.App.textPrimary)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 160)
                    .padding(12)
                    .background(Color.App.surface)
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(borderColor, lineWidth: 2)
                    )
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .onChange(of: inputText) { _, _ in
                        if feedbackState.isError {
                            feedbackState = .none
                        }
                    }

                if inputText.isEmpty {
                    Text("listening.typeHear".localized())
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.App.textSecondary.opacity(0.5))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 20)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    // MARK: - Hint Section

    private func hintSection(_ translation: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(Color.App.accentYellow)
                Text("listening.hint".localized())
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)
                Spacer()
            }

            Text(translation)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.App.textPrimary)
                .lineSpacing(4)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.App.accentYellow.opacity(0.08))
                .cornerRadius(12)
        }
    }

    // MARK: - Helpers

    private var borderColor: Color {
        switch feedbackState {
        case .correct: return Color.App.accentGreen
        case .error: return Color.App.accentRed
        case .none: return Color.App.textSecondary.opacity(0.3)
        }
    }
}
