import SwiftUI

struct VocabSpellingStepView: View {
    let task: DrillTask
    @Bindable var viewModel: VocabularyViewModel
    var isFocused: FocusState<Bool>.Binding

    private let blankColor = Color.App.vocabulary.opacity(0.30)

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {
                // Definition block
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if let pos = task.word.partOfSpeech {
                        Text(pos)
                            .font(.labelSM)
                            .foregroundColor(Color.App.vocabulary)
                            .padding(.horizontal, Spacing.sm)
                            .padding(.vertical, Spacing.xxs)
                            .background(Color.App.vocabulary.opacity(0.15))
                            .clipShape(Capsule())
                    }

                    Text(task.word.meaning)
                        .font(.headlineLG)
                        .foregroundColor(Color.App.textPrimary)

                    // Hint
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "lightbulb.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color.App.vocabulary)
                        Text(LocalizationManager.shared.t("vocab.focusSpelling"))
                            .font(.bodySM)
                            .italic()
                            .foregroundColor(Color.App.textSecondary)
                    }
                }

                // Context sentence card
                if let sentence = task.word.exampleSentence {
                    contextCard(for: sentence)
                }

                // Input block
                inputBlock

                // Stat cluster
                statCluster
            }
            .padding(.top, Spacing.xl)
            .padding(.horizontal, Spacing.lg)
        }
    }

    // MARK: - Context Card

    private func contextCard(for sentence: String) -> some View {
        let blanked = viewModel.getContextBlankedSentence(sentence: sentence, targetWord: task.word.word)
        let displaySentence = blanked.replacingOccurrences(of: "_", with: "__")

        return ZStack(alignment: .topTrailing) {
            // Sentence text with blank
            Text(attributedSentence(displaySentence))
                .font(.titleLG)
                .foregroundColor(Color.App.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Decorative quote
            Image(systemName: "format_quote")
                .font(.system(size: 64, weight: .bold))
                .foregroundColor(Color.App.textSecondary.opacity(0.10))
                .offset(x: 8, y: -8)
        }
        .padding(Spacing.lg)
        .background(Color.Surface.containerLow)
        .cornerRadius(CornerRadius.xl)
    }

    private func attributedSentence(_ text: String) -> AttributedString {
        var result = AttributedString(text)
        // Highlight the blank underscores — capture color locally to avoid subscript context issue
        let color: Color = blankColor
        if let range = result.range(of: "______") {
            result[range].foregroundColor = color
            result[range].underlineStyle = .single
        }
        return result
    }

    // MARK: - Input Block

    private var inputBlock: some View {
        VStack(spacing: Spacing.md) {
            VocabGlassInput(
                text: $viewModel.currentInput,
                placeholder: LocalizationManager.shared.t("vocab.typePlaceholder"),
                isFocused: isFocused,
                hintAction: nil
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()

            // Check + Listen buttons
            HStack(spacing: Spacing.sm) {
                VocabPrimaryButton(
                    title: LocalizationManager.shared.t("vocab.check"),
                    icon: "done_all",
                    isEnabled: !viewModel.currentInput.isEmpty,
                    action: {
                        checkAnswer()
                    }
                )

                VocabSecondaryButton(
                    title: LocalizationManager.shared.t("vocab.listen"),
                    icon: "volume_up",
                    isEnabled: true,
                    action: {
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.impactOccurred()
                        viewModel.playAudio(word: task.word.word)
                    }
                )
            }
        }
    }

    // MARK: - Stat Cluster

    private var statCluster: some View {
        HStack(spacing: Spacing.sm) {
            // Word Root
            if let root = task.word.wordRoot {
                VocabStatBadge(
                    label: LocalizationManager.shared.t("vocab.wordRoot"),
                    value: root,
                    style: .root
                )
            }

            // Mastery level
            VocabStatBadge(
                label: LocalizationManager.shared.t("vocab.mastery"),
                value: "—",
                style: .normal
            )
        }
    }

    // MARK: - Actions

    private func checkAnswer() {
        let target = task.word.word.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let input = viewModel.currentInput.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let isCorrect = (target == input)
        viewModel.submitAnswer(isCorrect: isCorrect)
    }
}
