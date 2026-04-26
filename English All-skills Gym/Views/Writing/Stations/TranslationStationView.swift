import SwiftUI

struct TranslationStationView: View {
    let exercise: TranslationExercise
    @Binding var inputText: String
    @Binding var feedbackState: StationFeedbackState
    let onInputChanged: () -> Void

    @FocusState private var isFocused: Bool

    private var borderColor: Color {
        switch feedbackState {
        case .correct: return Color.App.accentGreen
        case .error: return Color.App.accentRed
        case .softPass: return Color.App.writingOrange
        case .none: return Color.App.textSecondary.opacity(0.3)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    // Prompt card
                    VStack(spacing: 16) {
                        Text(exercise.promptVietnamese)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color.App.textPrimary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(6)

                        // Required keywords chips
                        HStack(spacing: 8) {
                            ForEach(exercise.requiredKeywords, id: \.self) { keyword in
                                Text("[\(keyword)]")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(Color.App.accentRed)
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(Color.App.accentRed.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(Color.App.surface)
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)

                    // Input field
                    TextField("", text: $inputText)
                        .placeholder(when: inputText.isEmpty) {
                            Text("writing.typeTranslation".localized())
                                .foregroundColor(Color.App.textSecondary.opacity(0.5))
                        }
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(Color.App.writing)
                        .padding(20)
                        .background(Color.App.surface)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(borderColor, lineWidth: feedbackState.isCorrect || feedbackState.isError ? 2 : 1.5)
                        )
                        .focused($isFocused)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .onChange(of: inputText) { _, _ in
                            onInputChanged()
                        }
                        .onAppear {
                            ScreenLogger.log("TranslationStationView")
                            isFocused = true
                        }
                }
                .padding(.horizontal, 20).padding(.top, 8)
            }

            Spacer()
        }
    }
}
