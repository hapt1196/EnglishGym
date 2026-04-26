import SwiftUI
import SwiftData

// MARK: - Reading Drill View (Core Screen)

/// Màn hình drill chính cho Reading module.
/// Giống WritingDrillView - fullScreenCover với 4 stations.
struct ReadingDrillView: View {
    @State private var viewModel: ReadingDrillViewModel
    @Environment(\.modelContext) private var modelContext

    let onDismiss: () -> Void

    @State private var showResult = false
    @State private var showQuitSheet = false

    init(article: ReadingArticle, onDismiss: @escaping () -> Void = {}) {
        _viewModel = State(initialValue: ReadingDrillViewModel(article: article))
        self.onDismiss = onDismiss
    }

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Bar
                readingTopBar

                // Progress Bar
                progressBar

                // Station Content
                stationContent
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))

                // Feedback Area
                if viewModel.feedbackState != .none {
                    feedbackView
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .opacity
                        ))
                }

                // Bottom CTA
                ctaButton
            }
        }
        .fullScreenCover(isPresented: $showResult) {
            ReadingResultView(
                result: viewModel.buildDrillResult(),
                onDismiss: {
                    showResult = false
                    onDismiss()
                }
            )
        }
        .sheet(isPresented: $showQuitSheet) {
            quitConfirmationSheet
        }
        .onChange(of: viewModel.feedbackState) { _, newValue in
            if newValue.isCorrect && viewModel.currentStation == .comprehension {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showResult = true
                }
            }
        }
        .onAppear { ScreenLogger.log("ReadingDrillView", details: viewModel.article.title) }
    }

    // MARK: - Top Bar

    private var readingTopBar: some View {
        HStack {
            Button(action: {
                if viewModel.hasAnyInput {
                    showQuitSheet = true
                } else {
                    onDismiss()
                }
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(Color.App.surface)
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
            }

            Spacer()

            Text(viewModel.currentStationText)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)

            Spacer()

            Circle()
                .fill(Color(hex: viewModel.currentStation.colorHex))
                .frame(width: 36, height: 36)
                .overlay(
                    Text("\(viewModel.currentStation.rawValue)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                )
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        HStack(spacing: 6) {
            ForEach(1...4, id: \.self) { index in
                Rectangle()
                    .fill(
                        index <= viewModel.currentStation.rawValue
                        ? stationColor(for: index)
                        : Color.App.textSecondary.opacity(0.2)
                    )
                    .frame(height: 4)
                    .cornerRadius(2)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }

    private func stationColor(for index: Int) -> Color {
        switch index {
        case 1: return Color(hex: ReadingDrillViewModel.Station.scanning.colorHex)
        case 2: return Color(hex: ReadingDrillViewModel.Station.skimming.colorHex)
        case 3: return Color(hex: ReadingDrillViewModel.Station.reference.colorHex)
        case 4: return Color(hex: ReadingDrillViewModel.Station.comprehension.colorHex)
        default: return Color.App.textSecondary
        }
    }

    // MARK: - Station Content

    @ViewBuilder
    private var stationContent: some View {
        switch viewModel.currentStation {
        case .scanning:
            ReadingScanningStationView(viewModel: viewModel)

        case .skimming:
            ReadingSkimmingStationView(viewModel: viewModel)

        case .reference:
            ReadingReferenceStationView(viewModel: viewModel)

        case .comprehension:
            ReadingComprehensionStationView(viewModel: viewModel)
        }
    }

    // MARK: - Feedback View

    private var feedbackView: some View {
        HStack(spacing: 12) {
            Image(systemName: viewModel.feedbackState.isCorrect ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(viewModel.feedbackState.isCorrect ? Color.App.listening : Color.App.grammar)

            Text(viewModel.feedbackMessage)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(viewModel.feedbackState.isCorrect ? Color.App.listening : Color.App.grammar)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            (viewModel.feedbackState.isCorrect ? Color.App.listening : Color.App.grammar)
                .opacity(0.08)
        )
        .cornerRadius(12)
        .padding(.horizontal, 20)
    }

    // MARK: - CTA Button

    private var ctaButton: some View {
        VStack(spacing: 0) {
            Divider()

            Button(action: handleCTATap) {
                Text(viewModel.ctaButtonText)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(viewModel.isCTADisabled ? Color.App.textSecondary.opacity(0.3) : Color(hex: viewModel.currentStation.colorHex))
                    .cornerRadius(16)
            }
            .disabled(viewModel.isCTADisabled)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
        .background(Color.App.surface)
    }

    private func handleCTATap() {
        if viewModel.feedbackState.isCorrect {
            if viewModel.currentStation == .comprehension {
                showResult = true
            } else {
                viewModel.moveToNextStation()
            }
        } else if viewModel.ctaButtonText == "Try Again" {
            viewModel.resetStationState()
        } else {
            viewModel.ctaButtonTapped()
        }
    }

    // MARK: - Quit Sheet

    private var quitConfirmationSheet: some View {
        VStack(spacing: 20) {
            Text("reading.quitTitle".localized())
                .font(.headline)
            Text("reading.progressLost".localized())
                .font(.subheadline)
                .foregroundColor(.secondary)
            HStack(spacing: 16) {
                Button("shared.cancel".localized()) {
                    showQuitSheet = false
                }
                .buttonStyle(.bordered)

                Button("shared.quit".localized()) {
                    showQuitSheet = false
                    onDismiss()
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
        }
        .padding(30)
    }
}

// MARK: - Scanning Station View

private struct ReadingScanningStationView: View {
    @Bindable var viewModel: ReadingDrillViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Question Banner
                if let task = viewModel.scanningTask {
                    QuestionBannerView(
                        question: task.questionText ?? "",
                        stationNumber: 1,
                        stationName: "reading.scanning".localized()
                    )
                }

                // Method explanation
                ReadingMethodCard(
                    title: "reading.scanning".localized(),
                    subtitle: "reading.scanDesc".localized(),
                    content: """
                    **Cách làm:**
                    1. Đọc câu hỏi trước
                    2. Xác định từ khóa cần tìm (số, tên, ngày tháng...)
                    3. Di chuyển mắt nhanh qua văn bản để tìm
                    4. Tap/chọn đáp án khi tìm thấy
                    """,
                    example: "Ví dụ: Câu hỏi hỏi 'năm nào?' → Tìm các con số: 1935, 1988, 2022..."
                )

                // Paragraph
                if let paragraph = viewModel.scanningParagraph {
                    TappableParagraphView(
                        paragraphBody: paragraph.body,
                        correctAnswer: viewModel.scanningTask?.correctAnswer ?? "",
                        selectedRange: $viewModel.selectedRange,
                        isAnswerRevealed: $viewModel.isScanningAnswerRevealed
                    )
                    .padding(20)
                    .background(Color.App.surface)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
                }

                // Selected text indicator
                if let range = viewModel.selectedRange,
                   let paragraph = viewModel.scanningParagraph {
                    let selectedText = String(paragraph.body[range])
                        .trimmingCharacters(in: .whitespacesAndNewlines)

                    HStack {
                        Image(systemName: "hand.tap.fill")
                            .foregroundColor(Color.App.reading)
                        Text("reading.selected".localized() + " \"\(selectedText)\"")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textPrimary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.App.reading.opacity(0.1))
                    .cornerRadius(10)
                }

                // Answer feedback
                if viewModel.isScanningAnswerRevealed,
                   let task = viewModel.scanningTask {
                    AnswerFeedbackView(
                        isCorrect: task.isCorrect ?? false,
                        explanation: task.explanation ?? "",
                        vietnameseExplanation: task.vietnameseExplanation ?? ""
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 100)
        }
    }
}

// MARK: - Skimming Station View

private struct ReadingSkimmingStationView: View {
    @Bindable var viewModel: ReadingDrillViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Question Banner
                if viewModel.currentSkimmingTask != nil {
                    QuestionBannerView(
                        question: "reading.chooseHeading".localized(),
                        stationNumber: 2,
                        stationName: "reading.skimming".localized()
                    )
                }

                // Method explanation
                ReadingMethodCard(
                    title: "reading.skimming".localized(),
                    subtitle: "reading.skimDesc".localized(),
                    content: """
                    **Cách làm:**
                    1. Đọc nhanh toàn bộ đoạn văn (30 giây)
                    2. Xác định chủ đề chính của đoạn
                    3. Chọn heading phản ánh đúng ý đoạn

                    **Phân biệt Scanning vs Skimming:**
                    • **Scanning:** Tìm THÔNG TIN CỤ THỂ (số, tên, ngày)
                    • **Skimming:** Hiểu Ý CHÍNH của đoạn văn
                    """,
                    example: "Ví dụ: Đoạn nói về 'lỗ sâu' → Heading phù hợp: 'What Is a Wormhole?'"
                )

                // Paragraph
                if let paragraph = viewModel.currentSkimmingParagraph {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("reading.paragraph".localized())
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color.App.textSecondary)
                            .tracking(1)

                        Text(paragraph.body)
                            .font(.system(size: 15))
                            .foregroundColor(Color.App.textPrimary)
                            .lineSpacing(6)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.App.surface)
                            .cornerRadius(12)
                    }
                }

                // Vietnamese hint
                if let task = viewModel.currentSkimmingTask,
                   let hint = task.vietnameseHint {
                    HStack(spacing: 8) {
                        Image(systemName: "lightbulb.fill")
                            .foregroundColor(Color.App.reading)
                        Text(hint)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.App.reading.opacity(0.1))
                    .cornerRadius(10)
                }

                // Heading options
                if let task = viewModel.currentSkimmingTask {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("reading.heading".localized())
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color.App.textSecondary)
                            .tracking(1)

                        LazyVGrid(columns: columns, spacing: 12) {
                            HeadingOptionView(
                                heading: task.correctHeading ?? "",
                                isSelected: false,
                                isCorrect: nil,
                                action: { viewModel.submitSkimmingAnswer(task.correctHeading ?? "") }
                            )

                            if let distractors = task.distractorHeadings {
                                ForEach(distractors, id: \.self) { heading in
                                    HeadingOptionView(
                                        heading: heading,
                                        isSelected: false,
                                        isCorrect: nil,
                                        action: { viewModel.submitSkimmingAnswer(heading) }
                                    )
                                }
                            }
                        }
                    }
                }

                // Progress
                if !viewModel.skimmingTasks.isEmpty {
                    HStack {
                        Text("reading.progress".localized() + " \(viewModel.currentSkimmingIndex + 1)/\(viewModel.skimmingTasks.count)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)

                        Spacer()
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 100)
        }
    }
}

// MARK: - Reference Station View

private struct ReadingReferenceStationView: View {
    @Bindable var viewModel: ReadingDrillViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Question Banner
                if let task = viewModel.referenceTask {
                    QuestionBannerView(
                        question: "\"\(task.highlightedPronoun ?? "")\" \(LocalizationManager.shared.t("reading.refQuestion"))",
                        stationNumber: 3,
                        stationName: "reading.reference".localized()
                    )
                }

                // Method explanation
                ReadingMethodCard(
                    title: "reading.reference".localized(),
                    subtitle: "reading.refDesc".localized(),
                    content: """
                    **Cách làm:**
                    1. Xác định đại từ/ngữ in đậm (they, it, this, these...)
                    2. Đọc câu chứa đại từ đó
                    3. Quay lại câu trước đó tìm danh từ cùng số ít/nhiều
                    4. Kiểm tra ngữ cảnh phù hợp
                    """,
                    example: "Ví dụ: 'They' thường thay thế danh từ số nhiều đã nhắc đến trước đó"
                )

                // Paragraph with highlighted pronoun
                if let paragraph = viewModel.referenceParagraph {
                    HighlightedParagraphView(
                        paragraphBody: paragraph.body,
                        highlightedText: viewModel.referenceTask?.highlightedPronoun ?? ""
                    )
                }

                // Options
                if let task = viewModel.referenceTask {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("reading.chooseAnswer".localized())
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color.App.textSecondary)
                            .tracking(1)

                        ReferenceOptionView(
                            label: "A",
                            text: task.optionA ?? "",
                            isSelected: viewModel.selectedReferenceOption == "A",
                            isCorrect: task.userAnswer != nil ? (task.correctOption == "A") : nil,
                            isRevealed: task.userAnswer != nil,
                            action: { viewModel.selectedReferenceOption = "A" }
                        )

                        ReferenceOptionView(
                            label: "B",
                            text: task.optionB ?? "",
                            isSelected: viewModel.selectedReferenceOption == "B",
                            isCorrect: task.userAnswer != nil ? (task.correctOption == "B") : nil,
                            isRevealed: task.userAnswer != nil,
                            action: { viewModel.selectedReferenceOption = "B" }
                        )

                        ReferenceOptionView(
                            label: "C",
                            text: task.optionC ?? "",
                            isSelected: viewModel.selectedReferenceOption == "C",
                            isCorrect: task.userAnswer != nil ? (task.correctOption == "C") : nil,
                            isRevealed: task.userAnswer != nil,
                            action: { viewModel.selectedReferenceOption = "C" }
                        )
                    }
                }

                // Feedback
                if let task = viewModel.referenceTask,
                   let userAnswer = task.userAnswer {
                    AnswerFeedbackView(
                        isCorrect: task.isCorrect ?? false,
                        explanation: task.explanation ?? "",
                        vietnameseExplanation: task.vietnameseExplanation ?? ""
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 100)
        }
        .onChange(of: viewModel.selectedReferenceOption) { _, newValue in
            if newValue != nil {
                viewModel.ctaButtonTapped()
            }
        }
    }
}

