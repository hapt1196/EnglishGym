import SwiftUI

// MARK: - Speaking Stage Views (New Design)
//
// Updated to "Cognitive Sanctuary" design system
// Features: Karaoke highlighting, live keyword spotting, glassmorphism UI

// MARK: - Word Stage View (Stage 1)

struct WordStageView: View {
    let viewModel: SpeakingViewModel
    let lesson: Lesson
    @ObservedObject private var tts = TextToSpeechService.shared

    var body: some View {
        guard let stages = lesson.content.speakingStages,
              viewModel.currentStageIndex < stages.stage1Words.count else {
            return AnyView(EmptyView())
        }
        let stage = stages.stage1Words[viewModel.currentStageIndex]

        return AnyView(
            VStack(spacing: Spacing.lg) {
                // Stage label badge
                stageBadge(text: "speaking.stage1".localized(), subtitle: "speaking.wordMastery".localized())

                // Main card with decorative blur element
                VStack(spacing: Spacing.md) {
                    // Decorative blur circle
                    Circle()
                        .fill(Color.App.speaking.opacity(0.05))
                        .frame(width: 120, height: 120)
                        .blur(radius: 30)
                        .offset(y: -20)

                    Text(stage.target)
                        .font(.displayMD)
                        .foregroundColor(Color.App.textPrimary)

                    Text(stage.ipa)
                        .font(.karaokeIPA)
                        .foregroundColor(Color.App.speaking)

                    // Speaker button
                    speakerButton(text: stage.target, speed: .slow)

                    // Perfect syllable match feedback badge
                    if viewModel.hasScored && viewModel.hasPassedCurrentStage {
                        feedbackBadge(icon: "checkmark.circle.fill", text: "shared.accurate".localized(), color: Color.App.listening)
                    }
                }
                .padding(Spacing.xl)
                .background(Color.App.surface)
                .cornerRadius(CornerRadius.xl)
                .shadow(color: Color.App.speaking.opacity(0.08), radius: 20, x: 0, y: 8)
            }
            .padding(.top, Spacing.lg)
        )
    }
}

// MARK: - Chunk Stage View (Stage 2)

struct ChunkStageView: View {
    let viewModel: SpeakingViewModel
    let lesson: Lesson
    @ObservedObject private var tts = TextToSpeechService.shared

    var body: some View {
        guard let stages = lesson.content.speakingStages,
              viewModel.currentStageIndex < stages.stage2Chunks.count else {
            return AnyView(EmptyView())
        }
        let stage = stages.stage2Chunks[viewModel.currentStageIndex]

        return AnyView(
            VStack(spacing: Spacing.lg) {
                // Stage label badge
                stageBadge(text: "speaking.stage2".localized(), subtitle: "speaking.chunkPractice".localized())

                // Phrase display card
                VStack(spacing: Spacing.md) {
                    // "Repeat the Phrase" pill
                    Text("speaking.repeatPhrase").localized()
                        .font(.labelMD)
                        .foregroundColor(Color.App.listening)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.App.listeningContainer)
                        .cornerRadius(CornerRadius.full)

                    // Word-by-word display (karaoke)
                    KaraokeTextView(words: viewModel.karaokeWords)
                        .padding(.vertical, Spacing.md)

                    // Speaker button
                    speakerButton(text: stage.target, speed: .normal)
                }
                .padding(Spacing.xl)
                .background(Color.App.surface)
                .cornerRadius(CornerRadius.xl)
                .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 8)

                // Tip card (lightbulb)
                if let criticals = stage.criticalPoints, !criticals.isEmpty {
                    tipCard(tips: criticals)
                }

                // Visual feedback ring
                visualFeedbackRing
            }
            .padding(.top, Spacing.lg)
        )
    }

    private func tipCard(tips: [String]) -> some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 18))
                .foregroundColor(Color.App.accentOrange)

            VStack(alignment: .leading, spacing: 4) {
                Text("speaking.focusOn").localized()
                    .font(.labelMD)
                    .foregroundColor(Color.App.textSecondary)

                Text(tips.joined(separator: ", "))
                    .font(.bodyMD)
                    .foregroundColor(Color.App.textPrimary)
            }

            Spacer()
        }
        .padding(Spacing.md)
        .background(Color.App.accentOrange.opacity(0.08))
        .cornerRadius(CornerRadius.lg)
    }

    private var visualFeedbackRing: some View {
        ZStack {
            Circle()
                .stroke(Color.App.outlineGhost, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                .frame(width: 80, height: 80)

            Circle()
                .fill(Color.App.speaking.opacity(0.10))
                .frame(width: 60, height: 60)

            Image(systemName: "graphic_eq")
                .font(.system(size: 24))
                .foregroundColor(Color.App.speaking)
        }
    }
}

