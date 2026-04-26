import SwiftUI

// MARK: - Expansion Station View (Station 2)

/// Station 2: Sentence Expansion with Skeleton Hint.
/// Shows skeleton hints instead of keyword chips, with monospace font.
struct ExpansionStationView: View {
    let exercise: ExpansionExercise
    @Binding var inputText: String
    @Binding var feedbackState: StationFeedbackState
    let onInputChanged: () -> Void

    @State private var showAnswer = false
    @FocusState private var isFocused: Bool

    private var borderColor: Color {
        switch feedbackState {
        case .correct: return Color.App.accentGreen
        case .error: return Color.App.accentRed
        case .softPass: return Color.App.writingOrange
        case .none: return Color.App.textSecondary.opacity(0.3)
        }
    }

    private var skeletonHint: String {
        SkeletonGenerator.generateSkeletonHint(
            from: exercise.resultSentence,
            keywords: exercise.targetKeywords
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    // Basic sentence card with skeleton hint
                    resultSentenceCard

                    // TextEditor (multiline)
                    inputArea

                    // Show Answer button
                    showAnswerButton
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }

            Spacer()
        }
        .onAppear { ScreenLogger.log("ExpansionStationView") }
    }

    // MARK: - Result Sentence Card

    private var resultSentenceCard: some View {
        VStack(spacing: 16) {
            // Vietnamese meaning (to, rõ, bold)
            Text(exercise.vietnameseMeaning)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(Color.App.accentBlue)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color.App.accentBlue.opacity(0.08))
                .cornerRadius(12)

            // Skeleton Hint (monospace, bold)
            Text(skeletonHint)
                .font(.system(size: 17, weight: .semibold, design: .monospaced))
                .foregroundColor(Color.App.writing)
                .multilineTextAlignment(.leading)
                .lineSpacing(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color.App.writing.opacity(0.08))
                .cornerRadius(12)

            // Target keywords indicator
            HStack(spacing: 8) {
                Image(systemName: "key.fill")
                    .font(.system(size: 12))
                    .foregroundColor(Color.App.writingAmber)

                Text("writing.keywordsHint".localized())
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)

                ForEach(exercise.targetKeywords, id: \.self) { keyword in
                    Text(keyword)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color.App.writingAmber)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.App.writingAmber.opacity(0.1))
                        .cornerRadius(6)
                }
            }

            // Optional hint
            if let hint = exercise.hint {
                Text(hint)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }

    // MARK: - Input Area

    private var inputArea: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $inputText)
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(Color.App.writing)
                .scrollContentBackground(.hidden)
                .padding(16)
                .frame(minHeight: 140)
                .background(Color.App.surface)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(borderColor, lineWidth: feedbackState.isCorrect || feedbackState.isError ? 2 : 1.5)
                )
                .focused($isFocused)
                .onChange(of: inputText) { _, _ in
                    onInputChanged()
                }

            if inputText.isEmpty {
                Text("writing.expand".localized())
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(Color.App.textSecondary.opacity(0.5))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 24)
                    .allowsHitTesting(false)
            }
        }
    }

    // MARK: - Show Answer Button

    private var showAnswerButton: some View {
        Button(action: showCorrectAnswer) {
            HStack(spacing: 6) {
                Image(systemName: "eye.fill")
                    .font(.system(size: 12))
                Text("writing.showAnswer".localized())
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundColor(Color.App.textSecondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.App.surface)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.App.textSecondary.opacity(0.3), lineWidth: 1)
            )
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    // MARK: - Actions

    private func showCorrectAnswer() {
        // Fill with the basic sentence + expanded version hint
        inputText = exercise.resultSentence
        WritingHaptic.light()
    }
}