// MARK: - Comprehension Station View

private struct ReadingComprehensionStationView: View {
    @Bindable var viewModel: ReadingDrillViewModel

    @State private var cardOffset: CGSize = .zero
    @State private var isDragging = false

    private let swipeThreshold: CGFloat = 100

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Question Banner
                if viewModel.currentComprehensionTask != nil {
                    QuestionBannerView(
                        question: "reading.trueOrFalse".localized(),
                        stationNumber: 4,
                        stationName: "reading.comprehension".localized()
                    )
                }

                // Method explanation
                ReadingMethodCard(
                    title: "reading.comprehension".localized(),
                    subtitle: "reading.compDesc".localized(),
                    content: """
                    **Cách làm:**
                    1. Đọc statement cần đánh giá
                    2. So sánh với nội dung văn bản
                    3. Vuốt phải = TRUE (đúng), trái = FALSE (sai)

                    **Ba loại đáp án:**
                    • **TRUE:** Statement hoàn toàn khớp với văn bản
                    • **FALSE:** Statement sai hoặc ngược lại với văn bản
                    • **NOT GIVEN:** Văn bản không đề cập
                    """,
                    example: "Ví dụ: Văn bản nói '10^34 joules' → Statement 'hơn 1 năm' = TRUE"
                )

                // Statement Card
                if let task = viewModel.currentComprehensionTask,
                   let paragraph = viewModel.currentComprehensionParagraph {

                    SwipeableCardView(
                        statement: task.statement ?? "",
                        paragraphBody: paragraph.body,
                        isCorrect: task.userVerdict != nil ? (task.correctVerdict == task.userVerdict) : nil,
                        isRevealed: task.userVerdict != nil,
                        swipeThreshold: swipeThreshold,
                        cardOffset: $cardOffset,
                        isDragging: $isDragging,
                        onSwipe: { direction in
                            let verdict: String
                            switch direction {
                            case .right: verdict = "true"
                            case .left: verdict = "false"
                            case .up: verdict = "not_given"
                            }
                            viewModel.submitComprehensionAnswer(verdict)
                        }
                    )
                }

                // Progress
                if !viewModel.comprehensionTasks.isEmpty {
                    HStack {
                        Text("reading.progress".localized() + " \(viewModel.currentComprehensionIndex + 1)/\(viewModel.comprehensionTasks.count)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)

                        Spacer()
                    }
                }

                // Instructions
                HStack(spacing: 20) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.left")
                            .foregroundColor(Color.App.grammar)
                        Text("reading.false".localized())
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)
                    }

                    Spacer()

                    HStack(spacing: 8) {
                        Text("reading.true".localized())
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)
                        Image(systemName: "arrow.right")
                            .foregroundColor(Color.App.listening)
                    }
                }
                .padding(.horizontal, 40)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 100)
        }
    }
}
