import SwiftUI

// MARK: - Safe Array Subscript

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

// MARK: - Station 4: Summary Gap-Fill View

struct Station4_SummaryGapfillView: View {
    let drill: ListeningDrill
    let audioPlayer: ListeningAudioPlayer
    @Binding var gapInputs: [String]
    @Binding var feedbackState: ListeningFeedbackState
    let incorrectGapIndices: [Int]
    let onInputChanged: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Instruction
                instructionHeader

                // Audio Controls
                audioControlsSection

                // Gap-fill text
                gapFillSection

                // Instruction note
                noteSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .onAppear {
            ScreenLogger.log("Station4_SummaryGapfillView")
        }
    }

    // MARK: - Instruction Header

    private var instructionHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("listening.gapFill".localized())
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color.App.textPrimary)

            Text("listening.gfInstruction".localized())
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
                        .fill(Color(hex: ListeningStationType.summaryGapfill.colorHex))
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

    // MARK: - Gap Fill Section

    private var gapFillSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("listening.summary".localized())
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
                .textCase(.uppercase)

            // Parse summary text and interleave Text + TextField
            GapFillText(
                summaryText: drill.summaryText ?? "",
                gapInputs: $gapInputs,
                incorrectGapIndices: incorrectGapIndices,
                feedbackState: feedbackState,
                onInputChanged: onInputChanged
            )
            .padding(16)
            .background(Color.App.surface)
            .cornerRadius(16)
        }
    }

    // MARK: - Note Section

    private var noteSection: some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle")
                .foregroundColor(Color.App.textSecondary)
            Text("listening.typeKeyword".localized())
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
        }
        .padding(12)
        .background(Color.App.surface)
        .cornerRadius(12)
    }
}

// MARK: - Gap Fill Text (Interleaved Text + TextField)

private struct GapFillText: View {
    let summaryText: String
    @Binding var gapInputs: [String]
    let incorrectGapIndices: [Int]
    let feedbackState: ListeningFeedbackState
    let onInputChanged: () -> Void

    var body: some View {
        // Parse text by {{gap_N}} markers
        let segments = parseSegments(summaryText)

        FlowLayout(spacing: 2) {
            ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                switch segment {
                case .text(let string):
                    Text(string)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.App.textPrimary)

                case .gap(let gapIndex):
                    let isIncorrect = incorrectGapIndices.contains(gapIndex)
                    let borderColor: Color = {
                        if feedbackState.isError && isIncorrect { return Color.App.accentRed }
                        if feedbackState.isCorrect { return Color.App.accentGreen }
                        return Color.App.textSecondary.opacity(0.3)
                    }()

                    TextField("...", text: binding(for: gapIndex))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.App.textPrimary)
                        .multilineTextAlignment(.center)
                        .frame(minWidth: 80, maxWidth: 140)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            feedbackState.isCorrect
                            ? Color.App.accentGreen.opacity(0.08)
                            : (feedbackState.isError && isIncorrect
                               ? Color.App.accentRed.opacity(0.08)
                               : Color.App.background)
                        )
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(borderColor, lineWidth: 1.5)
                        )
                        .onChange(of: gapInputs[safe: gapIndex] ?? "") { _, _ in
                            onInputChanged()
                        }
                }
            }
        }
    }

    private func binding(for index: Int) -> Binding<String> {
        guard gapInputs.indices.contains(index) else {
            return Binding(get: { "" }, set: { _ in })
        }
        return Binding(
            get: { gapInputs[index] },
            set: { newValue in
                gapInputs[index] = newValue
            }
        )
    }

    private func parseSegments(_ text: String) -> [GapSegment] {
        var segments: [GapSegment] = []

        // Use Swift's native ranges(of:) to avoid NSRange <-> String.Index conversion bugs
        let marker = "{{gap_"
        var searchStart = text.startIndex
        var gapIndex = 0

        while let range = text.range(of: marker, range: searchStart..<text.endIndex) {
            // Find closing }}
            let afterMarker = range.upperBound
            guard let closeRange = text.range(of: "}}", range: afterMarker..<text.endIndex) else {
                break
            }

            // Extract the number between marker and }}
            let numberStr = String(text[afterMarker..<closeRange.lowerBound])
            let thisGapIndex = Int(numberStr) ?? gapIndex

            // Text before this marker
            if searchStart < range.lowerBound {
                segments.append(.text(String(text[searchStart..<range.lowerBound])))
            }

            segments.append(.gap(thisGapIndex))
            searchStart = closeRange.upperBound
        }

        // Remaining text
        if searchStart < text.endIndex {
            segments.append(.text(String(text[searchStart...])))
        }

        return segments
    }
}

// MARK: - Gap Segment

private enum GapSegment {
    case text(String)
    case gap(Int)
}
