import SwiftUI
import SwiftData
import Foundation

// MARK: - Station 1: Scanning View

struct Station1_ScanningView: View {
    @Bindable var viewModel: ReadingViewModel
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        VStack(spacing: 0) {
            // Question Banner
            if let task = viewModel.scanningTask {
                QuestionBannerView(
                    question: task.questionText ?? "",
                    stationNumber: 1,
                    stationName: "reading.scanning".localized()
                )
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }

            // Paragraph with tappable text
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Scanning Method Explanation
                    ReadingMethodCard(
                        title: "reading.scanning".localized(),
                        subtitle: "reading.scanDesc".localized(),
                        content: """
                        **Cách làm:**
                        1. Đọc câu hỏi trước
                        2. Xác định từ khóa cần tìm (số, tên, ngày tháng...)
                        3. Di chuyển mắt nhanh qua văn bản để tìm
                        4. Tap/chọn đáp án khi tìm thấy

                        **Mẹo:** Những từ như số, ngày tháng, tên riêng thường là đáp án!
                        """,
                        example: "Ví dụ: Câu hỏi hỏi 'năm nào?' → Tìm các con số: 1935, 1988, 2022..."
                    )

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
                                .foregroundColor(Color.App.speaking)
                            Text("reading.selected".localized() + " \"\(selectedText)\"")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.App.textPrimary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.App.speaking.opacity(0.1))
                        .cornerRadius(10)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }

            Spacer()

            // Bottom action area
            VStack(spacing: 12) {
                // Answer feedback
                if viewModel.isScanningAnswerRevealed,
                   let task = viewModel.scanningTask {
                    AnswerFeedbackView(
                        isCorrect: task.isCorrect ?? false,
                        explanation: task.explanation ?? "",
                        vietnameseExplanation: task.vietnameseExplanation ?? ""
                    )
                }

                // Check/Next button
                Button(action: {
                    if viewModel.isScanningAnswerRevealed {
                        viewModel.nextStation()
                    } else {
                        viewModel.checkScanningAnswer()
                    }
                }) {
                    Text(viewModel.isScanningAnswerRevealed ? "reading.continueBtn".localized() : "reading.check".localized())
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(viewModel.selectedRange != nil ? Color.App.speaking : Color.App.textSecondary)
                        .cornerRadius(16)
                }
                .disabled(viewModel.selectedRange == nil && !viewModel.isScanningAnswerRevealed)
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .background(Color.App.background.ignoresSafeArea())
        .onAppear { ScreenLogger.log("Station1_ScanningView") }
    }
}

// MARK: - Question Banner View

struct QuestionBannerView: View {
    let question: String
    let stationNumber: Int
    let stationName: String

    var body: some View {
        HStack(spacing: 12) {
            // Station indicator
            ZStack {
                Circle()
                    .fill(Color.App.reading.opacity(0.15))
                    .frame(width: 40, height: 40)

                Text("\(stationNumber)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.App.reading)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(stationName.uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .tracking(1)

                Text(question)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color.App.textPrimary)
                    .lineLimit(3)
            }

            Spacer()
        }
        .padding(16)
        .background(Color.App.surface)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
}

// MARK: - Reading Method Explanation Card

struct ReadingMethodCard: View {
    let title: String
    let subtitle: String
    let content: String
    let example: String

    @State private var isExpanded = true

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            Button(action: { isExpanded.toggle() }) {
                HStack(spacing: 12) {
                    Image(systemName: "lightbulb.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Color.App.reading)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)

                        Text(subtitle)
                            .font(.system(size: 13))
                            .foregroundColor(Color.App.textSecondary)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color.App.textSecondary)
                }
            }

            if isExpanded {
                Divider()

                Text(content)
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.textPrimary)
                    .lineSpacing(4)

                // Example
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color.App.vocabulary)

                    Text(example)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color.App.vocabulary)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.App.vocabulary.opacity(0.1))
                .cornerRadius(10)
            }
        }
        .padding(16)
        .background(Color.App.surface)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Answer Feedback View

struct AnswerFeedbackView: View {
    let isCorrect: Bool
    let explanation: String
    let vietnameseExplanation: String

    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(isCorrect ? Color.App.listening : Color.App.grammar)

                Text(isCorrect ? "reading.accurate".localized() : "reading.notRight".localized())
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(isCorrect ? Color.App.listening : Color.App.grammar)

                Spacer()

                Button(action: { isExpanded.toggle() }) {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color.App.textSecondary)
                }
            }

            // Explanation
            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    Text(explanation)
                        .font(.system(size: 14))
                        .foregroundColor(Color.App.textPrimary)

                    Text(vietnameseExplanation)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.App.background)
                .cornerRadius(10)
            }
        }
        .padding(16)
        .background(isCorrect ? Color.App.listening.opacity(0.1) : Color.App.grammar.opacity(0.1))
        .cornerRadius(16)
        .padding(.horizontal, 20)
    }
}
