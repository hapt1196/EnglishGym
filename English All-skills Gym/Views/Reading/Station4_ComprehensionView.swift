import SwiftUI

// MARK: - Station 4: Comprehension View

struct Station4_ComprehensionView: View {
    @ObservedObject var viewModel: ReadingViewModel

    @State private var cardOffset: CGSize = .zero
    @State private var isDragging = false

    private let swipeThreshold: CGFloat = 100

    var body: some View {
        VStack(spacing: 0) {
            // Question Banner
            if let task = viewModel.currentComprehensionTask {
                QuestionBannerView(
                    question: "Đúng hay Sai?",
                    stationNumber: 4,
                    stationName: "Comprehension"
                )
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }

            ScrollView {
                VStack(spacing: 24) {
                    // Comprehension Method Explanation
                    ReadingMethodCard(
                        title: "📌 Comprehension là gì?",
                        subtitle: "Đánh giá statement đúng/sai dựa trên văn bản",
                        content: """
                        **Cách làm:**
                        1. Đọc statement cần đánh giá
                        2. So sánh với nội dung văn bản
                        3. Vuốt phải = TRUE (đúng), trái = FALSE (sai)

                        **Ba loại đáp án:**
                        • **TRUE:** Statement hoàn toàn khớp với văn bản
                        • **FALSE:** Statement sai hoặc ngược lại với văn bản
                        • **NOT GIVEN:** Văn bản không đề cập → không thể xác nhận

                        **Mẹo:** Nếu chỉ cần suy luận mà không có căn cứ = NOT GIVEN!
                        """,
                        example: "Ví dụ: Văn bản nói '10^34 joules' → Statement 'hơn 1 năm' = TRUE"
                    )

                    // Statement Card (Swipeable)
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
                                let verdict = direction == .right ? "true" : (direction == .left ? "false" : "not_given")
                                viewModel.submitComprehensionAnswer(verdict)
                            }
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                    }

                    // Progress
                    if !viewModel.comprehensionTasks.isEmpty {
                        HStack {
                            Text("Tiến độ: \(viewModel.currentComprehensionIndex + 1)/\(viewModel.comprehensionTasks.count)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.App.textSecondary)

                            Spacer()

                            Button("Kết thúc") {
                                viewModel.nextStation()
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color.App.reading)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    }

                    // Instructions
                    HStack(spacing: 20) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.left")
                                .foregroundColor(Color.App.grammar)
                            Text("Sai")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.App.textSecondary)
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            Text("Đúng")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.App.textSecondary)
                            Image(systemName: "arrow.right")
                                .foregroundColor(Color.App.listening)
                        }
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 20)
                }
                .padding(.bottom, 100)
            }
        }
        .background(Color.App.background.ignoresSafeArea())
    }
}

// MARK: - Swipeable Card View

struct SwipeableCardView: View {
    let statement: String
    let paragraphBody: String
    let isCorrect: Bool?
    let isRevealed: Bool
    let swipeThreshold: CGFloat
    @Binding var cardOffset: CGSize
    @Binding var isDragging: Bool
    let onSwipe: (SwipeDirection) -> Void

    enum SwipeDirection {
        case left, right, up
    }

    var body: some View {
        VStack(spacing: 20) {
            // Statement
            VStack(alignment: .leading, spacing: 12) {
                Text("STATEMENT")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .tracking(1)

                Text(statement)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color.App.textPrimary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(Color.App.surface)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
            .offset(cardOffset)
            .rotationEffect(.degrees(Double(cardOffset.width / 20)))
            .gesture(
                DragGesture()
                    .onChanged { value in
                        guard !isRevealed else { return }
                        isDragging = true
                        cardOffset = value.translation
                    }
                    .onEnded { value in
                        guard !isRevealed else { return }
                        isDragging = false

                        let horizontalAmount = value.translation.width
                        let verticalAmount = value.translation.height

                        if horizontalAmount > swipeThreshold {
                            onSwipe(.right)
                            cardOffset = .zero
                        } else if horizontalAmount < -swipeThreshold {
                            onSwipe(.left)
                            cardOffset = .zero
                        } else if verticalAmount < -swipeThreshold {
                            onSwipe(.up)
                            cardOffset = .zero
                        } else {
                            cardOffset = .zero
                        }
                    }
            )

            // Related paragraph
            VStack(alignment: .leading, spacing: 8) {
                Text("DỰA TRÊN ĐOẠN VĂN")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .tracking(1)

                Text(paragraphBody)
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.textSecondary)
                    .lineLimit(4)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.App.background)
            .cornerRadius(12)

            // Feedback after swipe
            if isRevealed, let correct = isCorrect {
                AnswerFeedbackView(
                    isCorrect: correct,
                    explanation: "Statement is \(correct ? "TRUE" : "FALSE") based on the text",
                    vietnameseExplanation: correct ? "Phát biểu ĐÚNG dựa trên văn bản" : "Phát biểu SAI dựa trên văn bản"
                )
            }
        }
    }
}
