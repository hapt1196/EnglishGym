import SwiftUI
import SwiftData

struct VocabModuleWrapper: View {
    @Environment(\.modelContext) private var modelContext
    @State private var activeTab: VocabTabBar.Tab = .learn

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.Surface.base.ignoresSafeArea()

            TabContent(for: activeTab)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .leading)
                ))
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: activeTab)

            VocabTabBar(activeTab: activeTab, onTabSelect: { tab in
                withAnimation { activeTab = tab }
            })
        }
        .ignoresSafeArea(.keyboard)
        .onAppear { ScreenLogger.log("VocabModuleWrapper") }
    }

    @ViewBuilder
    private func TabContent(for tab: VocabTabBar.Tab) -> some View {
        switch tab {
        case .learn:
            VocabDeckDashboardView()
        case .review:
            VocabReviewView()
        case .stats:
            VocabStatsView()
        case .profile:
            VocabProfileView()
        }
    }
}

// MARK: - Review Tab

struct VocabReviewView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var flashcardStates: [FlashcardState]

    private var dueWords: [FlashcardState] {
        let now = Date()
        return flashcardStates
            .filter { $0.nextReviewDate <= now && $0.status != "mastered" }
            .sorted { $0.nextReviewDate < $1.nextReviewDate }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.Surface.base.ignoresSafeArea()

            VStack(spacing: 0) {
                VocabNavBar(
                    title: LocalizationManager.shared.t("vocab.review"),
                    showSettings: true,
                    onSettings: {}
                )

                if dueWords.isEmpty {
                    Spacer()
                    emptyState
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: Spacing.md) {
                            Text("\(dueWords.count) \(LocalizationManager.shared.t("vocab.wordsDue"))")
                                .font(.headlineMD)
                                .foregroundColor(Color.App.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            ForEach(dueWords.prefix(20), id: \.wordId) { state in
                                reviewRow(state: state)
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.lg)
                        .padding(.bottom, 100)
                    }
                }
            }
        }
        .onAppear { ScreenLogger.log("VocabReviewView") }
    }

    private var emptyState: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(Color.App.listening)

            Text(LocalizationManager.shared.t("vocab.allCaughtUp"))
                .font(.headlineMD)
                .foregroundColor(Color.App.textPrimary)

            Text(LocalizationManager.shared.t("vocab.noWordsDue"))
                .font(.bodyMD)
                .foregroundColor(Color.App.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(Spacing.xl)
    }

    private func reviewRow(state: FlashcardState) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(state.wordId)
                    .font(.titleMD)
                    .foregroundColor(Color.App.textPrimary)

                Text("\(LocalizationManager.shared.t("vocab.due")) \(state.nextReviewDate.formatted(.relative(presentation: .named)))")
                    .font(.labelSM)
                    .foregroundColor(Color.App.textSecondary)
            }
            Spacer()

            Circle()
                .fill(statusColor(for: state.status))
                .frame(width: 12, height: 12)
        }
        .padding(Spacing.md)
        .background(Color.Surface.card)
        .cornerRadius(CornerRadius.lg)
    }

    private func statusColor(for status: String) -> Color {
        switch status {
        case "mastered":  return Color.App.flashcardMastered
        case "mature":   return Color.App.flashcardMature
        case "young":     return Color.App.flashcardYoung
        case "learning":   return Color.App.flashcardLearning
        default:          return Color.App.flashcardNew
        }
    }
}

// MARK: - Stats Tab