// MARK: - Sentence Stage View (Stage 3)

struct SentenceStageView: View {
    let viewModel: SpeakingViewModel
    let lesson: Lesson
    @ObservedObject private var tts = TextToSpeechService.shared

    var body: some View {
        guard let stages = lesson.content.speakingStages,
              viewModel.currentStageIndex < stages.stage3Sentences.count else {
            return AnyView(EmptyView())
        }
        let stage = stages.stage3Sentences[viewModel.currentStageIndex]

        return AnyView(
            VStack(spacing: Spacing.lg) {
                // Stage label badge
                stageBadge(text: "speaking.stage3".localized(), subtitle: "speaking.sentenceFluency".localized())

                // Sentence card
                VStack(spacing: Spacing.md) {
                    // "Perfect Your Sentence" pill
                    Text("speaking.perfectSentence").localized()
                        .font(.labelMD)
                        .foregroundColor(Color.App.writing)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.App.writingContainer)
                        .cornerRadius(CornerRadius.full)

                    // Karaoke sentence
                    KaraokeTextView(words: viewModel.karaokeWords)
                        .padding(.vertical, Spacing.md)

                    // Speaker button
                    speakerButton(text: stage.target, speed: .normal)
                }
                .padding(Spacing.xl)
                .background(Color.App.surface)
                .cornerRadius(CornerRadius.xl)
                .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 8)
            }
            .padding(.top, Spacing.lg)
        )
    }
}

// MARK: - Monologue Stage View (Stage 4)

struct MonologueStageView: View {
    let viewModel: SpeakingViewModel
    let lesson: Lesson
    @State private var elapsedSeconds: Int = 0

    var body: some View {
        guard let stages = lesson.content.speakingStages else {
            return AnyView(EmptyView())
        }
        let stage = stages.stage4Monologue

        return AnyView(
            VStack(alignment: .leading, spacing: Spacing.lg) {
                // Stage label badge
                stageBadge(text: "speaking.finalChallenge".localized(), subtitle: Text("speaking.stage4".localized()) + " / " + Text("4"))

                // Prompt card
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text(stage.prompt)
                        .font(.headlineMD)
                        .foregroundColor(Color.App.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text {
                        Text("speaking.speakFor").localized()
                        Text(" \(stage.timeLimitSec)+ ")
                        Text("speaking.seconds").localized()
                    }
                        .font(.bodySM)
                        .foregroundColor(Color.App.textSecondary)
                }
                .padding(Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.App.surface)
                .cornerRadius(CornerRadius.xl)

                // Timer + Waveform card
                timerWaveformCard

                // Live Keyword Spotting Grid (2×3 bento)
                keywordSpottingGrid(keywords: stage.targetKeywords)

                // Pro tip card
                proTipCard
            }
            .padding(.top, Spacing.lg)
        )
    }

    private var timerWaveformCard: some View {
        VStack(spacing: Spacing.md) {
            // Timer display
            HStack {
                Text("\(elapsedSeconds / 60):\(String(format: "%02d", elapsedSeconds % 60))")
                    .font(.monoLG)
                    .foregroundColor(Color.App.textPrimary)

                Text(" / ")
                    .font(.mono)
                    .foregroundColor(Color.App.textSecondary)
                Text("2:00")
                    .font(.mono)
                    .foregroundColor(Color.App.textSecondary)

                Spacer()

                Image(systemName: "waveform")
                    .font(.system(size: 20))
                    .foregroundColor(Color.App.speaking)
            }

            // Artificial waveform visualizer
            HStack(spacing: 4) {
                ForEach(0..<13, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.App.speaking.opacity(Double.random(in: 0.2...1.0)))
                        .frame(width: 4, height: CGFloat.random(in: 12...36))
                }
            }
            .frame(height: 40)
        }
        .padding(Spacing.lg)
        .background(Color.App.surface)
        .cornerRadius(CornerRadius.xl)
        .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 8)
    }

    private func keywordSpottingGrid(keywords: [String]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("speaking.keywordSpotting").localized()
                .font(.labelMD)
                .foregroundColor(Color.App.textSecondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: Spacing.sm) {
                ForEach(keywords, id: \.self) { kw in
                    let isHit = viewModel.keywordHits.contains(kw)

                    HStack(spacing: 4) {
                        Image(systemName: isHit ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 12))

                        Text(kw)
                            .font(.labelSM)
                    }
                    .foregroundColor(isHit ? .white : Color.App.textSecondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        isHit ? Color.App.listening :
                            Color.Surface.containerLow
                    )
                    .cornerRadius(CornerRadius.md)
                    .animation(.spring(), value: isHit)
                }
            }
        }
        .padding(Spacing.lg)
        .background(Color.App.surface)
        .cornerRadius(CornerRadius.xl)
    }

    private var proTipCard: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 18))
                .foregroundColor(Color.App.accentOrange)

            VStack(alignment: .leading, spacing: 4) {
                Text("speaking.transitions").localized()
                    .font(.labelMD)
                    .foregroundColor(Color.App.textPrimary)

                Text("speaking.transitionTip").localized()
                    .font(.bodySM)
                    .foregroundColor(Color.App.textSecondary)
            }

            Spacer()
        }
        .padding(Spacing.md)
        .background(Color.App.accentOrange.opacity(0.08))
        .cornerRadius(CornerRadius.lg)
    }
}

