import SwiftUI

struct VocabFlipCardStepView: View {
    let task: DrillTask
    let onKnow: () -> Void
    let onDontKnow: () -> Void

    @State private var isRevealed = false

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // Flashcard
            VStack(spacing: Spacing.lg) {
                // Part of speech pill
                Text(task.word.partOfSpeech ?? "Word")
                    .font(.labelSM)
                    .foregroundColor(Color.App.reading)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xxs)
                    .background(Color.App.reading.opacity(0.10))
                    .clipShape(Capsule())

                Text(task.word.word)
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundColor(Color.App.textPrimary)

                Text(task.word.ipa)
                    .font(.system(size: 18, design: .serif))
                    .italic()
                    .foregroundColor(Color.App.textSecondary)

                // Illustration placeholder
                ZStack {
                    RoundedRectangle(cornerRadius: CornerRadius.xl)
                        .fill(Color.Surface.containerLow)
                        .frame(width: 96, height: 96)

                    Image(systemName: "volunteer_activism")
                        .font(.system(size: 40))
                        .foregroundColor(Color.App.vocabulary)
                }

                if !isRevealed {
                    Button(action: { withAnimation(.spring(response: 0.4)) { isRevealed = true } }) {
                        Text("Reveal Meaning")
                            .font(.labelLG)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.lg - 4)
                            .background(Color.App.speaking)
                            .cornerRadius(CornerRadius.lg)
                            .shadow(color: Color.App.speaking.opacity(0.2), radius: 8, x: 0, y: 4)
                    }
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
            .overlay(alignment: .topTrailing) {
                Rectangle()
                    .fill(Color.App.outlineVariant.opacity(0.10))
                    .frame(width: 1, height: 1)
                    .cornerRadius(1)
            }

            // Revealed state
            if isRevealed {
                VStack(spacing: Spacing.md) {
                    // Definition
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Definition")
                            .font(.labelSM)
                            .foregroundColor(Color.App.textSecondary)
                            .textCase(.uppercase)

                        Text(task.word.meaning)
                            .font(.titleLG)
                            .foregroundColor(Color.App.textPrimary)
                    }

                    // Example
                    if let sentence = task.word.exampleSentence {
                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            Text("Example")
                                .font(.labelSM)
                                .foregroundColor(Color.App.textSecondary)
                                .textCase(.uppercase)

                            Text("\"\(sentence)\"")
                                .font(.bodyMD)
                                .foregroundColor(Color.App.textSecondary)
                                .italic()
                        }
                    }

                    // Know / Don't Know buttons
                    HStack(spacing: Spacing.sm) {
                        Button(action: onDontKnow) {
                            HStack {
                                Image(systemName: "xmark")
                                    .font(.system(size: 18, weight: .semibold))
                                Text("Don't Know")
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
                                Text("Know")
                                    .font(.labelLG)
                            }
                            .foregroundColor(Color.App.listening)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.md)
                            .background(Color.App.listening)
                            .foregroundColor(.white)
                            .cornerRadius(CornerRadius.lg)
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                }
                .padding(Spacing.lg)
                .background(Color.Surface.containerLow)
                .cornerRadius(CornerRadius.xl)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            Spacer()
        }
        .padding(.top, Spacing.xl)
    }
}
