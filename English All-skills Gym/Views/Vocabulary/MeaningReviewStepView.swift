// English All-skills Gym/Views/Vocabulary/MeaningReviewStepView.swift

import SwiftUI

struct MeaningReviewStepView: View {
    let task: DrillTask
    let onKnow: () -> Void
    let onDontKnow: () -> Void

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // Card phần trên — word + IPA + placeholder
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

                // Placeholder icon
                ZStack {
                    RoundedRectangle(cornerRadius: CornerRadius.xl)
                        .fill(Color.Surface.containerLow)
                        .frame(width: 96, height: 96)

                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Color.App.vocabulary)
                }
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
                    Text(LocalizationManager.shared.t("vocab.definition"))
                        .font(.labelSM)
                        .foregroundColor(Color.App.textSecondary)
                        .textCase(.uppercase)

                    Text(task.word.meaning)
                        .font(.titleLG)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.App.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Example
                if let sentence = task.word.exampleSentence {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text(LocalizationManager.shared.t("vocab.example"))
                            .font(.labelSM)
                            .foregroundColor(Color.App.textSecondary)
                            .textCase(.uppercase)

                        Text("\"\(sentence)\"")
                            .font(.bodyMD)
                            .foregroundColor(Color.App.textSecondary)
                            .italic()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Buttons
                HStack(spacing: Spacing.sm) {
                    Button(action: onDontKnow) {
                        HStack {
                            Image(systemName: "xmark")
                                .font(.system(size: 18, weight: .semibold))
                            Text(LocalizationManager.shared.t("vocab.dontKnow"))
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
                            Text(LocalizationManager.shared.t("vocab.know"))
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
            }
            .padding(Spacing.lg)
            .background(Color.Surface.containerLow)
            .cornerRadius(CornerRadius.xl)
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.xl)
    }
}
