import SwiftUI
import Foundation

// MARK: - Station 2: Skimming View

struct Station2_SkimmingView: View {
    @Bindable var viewModel: ReadingViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Question Banner
            if let task = viewModel.currentSkimmingTask {
                QuestionBannerView(
                    question: "reading.chooseHeading".localized(),
                    stationNumber: 2,
                    stationName: "reading.skimming".localized()
                )
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }

            ScrollView {
                VStack(spacing: 20) {
                    // Skimming Method Explanation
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

                        **Mẹo:** Heading thường ngắn gọn, súc tích, từ 2-5 từ!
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
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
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
                        .padding(.horizontal, 20)
                    }

                    // Heading options (drag & drop style)
                    if let task = viewModel.currentSkimmingTask {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("reading.heading".localized())
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color.App.textSecondary)
                                .tracking(1)

                            LazyVGrid(columns: columns, spacing: 12) {
                                // Correct heading
                                HeadingOptionView(
                                    heading: task.correctHeading ?? "",
                                    isSelected: false,
                                    isCorrect: nil,
                                    action: { viewModel.submitSkimmingAnswer(task.correctHeading ?? "") }
                                )

                                // Distractor headings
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
                        .padding(.horizontal, 20)
                    }

                    // Progress indicator
                    if !viewModel.skimmingTasks.isEmpty {
                        HStack {
                            Text("reading.progress".localized() + " \(viewModel.currentSkimmingIndex + 1)/\(viewModel.skimmingTasks.count)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.App.textSecondary)

                            Spacer()

                            Button("reading.continueBtn".localized()) {
                                viewModel.nextStation()
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color.App.reading)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .background(Color.App.background.ignoresSafeArea())
        .onAppear { ScreenLogger.log("Station2_SkimmingView") }
    }
}

// MARK: - Heading Option View

struct HeadingOptionView: View {
    let heading: String
    let isSelected: Bool
    let isCorrect: Bool?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: "text.alignleft")
                    .font(.system(size: 20))
                    .foregroundColor(headingColor)

                Text(heading)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(headingColor)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .padding(.horizontal, 12)
            .background(backgroundColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: isSelected ? 2 : 0)
            )
        }
        .disabled(isCorrect != nil)
    }

    private var headingColor: Color {
        if let correct = isCorrect {
            return correct ? Color.App.listening : Color.App.grammar
        }
        return Color.App.textPrimary
    }

    private var backgroundColor: Color {
        if let correct = isCorrect {
            return correct ? Color.App.listening.opacity(0.1) : Color.App.grammar.opacity(0.1)
        }
        return Color.App.surface
    }

    private var borderColor: Color {
        if let correct = isCorrect {
            return correct ? Color.App.listening : Color.App.grammar
        }
        return Color.App.reading
    }
}
