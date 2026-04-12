import SwiftUI

struct ExpansionStationView: View {
    let exercise: ExpansionExercise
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
                    // Basic sentence card
                    VStack(spacing: 16) {
                        Text(exercise.basicSentence)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(Color.App.textPrimary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(6)
                            .padding(16)
                            .frame(maxWidth: .infinity)
                            .background(Color.App.writing.opacity(0.08))
                            .cornerRadius(12)

                        // Target keywords chips
                        HStack(spacing: 8) {
                            ForEach(exercise.targetKeywords, id: \.self) { keyword in
                                Text("[\(keyword)]")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(Color.App.writingAmber)
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(Color.App.writingAmber.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }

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

                    // TextEditor (multiline)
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
                            Text("writing.expand").localized()
                                .font(.system(size: 17, weight: .medium))
                                .foregroundColor(Color.App.textSecondary.opacity(0.5))
                                .padding(.horizontal, 20).padding(.vertical, 24)
                                .allowsHitTesting(false)
                        }
                    }
                }
                .padding(.horizontal, 20).padding(.top, 8)
            }

            Spacer()
        }
        .onAppear { ScreenLogger.log("ExpansionStationView") }
    }
}
