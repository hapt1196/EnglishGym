import SwiftUI

// MARK: - Block Building Station View (Station 4)

/// Station 4: Paragraph Building with Template Skeleton, Real-time Preview, and Assembly Animation.
/// Users build a paragraph by filling in 3 blocks (Topic Sentence, Explanation, Example).
struct BlockBuildingStationView: View {
    let exercise: BlockBuildingExercise
    @Binding var blockInputs: [String]
    @Binding var feedbackState: StationFeedbackState
    @Binding var isCTAEnabled: Bool
    let onInputChanged: () -> Void

    @State private var focusedBlockIndex: Int?
    @State private var showAssemblyAnimation = false
    @State private var assembledParagraph: String = ""
    @State private var showPreview = false

    @Namespace private var namespace

    private let blockLabels = ["writing.topicSentence", "writing.explanation", "writing.example"]
    private let blockColors: [Color] = [Color.App.writing, Color.App.writingAmber, Color.App.writingOrange]

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 20) {
                        // Topic Card
                        topicCard

                        // 3 Block Inputs
                        ForEach(0..<3, id: \.self) { index in
                            BlockInputView(
                                blockIndex: index,
                                exercise: exercise,
                                inputText: blockBinding(for: index),
                                borderColor: borderColor(for: index),
                                isFocused: focusedBlockIndex == index,
                                skeletonHint: blockSkeletonHint(for: index),
                                templatePrefix: blockPrefix(for: index),
                                onFocusChange: { focused in
                                    focusedBlockIndex = focused ? index : nil
                                }
                            )
                            .id(index)
                        }

                        // Preview Section
                        previewSection

                        // Assembly Animation (hidden by default)
                        if showAssemblyAnimation {
                            assembledParagraphView
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 120)
                }
                .onChange(of: focusedBlockIndex) { _, newIndex in
                    if let idx = newIndex {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            proxy.scrollTo(idx, anchor: .center)
                        }
                    }
                }
            }
        }
        .onAppear { ScreenLogger.log("BlockBuildingStationView") }
    }

    // MARK: - Topic Card

    private var topicCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "text.alignleft")
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.writingBlue)

                Text("writing.topic".localized())
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)
            }

            Text(exercise.topic)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color.App.textPrimary)
                .multilineTextAlignment(.leading)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 4)
    }

    // MARK: - Preview Section

    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "doc.text.magnifyingglass")
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.writingBlue)

                Text("writing.livePreview".localized())
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)

                Spacer()

                Button(action: { showPreview.toggle() }) {
                    Image(systemName: showPreview ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color.App.textSecondary)
                }
            }

            if showPreview {
                previewContent
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
        .background(Color.App.surface)
        .cornerRadius(12)
        .animation(.easeInOut(duration: 0.2), value: showPreview)
    }

    private var previewContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(0..<3, id: \.self) { index in
                let text = blockInputs[index]
                if !text.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(LocalizationManager.shared.t(blockLabels[index]))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(blockColors[index])
                            .textCase(.uppercase)

                        Text(text)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(Color.App.textPrimary)
                            .lineSpacing(2)
                    }
                    .padding(.vertical, 8)

                    if index < 2 {
                        Divider()
                    }
                }
            }

            if blockInputs.allSatisfy({ $0.isEmpty }) {
                Text("writing.startTypingPreview".localized())
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color.App.textSecondary.opacity(0.6))
                    .italic()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.App.background)
        .cornerRadius(8)
    }

    // MARK: - Assembled Paragraph View

    private var assembledParagraphView: some View {
        VStack(spacing: 16) {
            // Final paragraph
            Text(assembledParagraph)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(Color.App.textPrimary)
                .multilineTextAlignment(.leading)
                .lineSpacing(6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(
                    LinearGradient(
                        colors: [Color.white, Color.white.opacity(0.95)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 6)

            // Sample comparison
            if let sample = exercise.sampleAnswer {
                VStack(alignment: .leading, spacing: 8) {
                    Text("writing.sampleAnswer".localized())
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color.App.writingBlue)
                        .textCase(.uppercase)

                    Text(sample)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(Color.App.textSecondary)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(4)
                }
                .padding(16)
                .background(Color.App.writingBlue.opacity(0.08))
                .cornerRadius(12)
            }
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .transition(.scale.combined(with: .opacity))
    }

    // MARK: - Computed Properties

    private func blockBinding(for index: Int) -> Binding<String> {
        Binding(
            get: { self.blockInputs[index] },
            set: { newValue in
                self.blockInputs[index] = newValue
                self.onInputChanged()
            }
        )
    }

    private func borderColor(for index: Int) -> Color {
        guard feedbackState.isError else {
            return Color.App.textSecondary.opacity(0.3)
        }
        let text = blockInputs[index]
        return text.wordCount >= exercise.minimumWordsPerBlock
            ? Color.App.accentGreen
            : Color.App.accentRed
    }

    private func blockSkeletonHint(for index: Int) -> String {
        switch index {
        case 0: return exercise.topicSentenceHint
        case 1: return exercise.explanationHint
        case 2: return exercise.exampleHint
        default: return ""
        }
    }

    private func blockPrefix(for index: Int) -> String {
        switch index {
        case 0: return "First of all, "
        case 1: return "This is because "
        case 2: return "For example, "
        default: return ""
        }
    }

    // MARK: - Assembly Animation

    func triggerAssemblyAnimation() {
        assembledParagraph = blockInputs.joined(separator: " ")

        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            showAssemblyAnimation = true
        }

        WritingHaptic.success()
    }
}

// MARK: - Individual Block Input View

private struct BlockInputView: View {
    let blockIndex: Int
    let exercise: BlockBuildingExercise
    @Binding var inputText: String
    let borderColor: Color
    let isFocused: Bool
    let skeletonHint: String
    let templatePrefix: String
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
                    Text("writing.words".localized())
                }
            }

            // Template Skeleton Hint (monospace)
            HStack(spacing: 0) {
                Text(templatePrefix)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(blockColor)

                Text(skeletonHint)
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.App.background)
            .cornerRadius(8)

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
                    Text("writing.startTyping".localized())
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

