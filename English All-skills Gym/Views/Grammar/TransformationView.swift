import SwiftUI
import SwiftData

struct TransformationView: View {
    @Bindable var viewModel: GrammarTopicViewModel
    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            GrammarStepHeader(
                step: 3, title: LocalizationManager.shared.t("grammar.fillBlank"),
                subtitle: LocalizationManager.shared.t("grammar.fbInstruction"),
                color: Color.App.vocabulary,
                index: viewModel.trIndex,
                total: viewModel.topic.exercises.transformations.count
            )

            if let ex = viewModel.currentTR {
                if viewModel.trShowResult {
                    TRResultPanel(
                        isCorrect: viewModel.trLastCorrect,
                        exercise: ex,
                        userInput: viewModel.trInput,
                        onContinue: {
                            isInputFocused = false
                            viewModel.nextTransformation()
                        }
                    )
                } else {
                    ScrollView {
                        VStack(spacing: 28) {
                            // Prompt sentence card with blank
                            VStack(spacing: 16) {
                                Text(ex.promptSentence)
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundColor(Color.App.textPrimary)
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(6)

                                Text(LocalizationManager.shared.t("grammar.hint") + " \(ex.hint)")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color.App.vocabulary.opacity(0.8))
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(Color.App.vocabulary.opacity(0.1))
                                    .cornerRadius(8)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(24)
                            .background(Color.App.surface)
                            .cornerRadius(20)
                            .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)

                            // Input
                            TextField("", text: $viewModel.trInput)
                                .placeholder(when: viewModel.trInput.isEmpty) {
                                    Text(LocalizationManager.shared.t("grammar.fillPlaceholder")).foregroundColor(Color.App.textSecondary.opacity(0.5))
                                }
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(Color.App.vocabulary)
                                .multilineTextAlignment(.center)
                                .padding(20)
                                .background(Color.App.surface)
                                .cornerRadius(16)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.App.vocabulary.opacity(0.3), lineWidth: 1.5))
                                .focused($isInputFocused)
                                .onAppear { isInputFocused = true }
                        }
                        .padding(.horizontal, 20).padding(.top, 8)
                    }

                    Spacer()

                    Button(action: { viewModel.submitTransformation() }) {
                        Text(LocalizationManager.shared.t("grammar.check"))
                            .font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 18)
                            .background(viewModel.trInput.isEmpty
                                        ? Color.App.textSecondary.opacity(0.3)
                                        : Color.App.vocabulary)
                            .cornerRadius(16)
                            .shadow(color: Color.App.vocabulary.opacity(0.25), radius: 8, x: 0, y: 3)
                    }
                    .disabled(viewModel.trInput.isEmpty)
                    .padding(.horizontal, 20).padding(.bottom, 28)
                }
            }
        }
        .onAppear { ScreenLogger.log("TransformationView") }
    }
}

// MARK: - TR Result Panel

struct TRResultPanel: View {
    let isCorrect: Bool
    let exercise: TransformationExercise
    let userInput: String
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(isCorrect ? Color.App.accentGreen : Color.App.accentRed)

            Text(isCorrect ? LocalizationManager.shared.t("grammar.excellent") : LocalizationManager.shared.t("grammar.needReview"))
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color.App.textPrimary)

            VStack(spacing: 10) {
                if !isCorrect {
                    HStack {
                        Text(LocalizationManager.shared.t("grammar.yourAnswer")).foregroundColor(Color.App.textSecondary)
                        Text(userInput).bold().foregroundColor(Color.App.accentRed)
                    }
                    .font(.system(size: 15))
                }
                HStack {
                    Text(LocalizationManager.shared.t("grammar.correctAnswer")).foregroundColor(Color.App.textSecondary)
                    Text(exercise.acceptedAnswers.first ?? "")
                        .bold().foregroundColor(Color.App.accentGreen)
                }
                .font(.system(size: 15))

                Text(exercise.explanation)
                    .font(.system(size: 14)).foregroundColor(Color.App.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
            .padding(20)
            .background(Color.App.surface)
            .cornerRadius(16)
            .padding(.horizontal, 20)

            Spacer()

            Button(action: onContinue) {
                Text(LocalizationManager.shared.t("grammar.continueBtn"))
                    .font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 18)
                    .background(isCorrect ? Color.App.accentGreen : Color.App.accentRed)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 20).padding(.bottom, 28)
        }
    }
}
