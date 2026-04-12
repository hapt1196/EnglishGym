import SwiftUI

// MARK: - Station 2: Transcript Detective View

struct Station2_TranscriptDetectiveView: View {
    let drill: ListeningDrill
    let audioPlayer: ListeningAudioPlayer
    @Binding var tappedIDs: Set<String>
    let onToggleTap: (String) -> Void

    @State private var words: [TranscriptWord] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                instructionHeader
                audioControlsSection
                transcriptSection
                counterSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .onAppear {
            ScreenLogger.log("Station2_TranscriptDetectiveView")
            parseTranscript()
        }
    }

    // MARK: - Instruction Header

    private var instructionHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("listening.transcriptDetective".localized())
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color.App.textPrimary)

            Text("listening.tdInstruction".localized())
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Audio Controls

    private var audioControlsSection: some View {
        HStack(spacing: 20) {
            Button(action: { audioPlayer.rewind(seconds: 5) }) {
                Image(systemName: "gobackward.5")
                    .font(.system(size: 20))
                    .foregroundColor(Color.App.textSecondary)
                    .frame(width: 40, height: 40)
                    .background(Color.App.surface)
                    .clipShape(Circle())
            }

            Button(action: {
                if audioPlayer.isPlaying {
                    audioPlayer.togglePlayPause()
                } else {
                    audioPlayer.playSegment(start: drill.startTime, end: drill.endTime)
                }
            }) {
                ZStack {
                    Circle()
                        .fill(Color(hex: ListeningStationType.transcriptDetective.colorHex))
                        .frame(width: 56, height: 56)

                    Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }
            }

            Button(action: {
                let newRate: Float = audioPlayer.playbackRate == 1.0 ? 0.75 : 1.0
                audioPlayer.setPlaybackRate(newRate)
            }) {
                Text(audioPlayer.playbackRate == 0.75 ? "0.75×" : "1×")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .frame(width: 40, height: 40)
                    .background(Color.App.surface)
                    .clipShape(Circle())
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(Color.App.surface)
        .cornerRadius(20)
    }

    // MARK: - Transcript Section

    private var transcriptSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("listening.transcript".localized())
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)
                Spacer()
                Text("listening.tapWrong".localized())
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
            }

            FlowLayout(spacing: 6) {
                ForEach(words) { word in
                    ListeningWordChip(
                        theWord: word,
                        isSelected: tappedIDs.contains(word.id),
                        onTap: { onToggleTap(word.id) }
                    )
                }
            }
            .padding(16)
            .background(Color.App.surface)
            .cornerRadius(16)
        }
    }

    // MARK: - Counter Section

    private var counterSection: some View {
        let wrongCount = drill.wrongWordsInTranscript?.count ?? 0
        let foundCount = words.filter { tappedIDs.contains($0.id) && $0.isWrong }.count

        return HStack {
            Text(LocalizationManager.shared.t("listening.found"))
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color.App.textPrimary)
            + Text(" \(foundCount)/\(wrongCount) ")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color.App.textPrimary)
            + Text(LocalizationManager.shared.t("listening.wrongWords"))
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color.App.textPrimary)

            Spacer()

            if foundCount == wrongCount && wrongCount > 0 {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(Color.App.accentGreen)
            }
        }
        .padding(16)
        .background(Color.App.surface)
        .cornerRadius(16)
    }

    private func parseTranscript() {
        guard let transcript = drill.transcriptText else { return }
        words = DictationScorer.parseTranscript(
            transcript,
            wrongTexts: drill.wrongWordsInTranscript ?? []
        )
    }
}

// MARK: - Listening Word Chip

private struct ListeningWordChip: View {
    let theWord: TranscriptWord
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(theWord.text)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(textColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(backgroundColor)
                .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var textColor: Color {
        isSelected ? .white : Color.App.textPrimary
    }

    private var backgroundColor: Color {
        if isSelected {
            return theWord.isWrong
                ? Color.App.accentGreen
                : Color.App.accentRed
        }
        return Color.App.background
    }
}
