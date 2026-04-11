import SwiftUI

struct ErrorCorrectionView: View {
    @Bindable var viewModel: GrammarTopicViewModel
    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            GrammarStepHeader(
                step: 1, title: LocalizationManager.shared.t("grammar.errorCorrection"),
                subtitle: LocalizationManager.shared.t("grammar.ecInstruction"),
                color: Color.App.accentRed,
                index: viewModel.ecIndex,
                total: viewModel.topic.exercises.errorCorrections.count
            )

            if let ex = viewModel.currentEC {
                if viewModel.ecShowResult {
                    ECResultPanel(
                        isCorrect: viewModel.ecLastCorrect,
                        exercise: ex,
                        onContinue: {
                            isInputFocused = false
                            viewModel.nextErrorCorrection()
                        }
                    )
                } else {
                    ScrollView {
                        VStack(spacing: 28) {
                            // Sentence with tappable words
                            SentenceWordTapView(
                                exercise: ex,
                                selectedIndex: $viewModel.ecTappedIndex
                            )
                            .padding(.top, 8)

                            // Input field (shown when a word is tapped)
                            if viewModel.ecTappedIndex != nil {
                                VStack(spacing: 8) {
                                    Text(LocalizationManager.shared.t("grammar.typeCorrect"))
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(Color.App.textSecondary)
                                        .frame(maxWidth: .infinity, alignment: .leading)

                                    TextField("", text: $viewModel.ecTypedReplacement)
                                        .placeholder(when: viewModel.ecTypedReplacement.isEmpty) {
                                            Text(LocalizationManager.shared.t("grammar.placeholder")).foregroundColor(Color.App.textSecondary.opacity(0.5))
                                        }
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundColor(Color.App.accentRed)
                                        .multilineTextAlignment(.center)
                                        .padding(18)
                                        .background(Color.App.surface)
                                        .cornerRadius(14)
                                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.App.accentRed.opacity(0.3), lineWidth: 1))
                                        .focused($isInputFocused)
                                        .onAppear { isInputFocused = true }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                    }

                    Spacer()

                    Button(action: { viewModel.submitErrorCorrection() }) {
                        Text(LocalizationManager.shared.t("grammar.check"))
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(viewModel.ecTappedIndex != nil && !viewModel.ecTypedReplacement.isEmpty
                                        ? Color.App.accentRed : Color.App.textSecondary.opacity(0.3))
                            .cornerRadius(16)
                    }
                    .disabled(viewModel.ecTappedIndex == nil || viewModel.ecTypedReplacement.isEmpty)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
            }
        }
        .onAppear { ScreenLogger.log("ErrorCorrectionView") }
    }
}

// MARK: - Sentence Word Tap View

struct SentenceWordTapView: View {
    let exercise: ErrorCorrectionExercise
    @Binding var selectedIndex: Int?

    var words: [String] {
        exercise.sentence.split(separator: " ").map(String.init)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizationManager.shared.t("grammar.ecInstruction"))
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)

            // Word chips in a flow layout
            FlexibleWordLayout(words: words, selectedIndex: selectedIndex) { index in
                withAnimation(.spring(response: 0.25)) {
                    selectedIndex = (selectedIndex == index) ? nil : index
                }
            }
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
}

struct FlexibleWordLayout: View {
    let words: [String]
    let selectedIndex: Int?
    let onTap: (Int) -> Void

    var body: some View {
        // Flexible wrapping layout
        return VStack(alignment: .leading, spacing: 10) {
            // Simple row-by-row layout (3 words per row approximate)
            let rows = stride(from: 0, to: words.count, by: 4).map {
                Array(words.indices[$0..<min($0 + 4, words.count)])
            }
            ForEach(rows, id: \.first) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { idx in
                        WordChip(
                            word: words[idx],
                            isSelected: selectedIndex == idx,
                            isWrong: false
                        )
                        .onTapGesture { onTap(idx) }
                    }
                }
            }
        }
    }
}

struct WordChip: View {
    let word: String
    let isSelected: Bool
    let isWrong: Bool

    var bg: Color {
        if isSelected { return Color.App.accentRed.opacity(0.15) }
        if isWrong { return Color.App.accentRed.opacity(0.08) }
        return Color.App.background
    }

    var border: Color {
        isSelected ? Color.App.accentRed : Color.clear
    }

    var textColor: Color {
        isSelected ? Color.App.accentRed : Color.App.textPrimary
    }

    var body: some View {
        Text(word)
            .font(.system(size: 16, weight: isSelected ? .bold : .medium))
            .foregroundColor(textColor)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(bg)
            .cornerRadius(10)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(border, lineWidth: 1.5))
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.25), value: isSelected)
    }
}

// MARK: - EC Result Panel

struct ECResultPanel: View {
    let isCorrect: Bool
    let exercise: ErrorCorrectionExercise
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(isCorrect ? Color.App.accentGreen : Color.App.accentRed)

            Text(isCorrect ? LocalizationManager.shared.t("grammar.correct") : LocalizationManager.shared.t("grammar.wrong"))
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color.App.textPrimary)

            VStack(spacing: 8) {
                HighlightedText(
                    text: LocalizationManager.shared.t("grammar.correctAnswer") + " **\(exercise.correctWord)**",
                    highlights: [exercise.correctWord],
                    highlightColor: Color.App.accentGreen
                )
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.App.textPrimary)
                Text(exercise.explanation)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(20)
            .background(Color.App.surface)
            .cornerRadius(16)
            .padding(.horizontal, 20)

            Spacer()

            Button(action: onContinue) {
                Text(LocalizationManager.shared.t("grammar.continueBtn"))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(isCorrect ? Color.App.accentGreen : Color.App.accentRed)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 20).padding(.bottom, 28)
        }
    }
}
