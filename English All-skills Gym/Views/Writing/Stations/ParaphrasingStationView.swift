import SwiftUI

// MARK: - Paraphrasing Station View (Station 3)

/// Station 3: Paraphrasing with High-Density Skeleton and Soft Pass.
/// Shows dense skeleton hints and allows minor typos (1-2 characters difference).
struct ParaphrasingStationView: View {
    let exercise: ParaphrasingExercise
    @Binding var inputText: String
    @Binding var feedbackState: StationFeedbackState
    let onInputChanged: () -> Void

    var showAnswerHighlighted: Bool = false
    var onShowAnswer: (() -> Void)?

    @FocusState private var isFocused: Bool

    private var borderColor: Color {
        switch feedbackState {
        case .correct: return Color.App.accentGreen
        case .error: return Color.App.accentRed
        case .softPass: return Color.App.writingOrange // Yellow for soft pass
        case .none: return Color.App.textSecondary.opacity(0.3)
        }
    }

    private var borderLineWidth: CGFloat {
        feedbackState.isCorrect || feedbackState.isError || feedbackState.isSoftPass ? 2 : 1.5
    }

    private var denseSkeletonHint: String {
        // Generate skeleton for the sentence after prefix
        let targetSentence = extractTargetSentence()
        return SkeletonGenerator.generateDenseSkeletonHint(
            from: targetSentence,
            keywords: exercise.acceptedAnswers.flatMap { $0.components(separatedBy: " ") } ?? []
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    // Original sentence card
                    originalSentenceCard

                    // Skeleton hint area
                    skeletonHintArea

                    // Input with fixed prefix
                    inputArea

                    // Action buttons
                    actionButtons
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }

            Spacer()
        }
        .onAppear {
            ScreenLogger.log("ParaphrasingStationView")
            isFocused = true
        }
    }

    // MARK: - Original Sentence Card

    private var originalSentenceCard: some View {
        VStack(spacing: 16) {
            Text("writing.original".localized())
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)
                .textCase(.uppercase)

            Text(exercise.originalSentence)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color.App.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }

    // MARK: - Skeleton Hint Area

    private var skeletonHintArea: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "text.badge.checkmark")
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.writingOrange)

                Text("writing.fillInBlanks".localized())
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color.App.textSecondary)
            }

            // Dense skeleton hint (monospace)
            HStack(spacing: 0) {
                Text(exercise.prefixText)
                    .font(.system(size: 17, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.App.writingOrange)

                Text(generateHintAfterPrefix())
                    .font(.system(size: 17, weight: .semibold, design: .monospaced))
                    .foregroundColor(Color.App.writing)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.App.writing.opacity(0.08))
            .cornerRadius(12)

            // Legend
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.App.writingOrange)
                        .frame(width: 8, height: 8)
                    Text("writing.fixed".localized())
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                }

                HStack(spacing: 4) {
                    Text("x_")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(Color.App.writing)
                    Text("writing.fillThis".localized())
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                }
            }
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(16)
    }

    // MARK: - Input Area

    private var inputArea: some View {
        ZStack(alignment: .leading) {
            HStack(spacing: 0) {
                // Fixed prefix (non-editable)
                Text(exercise.prefixText)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.App.writingOrange)
                    .fixedSize()

                // Editable input
                TextField("", text: $inputText)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color.App.writing)
                    .focused($isFocused)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .onChange(of: inputText) { _, _ in
                        onInputChanged()
                    }
            }
            .padding(20)
            .background(Color.App.surface)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: borderLineWidth)
            )

            if inputText.isEmpty {
                HStack(spacing: 0) {
                    Text(exercise.prefixText)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color.App.writingOrange.opacity(0.6))

                    Text("writing.typeParaphrase".localized())
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(Color.App.textSecondary.opacity(0.5))
                }
                .padding(20)
                .allowsHitTesting(false)
            }
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Spacer()

            // Show Answer button
            Button(action: {
                showCorrectAnswer()
                onShowAnswer?()
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "eye.fill")
                        .font(.system(size: 12))
                    Text("writing.showAnswer".localized())
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(showAnswerHighlighted ? .white : Color.App.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(showAnswerHighlighted ? Color.App.writingOrange : Color.App.surface)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(showAnswerHighlighted ? Color.clear : Color.App.textSecondary.opacity(0.3), lineWidth: 1)
                )
            }
        }
    }

    // MARK: - Helpers

    private func extractTargetSentence() -> String {
        // Get the first accepted answer and remove the prefix
        guard let firstAnswer = exercise.acceptedAnswers.first else {
            return ""
        }

        let normalizedPrefix = exercise.prefixText.lowercased().trimmingCharacters(in: .whitespaces)
        let normalizedAnswer = firstAnswer.lowercased()

        if normalizedAnswer.hasPrefix(normalizedPrefix) {
            let afterPrefix = String(firstAnswer.dropFirst(exercise.prefixText.count))
            return afterPrefix.trimmingCharacters(in: .whitespaces)
        }

        return firstAnswer
    }

    private func generateHintAfterPrefix() -> String {
        let targetSentence = extractTargetSentence()
        let allWords = targetSentence.components(separatedBy: " ")
        let keywords = exercise.acceptedAnswers.flatMap { $0.components(separatedBy: " ") } ?? []
        let keywordSet = Set(keywords.map { $0.lowercased() })

        return allWords.map { word in
            let cleanWord = word.lowercased().trimmingCharacters(in: .punctuationCharacters)
            if keywordSet.contains(cleanWord) {
                return word
            } else {
                return SkeletonGenerator.denseSkeletonize(word)
            }
        }.joined(separator: " ")
    }

    private func showCorrectAnswer() {
        // Fill with the first accepted answer
        if let correctAnswer = exercise.acceptedAnswers.first {
            inputText = correctAnswer
            WritingHaptic.light()
        }
    }
}