struct VocabStatsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var flashcardStates: [FlashcardState]

    private var totalReviews: Int { flashcardStates.count }
    private var masteredCount: Int { flashcardStates.filter { $0.status == "mastered" }.count }
    private var avgAccuracy: Double {
        let withReviews = flashcardStates.filter { $0.totalReviews > 0 }
        guard !withReviews.isEmpty else { return 0 }
        let total = withReviews.reduce(0.0) { $0 + Double($1.totalCorrect) / Double($1.totalReviews) }
        return total / Double(withReviews.count)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.Surface.base.ignoresSafeArea()

            VStack(spacing: 0) {
                VocabNavBar(
                    title: LocalizationManager.shared.t("vocab.stats"),
                    showSettings: true,
                    onSettings: {}
                )

                ScrollView {
                    VStack(spacing: Spacing.lg) {
                        // Accuracy ring
                        statCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(LocalizationManager.shared.t("vocab.retentionRate"))
                                        .font(.labelSM)
                                        .foregroundColor(Color.App.textSecondary)
                                        .textCase(.uppercase)
                                    Text("\(Int(avgAccuracy * 100))%")
                                        .font(.displayMD)
                                        .foregroundColor(Color.App.vocabulary)
                                    Text(LocalizationManager.shared.t("vocab.accuracyAll"))
                                        .font(.bodySM)
                                        .foregroundColor(Color.App.textSecondary)
                                }
                                Spacer()
                                ZStack {
                                    Circle()
                                        .stroke(Color.Surface.containerHigh, lineWidth: 8)
                                    Circle()
                                        .trim(from: 0, to: avgAccuracy)
                                        .stroke(Color.App.vocabulary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                        .rotationEffect(.degrees(-90))
                                    Image(systemName: "brain.head.profile")
                                        .font(.system(size: 24))
                                        .foregroundColor(Color.App.vocabulary)
                                }
                                .frame(width: 64, height: 64)
                            }
                        }

                        // Stats grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.md) {
                            statCard {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(LocalizationManager.shared.t("vocab.totalWords"))
                                        .font(.labelSM)
                                        .foregroundColor(Color.App.textSecondary)
                                        .textCase(.uppercase)
                                    Text("\(totalReviews)")
                                        .font(.displayMD)
                                        .foregroundColor(Color.App.textPrimary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            statCard {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(LocalizationManager.shared.t("dashboard.mastered"))
                                        .font(.labelSM)
                                        .foregroundColor(Color.App.textSecondary)
                                        .textCase(.uppercase)
                                    Text("\(masteredCount)")
                                        .font(.displayMD)
                                        .foregroundColor(Color.App.flashcardMastered)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.lg)
                    .padding(.bottom, 100)
                }
            }
        }
        .onAppear { ScreenLogger.log("VocabStatsView") }
    }

    private func statCard(@ViewBuilder content: () -> some View) -> some View {
        content()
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
}

// MARK: - Profile Tab

struct VocabProfileView: View {
    var body: some View {
        ZStack {
            Color.Surface.base.ignoresSafeArea()

            VStack(spacing: 0) {
                VocabNavBar(
                    title: LocalizationManager.shared.t("vocab.profile"),
                    showSettings: true,
                    onSettings: {}
                )

                ScrollView {
                    VStack(spacing: Spacing.lg) {
                        // Avatar card
                        VStack(spacing: Spacing.md) {
                            Circle()
                                .fill(Color.Surface.containerHigh)
                                .frame(width: 80, height: 80)
                                .overlay {
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(Color.App.textSecondary)
                                }

                            Text(LocalizationManager.shared.t("vocab.learner"))
                                .font(.headlineMD)
                                .foregroundColor(Color.App.textPrimary)

                            Text(LocalizationManager.shared.t("vocab.tagline"))
                                .font(.bodyMD)
                                .foregroundColor(Color.App.textSecondary)
                        }
                        .padding(Spacing.xl)
                        .frame(maxWidth: .infinity)
                        .background(Color.Surface.card)
                        .cornerRadius(CornerRadius.xl)
                        .shadow(
                            color: AppShadow.card.color,
                            radius: AppShadow.card.radius,
                            x: AppShadow.card.x,
                            y: AppShadow.card.y
                        )

                        // Settings list
                        VStack(spacing: 0) {
                            profileRow(icon: "gearshape.fill", title: LocalizationManager.shared.t("vocab.settings"), color: Color.App.textSecondary)
                            Divider().background(Color.Surface.containerHigh).padding(.horizontal, Spacing.lg)
                            profileRow(icon: "bell.fill", title: LocalizationManager.shared.t("vocab.notifications"), color: Color.App.vocabulary)
                            Divider().background(Color.Surface.containerHigh).padding(.horizontal, Spacing.lg)
                            profileRow(icon: "questionmark.circle.fill", title: LocalizationManager.shared.t("vocab.help"), color: Color.App.listening)
                            Divider().background(Color.Surface.containerHigh).padding(.horizontal, Spacing.lg)
                            profileRow(icon: "info.circle.fill", title: LocalizationManager.shared.t("vocab.about"), color: Color.App.speaking)
                        }
                        .background(Color.Surface.card)
                        .cornerRadius(CornerRadius.xl)
                        .shadow(
                            color: AppShadow.card.color,
                            radius: AppShadow.card.radius,
                            x: AppShadow.card.x,
                            y: AppShadow.card.y
                        )
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.lg)
                    .padding(.bottom, 100)
                }
            }
        }
        .onAppear { ScreenLogger.log("VocabProfileView") }
    }

    private func profileRow(icon: String, title: String, color: Color) -> some View {
        Button {
        } label: {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                    .frame(width: 32)
                Text(title)
                    .font(.bodyMD)
                    .foregroundColor(Color.App.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(Spacing.lg)
        }
        .buttonStyle(.plain)
    }
}