// MARK: - Karaoke Text View (Improved)

struct KaraokeTextView: View {
    let words: [WordAlignmentStatus]

    var body: some View {
        words.map { wordView(for: $0) }.reduce(Text(""), +)
            .lineSpacing(10)
            .multilineTextAlignment(.center)
    }

    private func wordView(for status: WordAlignmentStatus) -> Text {
        var t = Text(status.word + " ")
            .font(.karaoke)

        switch status.status {
        case .pending:
            t = t.foregroundColor(Color.App.textSecondary.opacity(0.4))
        case .matched:
            t = t.foregroundColor(Color.App.speaking)
        case .missed:
            t = t.foregroundColor(Color.App.textSecondary.opacity(0.1)).strikethrough()
        case .wrong:
            t = t.foregroundColor(Color.App.grammar)
        }
        return t
    }
}

// MARK: - Speaking Complete View (New Design)

struct SpeakingCompleteView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()

            // Success icon
            ZStack {
                Circle()
                    .fill(Color.App.speakingContainer)
                    .frame(width: 120, height: 120)

                Image(systemName: "mic.badge.plus")
                    .font(.system(size: 56))
                    .foregroundColor(Color.App.speaking)
            }

            VStack(spacing: Spacing.sm) {
                Text("speaking.complete").localized()
                    .font(.headlineLG)
                    .foregroundColor(Color.App.textPrimary)

                Text("speaking.completeMsg").localized()
                    .font(.bodyMD)
                    .foregroundColor(Color.App.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.xxl)
            }

            Spacer()

            // CTA Button
            Button(action: { dismiss() }) {
                Text("speaking.returnBtn").localized()
                    .font(.labelLG)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.md)
                    .background(Color.App.speaking)
                    .cornerRadius(CornerRadius.xl)
                    .shadow(
                        color: Color.App.speaking.opacity(0.30),
                        radius: 12,
                        x: 0,
                        y: 6
                    )
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, TabBarHeight.total + Spacing.lg)
        }
    }
}

// MARK: - Shared Helpers

/// Stage badge with pill label
private func stageBadge(text: String, subtitle: Text) -> some View {
    VStack(alignment: .leading, spacing: 4) {
        Text(text.uppercased())
            .font(.labelMD)
            .foregroundColor(Color.App.speaking)

        subtitle
            .font(.titleMD)
            .foregroundColor(Color.App.textPrimary)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
}

/// Feedback badge with icon (e.g., "Perfect Syllable Match")
private func feedbackBadge(icon: String, text: String, color: Color) -> some View {
    HStack(spacing: 6) {
        Image(systemName: icon)
            .font(.system(size: 14))

        Text(text)
            .font(.labelMD)
    }
    .foregroundColor(color)
    .padding(.horizontal, 12)
    .padding(.vertical, 6)
    .background(color.opacity(0.12))
    .cornerRadius(CornerRadius.full)
}

/// Speaker button with TTS
private struct speakerButton: View {
    let text: String
    let speed: TextToSpeechService.SpeakingSpeed
    @ObservedObject private var tts = TextToSpeechService.shared

    var body: some View {
        Button(action: { tts.speak(text, speed: speed) }) {
            HStack(spacing: Spacing.sm) {
                Image(systemName: tts.isSpeaking ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                    .symbolEffect(.variableColor.iterative, isActive: tts.isSpeaking)

                Text(tts.isSpeaking ? "speaking.playing".localized() : "speaking.listenPronunciation".localized())
                    .font(.labelLG)
            }
            .foregroundColor(tts.isSpeaking ? Color.App.textSecondary : Color.App.speaking)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.sm)
            .background(
                Capsule()
                    .fill(tts.isSpeaking ? Color.Surface.containerLow : Color.App.speakingContainer)
            )
        }
        .disabled(tts.isSpeaking)
    }
}
