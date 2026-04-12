import SwiftUI

struct ParaphrasingStationView: View {
    let exercise: ParaphrasingExercise
    @Binding var inputText: String
    @Binding var feedbackState: StationFeedbackState
    let onInputChanged: () -> Void

    @FocusState private var isFocused: Bool

    private var borderColor: Color {
        switch feedbackState {
        case .correct: return Color.App.accentGreen
        case .error: return Color.App.accentRed
        case .none: return Color.App.textSecondary.opacity(0.3)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    // Original sentence card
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

                    // Input with fixed prefix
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
                                .stroke(borderColor, lineWidth: feedbackState.isCorrect || feedbackState.isError ? 2 : 1.5)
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
                .padding(.horizontal, 20).padding(.top, 8)
            }

            Spacer()
        }
        .onAppear {
            ScreenLogger.log("ParaphrasingStationView")
            isFocused = true
        }
    }
}
