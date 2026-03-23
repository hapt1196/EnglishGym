import SwiftUI
import SwiftData

struct VocabDeckDashboardView: View {
    let lesson: Lesson
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var flashcardStates: [FlashcardState]

    init(lesson: Lesson) {
        self.lesson = lesson
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.App.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Nav Bar
                VocabNavBar(
                    title: "Vocabulary",
                    showBackButton: true,
                    onBack: { dismiss() }
                )

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {

                        // Title Area
                        VStack(alignment: .leading, spacing: 4) {
                            Text("BỘ TỪ VỰNG")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color.App.vocabulary)
                                .textCase(.uppercase)

                            Text("TOP 3000 WORDS") // Mock generic deck
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(Color.App.textPrimary)
                        }

                        // Performance Card
                        WorkoutPerformanceCard(lesson: lesson, states: flashcardStates)

                        // Inventory Preview
                        VocabularyInventoryPreview(lesson: lesson)

                        // Spacer to ensure scroll doesn't hide behind bottom button
                        Spacer().frame(height: 120)
                    }
                    .padding(.horizontal, 20)
                }
            }

            // Start Button + subtitle
            let dueReviewCount = 38
            let newlyAddedCount = UserDefaults.standard.integer(forKey: "newWordsIntake") == 0 ? 20 : UserDefaults.standard.integer(forKey: "newWordsIntake")
            let dueCount = dueReviewCount + newlyAddedCount

            VStack(spacing: Spacing.xs) {
                NavigationLink(destination: VocabularyPracticeView(lesson: lesson, modelContext: modelContext)) {
                    VocabPrimaryButton(
                        title: "Bắt đầu Ôn tập",
                        icon: "play.circle.fill",
                        action: {}  // action unused when wrapped in NavigationLink
                    )
                }
                .buttonStyle(.plain)

                Text(dueCount == 0 ? "Tất cả từ đã thuộc!" : "\(dueCount) từ cần học hôm nay")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
                    .opacity(0.8)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, 30)
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Components

struct WorkoutPerformanceCard: View {
    let lesson: Lesson
    let states: [FlashcardState]

    var totalWords: Int { lesson.content.vocabulary?.count ?? 0 }
    var masteredCount: Int { states.filter { $0.status == "mastered" }.count }
    var learningCount: Int { states.filter { $0.status == "learning" }.count }
    var newCount: Int { totalWords - (masteredCount + learningCount) }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Đã thuộc")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.App.textSecondary)

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(masteredCount)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Color.App.vocabulary)
                        Text("/ \(totalWords) từ")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.App.textSecondary)
                    }
                }

                Spacer()

                // Progress Ring
                ZStack {
                    Circle()
                        .stroke(Color.Surface.containerHigh, lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: totalWords > 0 ? CGFloat(masteredCount) / CGFloat(totalWords) : 0)
                        .stroke(Color.App.vocabulary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))

                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 20))
                        .foregroundColor(masteredCount > 0 ? Color.App.vocabulary : Color.black.opacity(0.1))
                }
                .frame(width: 64, height: 64)
            }

            // State Breakdown
            VStack(alignment: .leading, spacing: 12) {
                Text("TIẾN ĐỘ TỪ VỰNG")
                    .font(.labelSM)
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)

                HStack(spacing: 12) {
                    StateMetric(title: "Từ mới", count: newCount, color: Color.App.textSecondary)
                    StateMetric(title: "Đang học", count: learningCount, color: Color.App.accentBlue)
                    StateMetric(title: "Đã thuộc", count: masteredCount, color: Color.App.vocabulary)
                }
            }
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(CornerRadius.xl)
        .shadow(
            color: AppShadow.card.color,
            radius: AppShadow.card.radius,
            x: AppShadow.card.x,
            y: AppShadow.card.y
        )
    }
}

struct StateMetric: View {
    let title: String
    let count: Int
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)

            Text("\(count)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.Surface.containerLow)
        .cornerRadius(12)
    }
}

struct VocabularyInventoryPreview: View {
    let lesson: Lesson
    private let previewLimit = 20

    var previewWords: [VocabularyItem] {
        Array((lesson.content.vocabulary ?? []).prefix(previewLimit))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Danh sách từ vựng")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                Spacer()
                NavigationLink(destination: VocabWordListView(lesson: lesson)) {
                    Text("Xem tất cả")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.App.vocabulary)
                }
            }

            if previewWords.isEmpty {
                Text("Chưa có từ vựng nào")
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: Spacing.sm) {
                    ForEach(Array(previewWords.enumerated()), id: \.offset) { _, word in
                        WordRowItem(word: word)
                    }
                }
                .background(Color.Surface.card)
                .cornerRadius(CornerRadius.lg)
                .shadow(
                    color: AppShadow.small.color,
                    radius: AppShadow.small.radius,
                    x: AppShadow.small.x,
                    y: AppShadow.small.y
                )

                // See all button if there are more words
                if (lesson.content.vocabulary?.count ?? 0) > previewLimit {
                    NavigationLink(destination: VocabWordListView(lesson: lesson)) {
                        Text("Xem tất cả \(lesson.content.vocabulary?.count ?? 0) từ")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color.App.vocabulary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.Surface.card)
                            .cornerRadius(CornerRadius.lg)
                    }
                }
            }
        }
    }
}

struct WordRowItem: View {
    let word: VocabularyItem

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(word.word)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)

                HStack(spacing: 6) {
                    Text(word.ipa)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color.App.textSecondary)

                    Circle()
                        .fill(Color.App.textSecondary.opacity(0.4))
                        .frame(width: 3, height: 3)

                    Text(word.meaning)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                        .lineLimit(1)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
