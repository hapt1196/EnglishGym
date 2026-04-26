import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: HomeViewModel

    let columns = [
        GridItem(.flexible(), spacing: Spacing.md),
        GridItem(.flexible(), spacing: Spacing.md)
    ]

    init(modelContext: ModelContext) {
        _viewModel = State(initialValue: HomeViewModel(modelContext: modelContext))
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                headerSection
                    .padding(.top, Spacing.md)
                dailyGoalCard
                skillsSection
                recentActivitySection
            }
            .padding(.horizontal, Spacing.lg)
        }
        .background(Color.Surface.base.ignoresSafeArea())
        .onAppear {
            ScreenLogger.log("HomeView")
            viewModel.fetchDailyProgress()
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(Date().formatted(.dateTime.weekday(.wide).month().day()))
                    .font(.labelMD)
                    .foregroundColor(Color.App.textSecondary)

                Text("home.title")
                    .localized("home.title")
                    .font(.displayLG)
                    .foregroundColor(Color.App.textPrimary)
            }

            Spacer()

            HStack(spacing: Spacing.sm) {
                statPill(icon: "flame.fill", value: "\(viewModel.currentStreak)", color: Color.App.grammar)
                statPill(icon: "bolt.fill", value: "Lv.\(viewModel.currentLevel)", color: Color.App.speaking)
            }
        }
    }

    private func statPill(icon: String, value: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)

            Text(value)
                .font(.labelMD)
                .foregroundColor(Color.App.textPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.10))
        .cornerRadius(CornerRadius.md)
    }

    // MARK: - Daily Goal Card

    private var dailyGoalCard: some View {
        HStack(spacing: Spacing.lg) {
            ZStack {
                Circle()
                    .stroke(Color.Surface.containerLow, lineWidth: 8)

                Circle()
                    .trim(from: 0, to: viewModel.dailyGoalProgress)
                    .stroke(
                        LinearGradient(
                            colors: [Color.App.speaking, Color.App.listening],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(), value: viewModel.dailyGoalProgress)

                Text("\(Int(viewModel.dailyGoalProgress * 100))%")
                    .font(.titleMD)
                    .foregroundColor(Color.App.textPrimary)
            }
            .frame(width: 72, height: 72)

            VStack(alignment: .leading, spacing: 4) {
                Text("home.dailyGoal".localized())
                    .font(.titleMD)
                    .foregroundColor(Color.App.textPrimary)

                Text("\(viewModel.trainedMinutesToday) ")
                    .font(.bodyMD)
                    .foregroundColor(Color.App.textSecondary)
                + Text("home.minsTrained".localized())
                    .font(.bodyMD)
                    .foregroundColor(Color.App.textSecondary)
            }

            Spacer()
        }
        .cardStyle()
    }

    // MARK: - Skills Grid

    private var skillsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("home.skills")
                .localized("home.skills")
                .font(.titleLG)
                .foregroundColor(Color.App.textPrimary)

            LazyVGrid(columns: columns, spacing: Spacing.md) {
                SkillCard(title: "Speaking", subtitle: "STT Match", iconName: "mic.fill", color: Color.App.speaking, skill: .speaking)
                SkillCard(title: "Listening", subtitle: "Dictation", iconName: "headphones", color: Color.App.listening, skill: .listening)
                SkillCard(title: "Reading", subtitle: "Tap Lookup", iconName: "book.fill", color: Color.App.reading, skill: .reading)
                SkillCard(title: "Writing", subtitle: "Drag & Drop", iconName: "pencil", color: Color.App.writing, skill: .writing)
                SkillCard(title: "Grammar", subtitle: "Patterns", iconName: "puzzlepiece.fill", color: Color.App.grammar, skill: .grammar)
                SkillCard(title: "Vocabulary", subtitle: "SRS SM-2", iconName: "star.fill", color: Color.App.vocabulary, skill: .vocabulary)
            }
        }
    }

    // MARK: - Recent Activity Section

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("home.milestone".localized())
                .font(.titleLG)
                .foregroundColor(Color.App.textPrimary)

            weeklyProgressCard
        }
    }

    private var weeklyProgressCard: some View {
        VStack(spacing: Spacing.md) {
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { index in
                    let days = ["M", "T", "W", "T", "F", "S", "S"]
                    let day = days[index]
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(day == "W" ? Color.App.speaking : Color.Surface.containerLow)
                            .frame(width: 28, height: day == "W" ? 40 : 20)

                        Text(day)
                            .font(.labelSM)
                            .foregroundColor(Color.App.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(Color.App.grammar)

                Text("home.milestoneMotivation".localized())
                    .font(.bodySM)
                    .foregroundColor(Color.App.textSecondary)
                    .font(.bodySM)
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.App.speakingContainer)
            .cornerRadius(CornerRadius.md)
        }
        .cardStyle()
    }
}

// MARK: - Skill Card (no AnyView)

struct SkillCard: View {
    let title: String
    let subtitle: String
    let iconName: String
    let color: Color
    let skill: SkillType

    var body: some View {
        Group {
            if skill == .listening {
                NavigationLink(destination: ListeningModuleEntryView()) {
                    cardContent
                }
            } else if skill == .writing {
                NavigationLink(destination: WritingModuleEntryView()) {
                    cardContent
                }
            } else if skill == .reading {
                NavigationLink(destination: ReadingModuleEntryView()) {
                    cardContent
                }
            } else if skill == .grammar {
                NavigationLink(destination: GrammarModuleEntryView()) {
                    cardContent
                }
            } else if skill == .speaking {
                NavigationLink(destination: SpeakingModuleEntryView()) {
                    cardContent
                }
            } else {
                NavigationLink(destination: SkillCategoriesView(skill: skill)) {
                    cardContent
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.10))
                    .frame(width: 48, height: 48)

                Image(systemName: iconName)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.titleMD)
                    .foregroundColor(Color.App.textPrimary)

                Text(subtitle)
                    .font(.bodySM)
                    .foregroundColor(Color.App.textSecondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.Surface.containerLow)
                        .frame(height: 4)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: geo.size.width * 0.7, height: 4)
                }
            }
            .frame(height: 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.lg)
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

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: SkillRecord.self, FlashcardState.self, GrammarTopicProgress.self,
        ReviewEvent.self, DailyLog.self, UserProfile.self,
        configurations: config
    )
    return HomeView(modelContext: container.mainContext)
        .modelContainer(container)
}
