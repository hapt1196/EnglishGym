import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: HomeViewModel
    
    // Layout 2 columns
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    init(modelContext: ModelContext) {
        _viewModel = StateObject(wrappedValue: HomeViewModel(modelContext: modelContext))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.App.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(Date().formatted(.dateTime.weekday(.wide).month().day()))
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(Color.App.textSecondary)
                                
                                Text("English Gym")
                                    .font(.system(size: 34, weight: .heavy, design: .default))
                                    .foregroundColor(Color.App.textPrimary)
                            }
                            
                            Spacer()
                            
                            // Live Stats
                            HStack(spacing: 12) {
                                // Streak
                                HStack(spacing: 4) {
                                    Text("🔥")
                                        .font(.system(size: 16))
                                    Text("\(viewModel.currentStreak)")
                                        .font(.system(size: 16, weight: .heavy))
                                        .foregroundColor(Color.App.grammar)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.App.grammar.opacity(0.1))
                                .cornerRadius(12)
                                
                                // Level Badge
                                HStack(spacing: 4) {
                                    Text("⚡")
                                        .font(.system(size: 16))
                                    Text("Lv.\(viewModel.currentLevel)")
                                        .font(.system(size: 16, weight: .heavy))
                                        .foregroundColor(Color.App.speaking)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.App.speaking.opacity(0.1))
                                .cornerRadius(12)
                            }
                        }
                        .padding(.top, 10)
                        
                        // Daily Goal Card
                        HStack(spacing: 20) {
                            // Progress Ring
                            ZStack {
                                Circle()
                                    .stroke(Color.App.background, lineWidth: 8)
                                
                                Circle()
                                    .trim(from: 0, to: viewModel.dailyGoalProgress)
                                    .stroke(Color.App.listening, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                
                                Text("\(Int(viewModel.dailyGoalProgress * 100))%")
                                    .font(.system(size: 15, weight: .heavy))
                            }
                            .frame(width: 60, height: 60)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Daily Goal")
                                    .font(.system(size: 19, weight: .bold))
                                
                                Text("\(viewModel.trainedMinutesToday) mins trained today.\nKeep going strong!")
                                    .font(.system(size: 15))
                                    .foregroundColor(Color.App.textSecondary)
                                    .lineLimit(2)
                            }
                            Spacer()
                        }
                        .padding(22)
                        .background(Color.App.surface)
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 8)
                        
                        // Skills Grid
                        Text("6 Core Skills")
                            .font(.system(size: 22, weight: .bold))
                            .padding(.bottom, -6)
                        
                        LazyVGrid(columns: columns, spacing: 16) {
                            SkillCard(title: "Speaking", subtitle: "STT Match", iconName: "mic.fill", color: Color.App.speaking, skill: .speaking)
                            SkillCard(title: "Listening", subtitle: "Dictation", iconName: "headphones", color: Color.App.listening, skill: .listening)
                            SkillCard(title: "Reading", subtitle: "Tap Lookup", iconName: "book.fill", color: Color.App.reading, skill: .reading)
                            SkillCard(title: "Writing", subtitle: "Drag & Drop", iconName: "pencil", color: Color.App.writing, skill: .writing)
                            SkillCard(title: "Grammar", subtitle: "Patterns", iconName: "puzzlepiece.fill", color: Color.App.grammar, skill: .grammar)
                            SkillCard(title: "Vocabulary", subtitle: "SRS SM-2", iconName: "star.fill", color: Color.App.vocabulary, skill: .vocabulary)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 100)
                }
            }
        }
        .onAppear {
            viewModel.fetchDailyProgress()
        }
    }
}

struct SkillCard: View {
    let title: String
    let subtitle: String
    let iconName: String
    let color: Color
    let skill: SkillType

    var body: some View {
        cardContent
    }

    @ViewBuilder
    private var cardContent: some View {
        let destination: AnyView = {
            if skill == .listening {
                return AnyView(ListeningModuleEntryView())
            } else {
                return AnyView(SkillCategoriesView(skill: skill))
            }
        }()

        NavigationLink(destination: destination) {
            VStack(alignment: .leading, spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(color)
                        .frame(width: 48, height: 48)
                        .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)

                    Image(systemName: iconName)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color.App.textPrimary)

                    Text(subtitle)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(Color.App.surface)
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
        }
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
