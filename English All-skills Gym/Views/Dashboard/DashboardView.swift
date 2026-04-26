import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var vm: DashboardViewModel

    init(modelContext: ModelContext) {
        _vm = State(initialValue: DashboardViewModel(modelContext: modelContext))
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: Spacing.lg) {
                headerSection
                bentoStatusSection
                lifetimeStatsCard
                skillAveragesCard
                vocabBreakdownCard
                recentSessionsCard
            }
            .padding(.horizontal, Spacing.lg)
        }
        .onAppear {
            ScreenLogger.log("DashboardView")
            vm.loadAll()
        }
        .background(Color.Surface.base)
    }

    // MARK: - Header Section

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                    Text("dashboard.title".localized())
                    .font(.headlineLG)
                    .foregroundColor(Color.App.textPrimary)
            }

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.App.grammar)

                Text("\(vm.currentStreak)")
                    .font(.labelMD)
                    .foregroundColor(Color.App.textPrimary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.App.grammarContainer)
            .cornerRadius(CornerRadius.md)
        }
        .padding(.top, Spacing.md)
    }

    // MARK: - Bento Status Section (Asymmetric 8/12 + 4/12)

    private var bentoStatusSection: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            levelXPCard
                .frame(maxWidth: .infinity)

            VStack(spacing: Spacing.md) {
                todayXPCard
                streakMiniCard
            }
            .frame(width: 120)
        }
    }

    // MARK: - Level + XP Card

    private var levelXPCard: some View {
        VStack(spacing: Spacing.md) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(LocalizationManager.shared.t("dashboard.level"))
                        .font(.displayMD)
                        .foregroundColor(Color.App.speaking)
                    + Text(" \(vm.level)")
                        .font(.displayMD)
                        .foregroundColor(Color.App.speaking)

                    Text(LocalizationManager.shared.t("dashboard.xpTotal"))
                        .font(.bodySM)
                        .foregroundColor(Color.App.textSecondary)
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.App.speaking, Color.App.listening],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)
                        .shadow(color: Color.App.speaking.opacity(0.40), radius: 10, x: 0, y: 4)

                    Text("\(vm.level)")
                        .font(.titleLG)
                        .foregroundColor(.white)
                }
            }

            VStack(alignment: .leading, spacing: Spacing.xs) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.Surface.containerLow)
                            .frame(height: 10)

                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: [Color.App.speaking, Color.App.listening],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * max(vm.levelProgress, 0.02), height: 10)
                            .animation(.spring(), value: vm.levelProgress)
                    }
                }
                .frame(height: 10)

                HStack {
                    Text(String(format: LocalizationManager.shared.t("dashboard.levelN"), vm.level))
                        .font(.labelSM)
                        .foregroundColor(Color.App.textSecondary)
                    Spacer()
                    Text(String(format: LocalizationManager.shared.t("dashboard.xpToNext"), vm.xpForNextLevel - vm.totalXP, vm.level + 1))
                        .font(.labelSM)
                        .foregroundColor(Color.App.speaking)
                }
            }
        }
        .cardStyle()
    }

    // MARK: - Today's XP Card

    private var todayXPCard: some View {
        VStack(spacing: Spacing.sm) {
            ZStack {
                Circle()
                    .stroke(Color.Surface.containerLow, lineWidth: 8)

                Circle()
                    .trim(from: 0, to: vm.dailyGoalProgress)
                    .stroke(Color.App.speaking, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(), value: vm.dailyGoalProgress)

                VStack(spacing: 2) {
                    Text("\(vm.todayXP)")
                        .font(.titleMD)
                    Text(LocalizationManager.shared.t("dashboard.xp"))
                        .font(.labelSM)
                        .foregroundColor(Color.App.textSecondary)
                }
            }
            .frame(width: 72, height: 72)

            Text(LocalizationManager.shared.t("dashboard.today"))
                .font(.labelMD)
                .foregroundColor(Color.App.textSecondary)

            Text("\(vm.todaySessions) ")
                .font(.labelSM)
                .foregroundColor(Color.App.textSecondary)
            + Text(LocalizationManager.shared.t("dashboard.sessions"))
                .font(.labelSM)
                .foregroundColor(Color.App.textSecondary)
        }
        .cardStyle(padding: Spacing.md)
    }

    // MARK: - Streak Mini Card

    private var streakMiniCard: some View {
        VStack(spacing: Spacing.sm) {
            ZStack {
                Circle()
                    .fill(Color.App.grammarContainer)
                    .frame(width: 72, height: 72)

                VStack(spacing: 2) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Color.App.grammar)
                    Text("\(vm.currentStreak)")
                        .font(.titleMD)
                        .foregroundColor(Color.App.textPrimary)
                }
            }

            Text("dashboard.streak")
                .localized("dashboard.streak")
                .font(.labelMD)
                .foregroundColor(Color.App.textSecondary)

            Text(LocalizationManager.shared.t("dashboard.bestStreak"))
                .font(.labelSM)
                .foregroundColor(Color.App.textSecondary)
            + Text(" \(vm.longestStreak)")
                .font(.labelSM)
                .foregroundColor(Color.App.textSecondary)
            + Text(LocalizationManager.shared.t("dashboard.days"))
                .font(.labelSM)
                .foregroundColor(Color.App.textSecondary)
        }
        .cardStyle(padding: Spacing.md)
    }

    // MARK: - Lifetime Stats Card

    private var lifetimeStatsCard: some View {
        HStack(spacing: 0) {
            statItem(value: "\(vm.totalSessionsCompleted)", label: LocalizationManager.shared.t("dashboard.lifetimeSessions"), icon: "flame.fill", color: Color.App.grammar)
            statDivider
            statItem(value: "\(vm.totalWordsLearned)", label: LocalizationManager.shared.t("dashboard.lifetimeWords"), icon: "star.fill", color: Color.App.vocabulary)
            statDivider
            statItem(value: "\(Int(vm.lifetimeAccuracy * 100))%", label: LocalizationManager.shared.t("dashboard.lifetimeAccuracy"), icon: "target", color: Color.App.listening)
            statDivider
            statItem(value: "\(vm.totalTimeSpentMinutes)m", label: LocalizationManager.shared.t("dashboard.lifetimeTime"), icon: "clock.fill", color: Color.App.reading)
        }
        .cardStyle()
    }

    private var statDivider: some View {
        Rectangle()
            .fill(Color.App.outlineGhost)
            .frame(width: 1, height: 40)
    }

    private func statItem(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(color)

            Text(value)
                .font(.titleMD)
                .foregroundColor(Color.App.textPrimary)

            Text(label)
                .font(.labelSM)
                .foregroundColor(Color.App.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Skill Averages Card

    private var skillAveragesCard: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("dashboard.skillAverages")
                .localized("dashboard.skillAverages")
                .font(.labelMD)
                .foregroundColor(Color.App.textSecondary)
                .tracking(1)

            ForEach(vm.skillAverages) { skill in
                skillProgressRow(skill: skill)
            }
        }
        .cardStyle()
    }

    private func skillProgressRow(skill: DashboardViewModel.SkillAverage) -> some View {
        let color = Color.App.skillColor(for: skill.name)

        return HStack(spacing: Spacing.md) {
            Image(systemName: skillIcon(for: skill.name))
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24)

            Text(skill.name)
                .font(.bodyMD)
                .foregroundColor(Color.App.textPrimary)
                .frame(width: 80, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.15))
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * (skill.score / 100.0), height: 8)
                        .animation(.spring(), value: skill.score)
                }
            }
            .frame(height: 8)

            Text("\(Int(skill.score))")
                .font(.labelMD)
                .foregroundColor(color)
                .frame(width: 28, alignment: .trailing)
        }
    }

    // MARK: - Vocabulary Breakdown Card

    private var vocabBreakdownCard: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                Text("dashboard.vocabulary")
                    .localized("dashboard.vocabulary")
                    .font(.labelMD)
                    .foregroundColor(Color.App.textSecondary)
                    .tracking(1)

                Spacer()

                Text(LocalizationManager.shared.t("dashboard.retention"))
                    .font(.labelMD)
                    .foregroundColor(Color.App.listening)
                + Text(" \(Int(vm.vocabRetention * 100))%")
                    .font(.labelMD)
                    .foregroundColor(Color.App.listening)
            }

            let totalVocab = vm.vocabNew + vm.vocabLearning + vm.vocabYoung + vm.vocabMature + vm.vocabMastered

            if totalVocab > 0 {
                GeometryReader { geo in
                    HStack(spacing: 2) {
                        vocabBar(count: vm.vocabMastered, total: totalVocab, width: geo.size.width, color: Color.App.listening)
                        vocabBar(count: vm.vocabMature, total: totalVocab, width: geo.size.width, color: Color.App.speaking)
                        vocabBar(count: vm.vocabYoung, total: totalVocab, width: geo.size.width, color: Color.App.reading)
                        vocabBar(count: vm.vocabLearning, total: totalVocab, width: geo.size.width, color: Color.App.vocabulary)
                        vocabBar(count: vm.vocabNew, total: totalVocab, width: geo.size.width, color: Color.App.textSecondary.opacity(0.3))
                    }
                }
                .frame(height: 12)
                .cornerRadius(6)

                HStack(spacing: Spacing.md) {
                    vocabLegend(label: LocalizationManager.shared.t("dashboard.mastered"), count: vm.vocabMastered, color: Color.App.listening)
                    vocabLegend(label: LocalizationManager.shared.t("dashboard.mature"), count: vm.vocabMature, color: Color.App.speaking)
                    vocabLegend(label: LocalizationManager.shared.t("dashboard.young"), count: vm.vocabYoung, color: Color.App.reading)
                    vocabLegend(label: LocalizationManager.shared.t("dashboard.learning"), count: vm.vocabLearning, color: Color.App.vocabulary)
                    vocabLegend(label: LocalizationManager.shared.t("dashboard.new"), count: vm.vocabNew, color: Color.App.textSecondary.opacity(0.3))
                }
                .font(.labelSM)
            } else {
                Text("dashboard.emptyVocab")
                    .localized("dashboard.emptyVocab")
                    .font(.bodySM)
                    .foregroundColor(Color.App.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, Spacing.sm)
            }
        }
        .cardStyle()
    }

    private func vocabBar(count: Int, total: Int, width: CGFloat, color: Color) -> some View {
        let proportion = total > 0 ? CGFloat(count) / CGFloat(total) : 0
        return RoundedRectangle(cornerRadius: 3)
            .fill(color)
            .frame(width: max(proportion * width - 2, 0), height: 12)
    }

    private func vocabLegend(label: String, count: Int, color: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text("\(count)")
                .fontWeight(.bold)
                .foregroundColor(Color.App.textPrimary)
        }
    }

    // MARK: - Recent Sessions Card

    private var recentSessionsCard: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("dashboard.recentSessions")
                .localized("dashboard.recentSessions")
                .font(.labelMD)
                .foregroundColor(Color.App.textSecondary)
                .tracking(1)

            if vm.recentSessions.isEmpty {
                Text("dashboard.emptySessions")
                    .localized("dashboard.emptySessions")
                    .font(.bodySM)
                    .foregroundColor(Color.App.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, Spacing.md)
            } else {
                ForEach(vm.recentSessions) { session in
                    sessionRow(session: session)
                }
            }
        }
        .cardStyle()
    }

    private func sessionRow(session: DashboardViewModel.RecentSession) -> some View {
        let color = Color.App.skillColor(for: session.skillName)

        return HStack(spacing: Spacing.md) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.12))
                    .frame(width: 40, height: 40)

                Text(skillIcon(for: session.skillName))
                    .font(.system(size: 18))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(session.skillName)
                    .font(.bodyMD)
                    .foregroundColor(Color.App.textPrimary)

                Text(session.date.formatted(.relative(presentation: .named)))
                    .font(.labelSM)
                    .foregroundColor(Color.App.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(session.score))%")
                    .font(.titleMD)
                    .foregroundColor(session.score >= 80 ? Color.App.listening : Color.App.grammar)

                Text("+\(session.xp) XP")
                    .font(.labelSM)
                    .foregroundColor(Color.App.speaking)
            }
        }
        .padding(Spacing.md)
        .background(Color.Surface.containerLow)
        .cornerRadius(CornerRadius.md)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: SkillRecord.self, FlashcardState.self, GrammarTopicProgress.self,
        ReviewEvent.self, DailyLog.self, UserProfile.self,
        configurations: config
    )
    return DashboardView(modelContext: container.mainContext)
        .modelContainer(container)
}
