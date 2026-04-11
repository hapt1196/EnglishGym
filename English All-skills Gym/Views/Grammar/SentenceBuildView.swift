import SwiftUI

struct SentenceBuildView: View {
    @State var vm: SentenceBuildViewModel
    private let onDone: (Int, Int) -> Void

    init(exercises: [SentenceBuildingExercise], onDone: @escaping (Int, Int) -> Void) {
        _vm = State(initialValue: SentenceBuildViewModel(exercises: exercises))
        self.onDone = onDone
    }

    var body: some View {
        VStack(spacing: 0) {
            GrammarStepHeader(
                step: 2, title: LocalizationManager.shared.t("grammar.buildSentence"),
                subtitle: LocalizationManager.shared.t("grammar.bsInstruction"),
                color: Color.App.accentBlue,
                index: 0, total: 1
            )

            if vm.showResult {
                SBResultPanel(isCorrect: vm.isCorrect, correctSentence: vm.exercise.correctSentence, onContinue: {
                    vm.next()
                })
                .onAppear {
                    // If last exercise & correct, notify parent
                }
            } else {
                ScrollView {
                    VStack(spacing: 28) {
                        // Vietnamese meaning card
                        VStack(spacing: 8) {
                            Text(LocalizationManager.shared.t("grammar.vietnamese"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color.App.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(vm.exercise.vietnameseMeaning)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color.App.textPrimary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(20)
                        .background(Color.App.surface)
                        .cornerRadius(16)

                        // Answer Row (assembled so far)
                        VStack(alignment: .leading, spacing: 10) {
                            Text(LocalizationManager.shared.t("grammar.yourAnswer"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color.App.textSecondary)

                            if vm.answerTokens.isEmpty {
                                Text(LocalizationManager.shared.t("grammar.tapToBuild"))
                                    .font(.system(size: 14))
                                    .foregroundColor(Color.App.textSecondary.opacity(0.5))
                                    .frame(maxWidth: .infinity, minHeight: 52)
                                    .background(Color.App.surface)
                                    .cornerRadius(12)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(
                                        Color.App.accentBlue.opacity(0.3), style: StrokeStyle(lineWidth: 1.5, dash: [5])
                                    ))
                            } else {
                                FlowTokenLayout(tokens: vm.answerTokens, color: Color.App.accentBlue) { token in
                                    vm.returnToBank(token)
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.App.surface)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                        // Bank Row (tokens to pick from)
                        VStack(alignment: .leading, spacing: 10) {
                            Text(LocalizationManager.shared.t("grammar.wordBank"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color.App.textSecondary)

                            FlowTokenLayout(tokens: vm.bankTokens, color: Color.App.textSecondary) { token in
                                vm.moveToAnswer(token)
                            }
                        }
                        .padding(16)
                        .background(Color.App.surface)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)
                    }
                    .padding(.horizontal, 20).padding(.top, 8)
                }

                Spacer()

                Button(action: { vm.checkAnswer() }) {
                    Text(LocalizationManager.shared.t("grammar.check"))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(vm.canCheck ? Color.App.accentBlue : Color.App.textSecondary.opacity(0.3))
                        .cornerRadius(16)
                }
                .disabled(!vm.canCheck)
                .padding(.horizontal, 20).padding(.bottom, 28)
            }
        }
        .onAppear {
            ScreenLogger.log("SentenceBuildView")
            vm.onAllDone = onDone
        }
    }
}

// MARK: - Flow Token Layout (tap-to-pick, no drag needed for simplicity)

struct FlowTokenLayout: View {
    let tokens: [SentenceBuildViewModel.WordToken]
    let color: Color
    let onTap: (SentenceBuildViewModel.WordToken) -> Void

    var body: some View {
        // Wrap tokens into rows
        let rows = buildRows(tokens: tokens)
        VStack(alignment: .leading, spacing: 8) {
            ForEach(rows, id: \.first?.id) { row in
                HStack(spacing: 8) {
                    ForEach(row) { token in
                        Text(token.text)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(color == Color.App.textSecondary ? Color.App.textPrimary : .white)
                            .padding(.horizontal, 14).padding(.vertical, 9)
                            .background(color == Color.App.textSecondary
                                        ? Color.App.background
                                        : color.opacity(0.85))
                            .cornerRadius(10)
                            .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 2)
                            .onTapGesture { withAnimation(.spring(response: 0.25)) { onTap(token) } }
                    }
                }
            }
        }
    }

    private func buildRows(tokens: [SentenceBuildViewModel.WordToken]) -> [[SentenceBuildViewModel.WordToken]] {
        // Simple fixed-count grouping: 4 tokens per row
        stride(from: 0, to: tokens.count, by: 4).map {
            Array(tokens[$0..<min($0 + 4, tokens.count)])
        }
    }
}

// MARK: - SB Result Panel

struct SBResultPanel: View {
    let isCorrect: Bool
    let correctSentence: String
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(isCorrect ? Color.App.accentGreen : Color.App.accentRed)
            Text(isCorrect ? LocalizationManager.shared.t("grammar.perfect") : LocalizationManager.shared.t("grammar.wrongOrder"))
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
            VStack(spacing: 6) {
                Text(LocalizationManager.shared.t("grammar.correctSentence")).font(.system(size: 13)).foregroundColor(Color.App.textSecondary)
                Text(correctSentence).font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color.App.accentBlue).multilineTextAlignment(.center)
            }
            .padding(16).background(Color.App.surface).cornerRadius(14)
            .padding(.horizontal, 20)
            Spacer()
            Button(action: onContinue) {
                Text(LocalizationManager.shared.t("grammar.continueBtn"))
                    .font(.system(size: 18, weight: .bold)).foregroundColor(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 18)
                    .background(isCorrect ? Color.App.accentGreen : Color.App.accentBlue)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 20).padding(.bottom, 28)
        }
    }
}
