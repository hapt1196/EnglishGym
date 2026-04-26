// English All-skills Gym/Views/Vocabulary/MeaningReviewStepView.swift

import SwiftUI

struct MeaningReviewStepView: View {
    let task: DrillTask
    let onKnow: () -> Void
    let onDontKnow: () -> Void

    @State private var isPlayingAudio = false

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // Card phần trên — word + IPA + audio button
            VStack(spacing: Spacing.md) {
                // Part of speech pill
                if let pos = task.word.partOfSpeech {
                    Text(pos)
                        .font(.labelSM)
                        .foregroundColor(Color.App.reading)
                        .padding(.horizontal, Spacing.sm)
                        .padding(.vertical, Spacing.xxs)
                        .background(Color.App.reading.opacity(0.10))
                        .clipShape(Capsule())
                }

                Text(task.word.word)
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundColor(Color.App.textPrimary)

                Text(task.word.ipa)
                    .font(.system(size: 18, design: .serif))
                    .italic()
                    .foregroundColor(Color.App.textSecondary)

                // Audio button with feedback
                Button {
                    isPlayingAudio = true
                    TextToSpeechService.shared.speak(task.word.word, speed: .slow)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        isPlayingAudio = false
                    }
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: CornerRadius.xl)
                            .fill(isPlayingAudio ? Color.App.vocabulary.opacity(0.20) : Color.Surface.containerLow)
                            .frame(width: 96, height: 96)

                        Image(systemName: isPlayingAudio ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                            .font(.system(size: 40))
                            .foregroundColor(Color.App.vocabulary)
                            .scaleEffect(isPlayingAudio ? 1.1 : 1.0)
                            .animation(.spring(response: 0.3), value: isPlayingAudio)
                    }
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(Spacing.xl)
            .background(Color.Surface.card)
            .cornerRadius(32)
            .shadow(
                color: Color.App.textPrimary.opacity(0.06),
                radius: 32,
                x: 0,
                y: 12
            )

            // Phần dưới — meaning + example + buttons
            VStack(spacing: 0) {
                // Meaning
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("vocab.definition".localized())
                        .font(.labelSM)
                        .foregroundColor(Color.App.textSecondary)
                        .textCase(.uppercase)

                    Text(task.word.meaning)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(Color.App.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Example
                if let sentence = task.word.exampleSentence {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("vocab.example".localized())
                            .font(.labelSM)
                            .foregroundColor(Color.App.textSecondary)
                            .textCase(.uppercase)

                        Text("\"\(sentence)\"")
                            .font(.bodyLG)
                            .foregroundColor(Color.App.textSecondary)
                            .italic()
                    }
                    .padding(.top, Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Buttons
                HStack(spacing: Spacing.sm) {
                    Button(action: onDontKnow) {
                        HStack {
                            Image(systemName: "xmark")
                                .font(.system(size: 18, weight: .semibold))
                            Text("vocab.dontKnow".localized())
                                .font(.labelLG)
                        }
                        .foregroundColor(Color.App.error)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.md)
                        .background(Color.App.error.opacity(0.10))
                        .cornerRadius(CornerRadius.lg)
                    }
                    .buttonStyle(ScaleButtonStyle())

                    Button(action: onKnow) {
                        HStack {
                            Image(systemName: "checkmark")
                                .font(.system(size: 18, weight: .semibold))
                            Text("vocab.know".localized())
                                .font(.labelLG)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.md)
                        .background(Color.App.listening)
                        .cornerRadius(CornerRadius.lg)
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
                .padding(.top, Spacing.xl)
            }
            .padding(Spacing.lg)
            .background(Color.Surface.containerLow)
            .cornerRadius(CornerRadius.xl)
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.xl)
    }
}
