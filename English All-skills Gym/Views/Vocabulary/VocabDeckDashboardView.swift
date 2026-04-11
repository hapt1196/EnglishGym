import SwiftUI
import SwiftData

struct VocabDeckDashboardView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \FlashcardState.lastReviewDate, order: .reverse)
    private var allFlashcardStates: [FlashcardState]

    @Query private var userProfile: [UserProfile]

    /// Drives NavigationLink to practice view
    @State private var navigateToPractice = false
    @State private var navigateToMeaningReview = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.Surface.base.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Spacing.lg) {
                        totalRetentionCard
                        dueTodayCard
                        recentlyLearnedSection
                        quickActionsSection
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, 56 + Spacing.md)
                    .padding(.bottom, 100)
                }

                // Fixed NavBar at top
                VStack(spacing: 0) {
                    VocabNavBar(
                        title: LocalizationManager.shared.t("vocab.title"),
                        showSettings: true,
                        onSettings: {}
                    )
                    Spacer()
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $navigateToPractice) {
                if let lesson = JSONLoader.shared.getLessons(for: "vocab").first {
                    VocabularyPracticeView(lesson: lesson, modelContext: modelContext)
                }
            }
            .navigationDestination(isPresented: $navigateToMeaningReview) {
                if let lesson = JSONLoader.shared.getLessons(for: "vocab").first {
                    MeaningReviewView(lesson: lesson, modelContext: modelContext)
                }
            }
        }
        .onAppear { ScreenLogger.log("VocabDeckDashboardView") }
    }

    // MARK: - Total Retention Card

    private var totalRetentionCard: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text(LocalizationManager.shared.t("vocab.totalRetention"))
                .font(.titleLG)
                .foregroundColor(Color.App.textPrimary)

            Text("\(totalWordCount.formatted()) \(LocalizationManager.shared.t("vocab.words"))")
                .font(.displayMD)
                .foregroundColor(Color.App.textPrimary)

            // Stacked bar chart
            HStack(spacing: 0) {
                ForEach(statusChunks, id: \.color) { chunk in
                    Rectangle()
                        .fill(chunk.color)
                        .frame(width: chunk.width)
                }
            }
            .frame(height: 40)
            .cornerRadius(20)

            // Legend
            HStack(spacing: Spacing.md) {
                legendDot(color: Color.App.flashcardNew, label: LocalizationManager.shared.t("dashboard.new"))
                legendDot(color: Color.App.flashcardLearning, label: LocalizationManager.shared.t("dashboard.learning"))
                legendDot(color: Color.App.flashcardYoung, label: LocalizationManager.shared.t("dashboard.young"))
                legendDot(color: Color.App.flashcardMature, label: LocalizationManager.shared.t("dashboard.mature"))
                legendDot(color: Color.App.flashcardMastered, label: LocalizationManager.shared.t("dashboard.mastered"))
            }
        }
        .padding(Spacing.lg)
        .background(Color.Surface.card)
        .cornerRadius(CornerRadius.xl)
        .shadow(
            color: AppShadow.card.color,
            radius: AppShadow.card.radius,
            x: AppShadow.card.x,
            y: AppShadow.card.y
        )
    }

    private var statusChunks: [(color: Color, width: CGFloat)] {
        let total = CGFloat(totalWordCount)
        guard total > 0 else { return [] }
        return [
            (Color.App.flashcardNew,      totalWidth * CGFloat(newCount) / total),
            (Color.App.flashcardLearning,  totalWidth * CGFloat(learningCount) / total),
            (Color.App.flashcardYoung,     totalWidth * CGFloat(youngCount) / total),
            (Color.App.flashcardMature,    totalWidth * CGFloat(matureCount) / total),
            (Color.App.flashcardMastered,  totalWidth * CGFloat(masteredCount) / total),
        ]
    }

    private var totalWidth: CGFloat {
        UIScreen.main.bounds.width - (Spacing.lg * 4)
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
            Text(label)
                .font(.labelSM)
                .foregroundColor(Color.App.textSecondary)
        }
    }

    // MARK: - Due Today Card

    private var dueTodayCard: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text(LocalizationManager.shared.t("vocab.actionRequired"))
                    .font(.labelSM)
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(CornerRadius.full)

                Text("\(dueCount) \(LocalizationManager.shared.t("vocab.wordsDue"))")
                    .font(.displayMD)
                    .foregroundColor(.white)

                Text(LocalizationManager.shared.t("vocab.keepStreak"))
                    .font(.bodyMD)
                    .foregroundColor(.white.opacity(0.8))

                Button {
                    navigateToPractice = true
                } label: {
                    Text(LocalizationManager.shared.t("vocab.startReview"))
                        .font(.labelLG)
                        .foregroundColor(Color.App.speaking)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.sm)
                        .background(Color.white)
                        .cornerRadius(CornerRadius.lg)
                }
                .buttonStyle(.plain)

                Button {
                    navigateToMeaningReview = true
                } label: {
                    Text(LocalizationManager.shared.t("vocab.viewMeaning"))
                        .font(.labelLG)
                        .foregroundColor(Color.App.listening)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.sm)
                        .background(Color.white)
                        .cornerRadius(CornerRadius.lg)
                }
                .buttonStyle(.plain)
            }
            .padding(Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)

            // Decorative circles
            Circle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 120, height: 120)
                .offset(x: 60, y: -60)
            Circle()
                .fill(Color.App.listening.opacity(0.15))
                .frame(width: 80, height: 80)
                .offset(x: 40, y: 80)
        }
        .background(Color.App.speaking)
        .cornerRadius(CornerRadius.xl)
        .shadow(
            color: Color.App.speaking.opacity(0.3),
            radius: 16,
            x: 0,
            y: 8
        )
    }

    // MARK: - Recently Learned

    private var recentlyLearnedSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text(LocalizationManager.shared.t("vocab.recentlyLearned"))
                .font(.titleLG)
                .foregroundColor(Color.App.textPrimary)

            ForEach(recentWordSamples, id: \.word) { item in
                recentlyLearnedCard(for: item)
            }
        }
    }

    private var recentWordSamples: [VocabularyItem] {
        [
            VocabularyItem(
                word: "Effervescent",
                ipa: "/ˌefərˈvesənt/",
                meaning: "Bubbling, vivacious, enthusiastic",
                exampleSentence: nil,
                partOfSpeech: "Adjective",
                wordRoot: "ef-"
            ),
            VocabularyItem(
                word: "Labyrinthine",
                ipa: "/ˌlæbəˈrɪnθaɪn/",
                meaning: "Intricate and confusing; like a maze",
                exampleSentence: nil,
                partOfSpeech: "Adjective",
                wordRoot: "labyrinth"
            ),
            VocabularyItem(
                word: "Ephemeral",
                ipa: "/ɪˈfemərəl/",
                meaning: "Lasting for a very short time",
                exampleSentence: nil,
                partOfSpeech: "Adjective",
                wordRoot: "ephemeros"
            ),
        ]
    }

    private func recentlyLearnedCard(for item: VocabularyItem) -> some View {
        let state = allFlashcardStates.first { $0.wordId == item.word }
        let status = state?.status ?? "new"
        let statusColor: Color
        let statusLabel: String
        switch status {
        case "mastered":  statusColor = Color.App.flashcardMastered; statusLabel = LocalizationManager.shared.t("dashboard.mastered")
        case "mature":    statusColor = Color.App.flashcardMature; statusLabel = LocalizationManager.shared.t("dashboard.mature")
        case "young":     statusColor = Color.App.flashcardYoung; statusLabel = LocalizationManager.shared.t("dashboard.young")
        case "learning":  statusColor = Color.App.flashcardLearning; statusLabel = LocalizationManager.shared.t("dashboard.learning")
        default:          statusColor = Color.App.flashcardNew; statusLabel = LocalizationManager.shared.t("dashboard.new")
        }

        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(item.word)
                    .font(.titleMD)
                    .foregroundColor(Color.App.textPrimary)
                Spacer()
                Text(statusLabel)
                    .font(.labelSM)
                    .foregroundColor(statusColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.10))
                    .cornerRadius(CornerRadius.sm)
            }

            Text(item.meaning)
                .font(.bodySM)
                .foregroundColor(Color.App.textSecondary)
                .italic()

            if let nextReview = state?.nextReviewDate {
                HStack {
                    Text(LocalizationManager.shared.t("vocab.due"))
                        .font(.labelSM)
                        .foregroundColor(Color.App.textSecondary)
                    Spacer()
                    Text(nextReview.formatted(.relative(presentation: .named)))
                        .font(.labelSM)
                        .foregroundColor(Color.App.textPrimary)
                }
                .padding(.top, 4)
            }
        }
        .padding(Spacing.md)
        .background(Color.Surface.card)
        .cornerRadius(CornerRadius.xl)
        .shadow(
            color: AppShadow.small.color,
            radius: AppShadow.small.radius,
            x: AppShadow.small.x,
            y: AppShadow.small.y
        )
    }

    // MARK: - Quick Actions

    private var quickActionsSection: some View {
        HStack(spacing: Spacing.md) {
            // Import Words
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: CornerRadius.lg)
                        .fill(Color.App.listening.opacity(0.10))
                        .frame(width: 48, height: 48)

                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color.App.listening)
                }

                Text(LocalizationManager.shared.t("vocab.importWords"))
                    .font(.titleMD)
                    .foregroundColor(Color.App.textPrimary)

                Text(LocalizationManager.shared.t("vocab.importSubtitle"))
                    .font(.bodySM)
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.Surface.card)
            .cornerRadius(CornerRadius.xl)
            .shadow(
                color: AppShadow.small.color,
                radius: AppShadow.small.radius,
                x: AppShadow.small.x,
                y: AppShadow.small.y
            )

            // Smart Reading
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: CornerRadius.lg)
                        .fill(Color.Surface.containerHigh)
                        .frame(width: 48, height: 48)

                    Image(systemName: "books.vertical.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color.App.textSecondary)
                }

                Text(LocalizationManager.shared.t("vocab.smartReading"))
                    .font(.titleMD)
                    .foregroundColor(Color.App.textSecondary)

                Text(LocalizationManager.shared.t("vocab.comingSoon"))
                    .font(.bodySM)
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.Surface.card)
            .cornerRadius(CornerRadius.xl)
            .overlay {
                RoundedRectangle(cornerRadius: CornerRadius.xl)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [6]))
                    .foregroundColor(Color.App.outlineVariant)
            }
        }
    }

    // MARK: - Computed Stats

    private var totalWordCount: Int { allFlashcardStates.count }
    private var newCount: Int      { allFlashcardStates.filter { $0.status == "new" }.count }
    private var learningCount: Int { allFlashcardStates.filter { $0.status == "learning" }.count }
    private var youngCount: Int    { allFlashcardStates.filter { $0.status == "young" }.count }
    private var matureCount: Int   { allFlashcardStates.filter { $0.status == "mature" }.count }
    private var masteredCount: Int { allFlashcardStates.filter { $0.status == "mastered" }.count }
    private var dueCount: Int {
        let now = Date()
        return allFlashcardStates.filter { $0.nextReviewDate <= now && $0.status != "mastered" }.count
    }
}
