import SwiftUI

struct BlockBuildingStationView: View {
    let exercise: BlockBuildingExercise
    @Binding var blockInputs: [String]
    @Binding var feedbackState: StationFeedbackState
    @Binding var isCTAEnabled: Bool
    let onInputChanged: () -> Void

    @FocusState private var focusedBlockIndex: Int?

    private let blockHints = ["State your main point...", "Explain why...", "Give an example..."]

    private func borderColor(for index: Int) -> Color {
        guard feedbackState.isError else {
            return Color.App.textSecondary.opacity(0.3)
        }
        let text = blockInputs[index]
        return text.wordCount >= 5 ? Color.App.accentGreen : Color.App.accentRed
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 20) {
                    ForEach(0..<3, id: \.self) { index in
                        BlockInputView(
                            blockIndex: index,
                            exercise: exercise,
                            inputText: blockBinding(for: index),
                            borderColor: borderColor(for: index),
                            isFocused: focusedBlockIndex == index,
                            hint: blockHint(for: index),
                            onFocusChange: { focused in
                                focusedBlockIndex = focused ? index : nil
                            }
                        )
                        .id(index)
                    }
                }
                .padding(.horizontal, 20).padding(.top, 8)
                .padding(.bottom, 120) // Space for CTA button
            }
            .onChange(of: focusedBlockIndex) { _, newIndex in
                if let idx = newIndex {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        proxy.scrollTo(idx, anchor: .center)
                    }
                }
            }
        }
        .onAppear { ScreenLogger.log("BlockBuildingStationView") }
    }

    private func blockBinding(for index: Int) -> Binding<String> {
        Binding(
            get: { self.blockInputs[index] },
            set: { newValue in
                self.blockInputs[index] = newValue
                self.onInputChanged()
            }
        )
    }

    private func blockHint(for index: Int) -> String {
        switch index {
        case 0: return exercise.topicSentenceHint
        case 1: return exercise.explanationHint
        case 2: return exercise.exampleHint
        default: return ""
        }
    }
}

// MARK: - Individual Block Input View

private struct BlockInputView: View {
    let blockIndex: Int
    let exercise: BlockBuildingExercise
    @Binding var inputText: String
    let borderColor: Color
    let isFocused: Bool
    let hint: String
    let onFocusChange: (Bool) -> Void

    @FocusState private var isEditorFocused: Bool

    private var wordCount: Int {
        inputText.trimmed.split(separator: " ").count
    }

    private var meetsMinimum: Bool {
        wordCount >= exercise.minimumWordsPerBlock
    }

    private var blockLabel: String {
        ["writing.topicSentence", "writing.explanation", "writing.example"].map { LocalizationManager.shared.t($0) }[blockIndex]
    }

    private var blockColor: Color {
        [Color.App.writing, Color.App.writingAmber, Color.App.writingOrange][blockIndex]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Block header
            HStack {
                Text("\(LocalizationManager.shared.t("writing.block")) \(blockIndex + 1)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(blockColor)
                    .cornerRadius(6)

                Text(blockLabel)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color.App.textPrimary)

                Spacer()

                // Word count indicator
                HStack(spacing: 4) {
                    Image(systemName: meetsMinimum ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 12))
                        .foregroundColor(meetsMinimum ? Color.App.accentGreen : Color.App.textSecondary)

                    Text("\(wordCount) ")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(meetsMinimum ? Color.App.accentGreen : Color.App.textSecondary)
                    Text("writing.words").localized()
                }
            }

            // Hint text
            Text(hint)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color.App.textSecondary.opacity(0.8))
                .italic()

            // TextEditor
            ZStack(alignment: .topLeading) {
                TextEditor(text: $inputText)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color.App.textPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(14)
                    .frame(minHeight: 90)
                    .background(Color.App.surface)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(borderColor, lineWidth: isFocused ? 2 : 1.5)
                    )
                    .focused($isEditorFocused)
                    .onChange(of: isEditorFocused) { _, newValue in
                        onFocusChange(newValue)
                    }

                if inputText.isEmpty {
                    Text("writing.startTyping").localized()
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.App.textSecondary.opacity(0.5))
                        .padding(.horizontal, 18).padding(.vertical, 22)
                        .allowsHitTesting(false)
                }
            }
        }
        .padding(16)
        .background(Color.App.background)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(isFocused ? 0.08 : 0.03),
                radius: isFocused ? 12 : 8, x: 0, y: isFocused ? 6 : 4)
    }
}

