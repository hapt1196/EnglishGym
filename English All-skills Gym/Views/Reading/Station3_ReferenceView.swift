import SwiftUI
import Foundation

// MARK: - Station 3: Reference View

struct Station3_ReferenceView: View {
    @Bindable var viewModel: ReadingViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Question Banner
            if let task = viewModel.referenceTask {
                QuestionBannerView(
                    question: "\"\(task.highlightedPronoun ?? "")\" \(LocalizationManager.shared.t("reading.refQuestion"))",
                    stationNumber: 3,
                    stationName: "reading.reference".localized()
                )
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }

            ScrollView {
                VStack(spacing: 20) {
                    // Reference Method Explanation
                    ReadingMethodCard(
                        title: "reading.reference".localized(),
                        subtitle: "reading.refDesc".localized(),
                        content: """
                        **Cách làm:**
                        1. Xác định đại từ/ngữ in đậm (they, it, this, these...)
                        2. Đọc câu chứa đại từ đó
                        3. Quay lại câu trước đó tìm danh từ cùng số ít/nhiều
                        4. Kiểm tra ngữ cảnh phù hợp

                        **Quy tắc quan trọng:**
                        • Đại từ thường thay thế danh từ gần nhất phía trước
                        • Số ít (it/he/she/this) → danh từ số ít
                        • Số nhiều (they/these/those) → danh từ số nhiều
                        """,
                        example: "Ví dụ: 'They' thường thay thế danh từ số nhiều đã nhắc đến trước đó"
                    )

                    // Paragraph with highlighted pronoun
                    if let paragraph = viewModel.referenceParagraph {
                        HighlightedParagraphView(
                            paragraphBody: paragraph.body,
                            highlightedText: viewModel.referenceTask?.highlightedPronoun ?? ""
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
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
                                action: { viewModel.submitReferenceAnswer("A") }
                            )

                            ReferenceOptionView(
                                label: "B",
                                text: task.optionB ?? "",
                                isSelected: viewModel.selectedReferenceOption == "B",
                                isCorrect: task.userAnswer != nil ? (task.correctOption == "B") : nil,
                                isRevealed: task.userAnswer != nil,
                                action: { viewModel.submitReferenceAnswer("B") }
                            )

                            ReferenceOptionView(
                                label: "C",
                                text: task.optionC ?? "",
                                isSelected: viewModel.selectedReferenceOption == "C",
                                isCorrect: task.userAnswer != nil ? (task.correctOption == "C") : nil,
                                isRevealed: task.userAnswer != nil,
                                action: { viewModel.submitReferenceAnswer("C") }
                            )
                        }
                        .padding(.horizontal, 20)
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

                    // Next button
                    if viewModel.selectedReferenceOption != nil {
                        Button(action: { viewModel.nextStation() }) {
                            Text("reading.continueBtn".localized())
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color.App.reading)
                                .cornerRadius(16)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .background(Color.App.background.ignoresSafeArea())
        .onAppear { ScreenLogger.log("Station3_ReferenceView") }
    }
}

// MARK: - Highlighted Paragraph View

struct HighlightedParagraphView: View {
    let paragraphBody: String
    let highlightedText: String

    private var attributedText: AttributedString {
        var result = AttributedString(paragraphBody)

        // Find and highlight the highlighted text
        if let range = paragraphBody.range(of: highlightedText) {
            let startIndex = result.index(result.startIndex, offsetByCharacters: paragraphBody.distance(from: paragraphBody.startIndex, to: range.lowerBound))
            let endIndex = result.index(result.startIndex, offsetByCharacters: paragraphBody.distance(from: paragraphBody.startIndex, to: range.upperBound))

            result[startIndex..<endIndex].backgroundColor = .yellow
            result[startIndex..<endIndex].font = .body.bold()
        }

        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("reading.paragraph".localized())
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
                .tracking(1)

            Text(attributedText)
                .font(.system(size: 15))
                .foregroundColor(Color.App.textPrimary)
                .lineSpacing(6)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.App.surface)
                .cornerRadius(12)
        }
    }
}

// MARK: - Reference Option View

struct ReferenceOptionView: View {
    let label: String
    let text: String
    let isSelected: Bool
    let isCorrect: Bool?
    let isRevealed: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Label circle
                ZStack {
                    Circle()
                        .fill(labelBackgroundColor)
                        .frame(width: 36, height: 36)

                    Text(label)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(labelTextColor)
                }

                Text(text)
                    .font(.system(size: 15))
                    .foregroundColor(textColor)
                    .multilineTextAlignment(.leading)

                Spacer()

                // Result icon
                if isRevealed, let correct = isCorrect {
                    Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(correct ? Color.App.listening : Color.App.grammar)
                }
            }
            .padding(16)
            .background(backgroundColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: isSelected ? 2 : 0)
            )
        }
        .disabled(isRevealed)
    }

    private var labelBackgroundColor: Color {
        if isRevealed, let correct = isCorrect {
            return correct ? Color.App.listening : Color.App.grammar
        }
        return isSelected ? Color.App.reading : Color.App.background
    }

    private var labelTextColor: Color {
        if isRevealed || isSelected {
            return .white
        }
        return Color.App.textPrimary
    }

    private var textColor: Color {
        if isRevealed, let correct = isCorrect {
            return correct ? Color.App.textPrimary : Color.App.textSecondary
        }
        return Color.App.textPrimary
    }

    private var backgroundColor: Color {
        if isRevealed, let correct = isCorrect {
            return correct ? Color.App.listening.opacity(0.1) : Color.App.grammar.opacity(0.1)
        }
        return Color.App.surface
    }

    private var borderColor: Color {
        if isRevealed, let correct = isCorrect {
            return correct ? Color.App.listening : Color.App.grammar
        }
        return isSelected ? Color.App.reading : Color.clear
    }
}
