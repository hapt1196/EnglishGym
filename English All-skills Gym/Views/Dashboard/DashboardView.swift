import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var vm: DashboardViewModel
    
    init(modelContext: ModelContext) {
        _vm = StateObject(wrappedValue: DashboardViewModel(modelContext: modelContext))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.App.background.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        
                        // MARK: - Header: Level + XP
                        levelXPCard
                        
                        // MARK: - Daily Progress + Streak
                        HStack(spacing: 14) {
                            dailyXPCard
                            streakCard
                        }
                        
                        // MARK: - Lifetime Stats Row
                        lifetimeStatsRow
                        
                        // MARK: - Skill Averages
                        skillAveragesCard
                        
                        // MARK: - Vocabulary Breakdown
                        vocabBreakdownCard
                        
                        // MARK: - Recent Sessions
                        recentSessionsList
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                    .padding(.top, 10)
                }
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            vm.loadAll()
        }
    }
    
    // MARK: - Level + XP Card
    private var levelXPCard: some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("LEVEL \(vm.level)")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(Color.App.speaking)
                    
                    Text("\(vm.totalXP) XP total")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                }
                
                Spacer()
                
                // Level Badge
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.App.speaking, Color.App.listening],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 64, height: 64)
                        .shadow(color: Color.App.speaking.opacity(0.4), radius: 10, x: 0, y: 4)
                    
                    Text("\(vm.level)")
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundColor(.white)
                }
            }
            
            // XP Progress Bar
            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.App.background)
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
                    Text("Level \(vm.level)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color.App.textSecondary)
                    Spacer()
                    Text("\(vm.xpForNextLevel - vm.totalXP) XP to Level \(vm.level + 1)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color.App.speaking)
                }
            }
        }
        .padding(22)
        .background(Color.App.surface)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 8)
    }
    
    // MARK: - Daily XP Card
    private var dailyXPCard: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.App.background, lineWidth: 8)
                
                Circle()
                    .trim(from: 0, to: vm.dailyGoalProgress)
                    .stroke(Color.App.listening, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(), value: vm.dailyGoalProgress)
                
                VStack(spacing: 2) {
                    Text("\(vm.todayXP)")
                        .font(.system(size: 22, weight: .heavy))
                    Text("XP")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.App.textSecondary)
                }
            }
            .frame(width: 72, height: 72)
            
            Text("Today")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
            
            Text("\(vm.todaySessions) sessions")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
    
    // MARK: - Streak Card
    private var streakCard: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.App.grammar.opacity(0.12))
                    .frame(width: 72, height: 72)
                
                VStack(spacing: 2) {
                    Text("🔥")
                        .font(.system(size: 24))
                    Text("\(vm.currentStreak)")
                        .font(.system(size: 22, weight: .heavy))
                }
            }
            
            Text("Streak")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
            
            Text("Best: \(vm.longestStreak) days")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
    
    // MARK: - Lifetime Stats Row
    private var lifetimeStatsRow: some View {
        HStack(spacing: 0) {
            statItem(value: "\(vm.totalSessionsCompleted)", label: "Sessions", icon: "flame.fill", color: Color.App.grammar)
            
            Divider().frame(height: 40)
            
            statItem(value: "\(vm.totalWordsLearned)", label: "Words", icon: "star.fill", color: Color.App.vocabulary)
            
            Divider().frame(height: 40)
            
            statItem(value: "\(Int(vm.lifetimeAccuracy * 100))%", label: "Accuracy", icon: "target", color: Color.App.listening)
            
            Divider().frame(height: 40)
            
            statItem(value: "\(vm.totalTimeSpentMinutes)m", label: "Time", icon: "clock.fill", color: Color.App.reading)
        }
        .padding(.vertical, 18)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
    
    private func statItem(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 18, weight: .heavy))
                .foregroundColor(Color.App.textPrimary)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Skill Averages Card
    private var skillAveragesCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("SKILL AVERAGES")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
                .tracking(1)
            
            ForEach(vm.skillAverages, id: \.name) { skill in
                HStack(spacing: 12) {
                    Text(skillIcon(for: skill.name))
                        .font(.system(size: 18))
                    
                    Text(skill.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color.App.textPrimary)
                        .frame(width: 90, alignment: .leading)
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(hex: skill.color).opacity(0.15))
                                .frame(height: 8)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(hex: skill.color))
                                .frame(width: geo.size.width * (skill.score / 100.0), height: 8)
                                .animation(.spring(), value: skill.score)
                        }
                    }
                    .frame(height: 8)
                    
                    Text("\(Int(skill.score))")
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundColor(Color(hex: skill.color))
                        .frame(width: 32, alignment: .trailing)
                }
            }
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
    
    // MARK: - Vocab Breakdown Card
    private var vocabBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("VOCABULARY")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .tracking(1)
                
                Spacer()
                
                Text("Retention: \(Int(vm.vocabRetention * 100))%")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color.App.listening)
            }
            
            let totalVocab = vm.vocabNew + vm.vocabLearning + vm.vocabYoung + vm.vocabMature + vm.vocabMastered
            
            if totalVocab > 0 {
                // Stacked bar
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
                
                // Legend
                HStack(spacing: 16) {
                    vocabLegend(label: "Mastered", count: vm.vocabMastered, color: Color.App.listening)
                    vocabLegend(label: "Mature", count: vm.vocabMature, color: Color.App.speaking)
                    vocabLegend(label: "Young", count: vm.vocabYoung, color: Color.App.reading)
                    vocabLegend(label: "Learning", count: vm.vocabLearning, color: Color.App.vocabulary)
                    vocabLegend(label: "New", count: vm.vocabNew, color: Color.App.textSecondary.opacity(0.3))
                }
                .font(.system(size: 11, weight: .medium))
            } else {
                Text("Chưa có từ vựng nào. Bắt đầu luyện Vocabulary!")
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 8)
            }
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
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
                .foregroundColor(Color.App.textPrimary)
                .fontWeight(.bold)
        }
    }
    
    // MARK: - Recent Sessions
    private var recentSessionsList: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("RECENT SESSIONS")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
                .tracking(1)
            
            if vm.recentSessions.isEmpty {
                Text("Chưa có session nào. Hãy bắt đầu luyện tập!")
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
            } else {
                ForEach(vm.recentSessions) { session in
                    HStack(spacing: 12) {
                        // Icon
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(skillColor(for: session.skillName).opacity(0.12))
                                .frame(width: 40, height: 40)
                            
                            Text(skillIcon(for: session.skillName))
                                .font(.system(size: 18))
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(session.skillName)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Color.App.textPrimary)
                            
                            Text(session.date.formatted(.relative(presentation: .named)))
                                .font(.system(size: 12))
                                .foregroundColor(Color.App.textSecondary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(Int(session.score))%")
                                .font(.system(size: 16, weight: .heavy))
                                .foregroundColor(session.score >= 80 ? Color.App.listening : Color.App.grammar)
                            
                            Text("+\(session.xp) XP")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color.App.speaking)
                        }
                    }
                    .padding(14)
                    .background(Color.App.background.opacity(0.5))
                    .cornerRadius(14)
                }
            }
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
    
    // MARK: - Helpers
    
    private func skillIcon(for name: String) -> String {
        switch name {
        case "Speaking": return "🗣️"
        case "Listening": return "🎧"
        case "Reading": return "📖"
        case "Writing": return "✍️"
        case "Grammar": return "🧩"
        case "Vocabulary": return "⭐"
        default: return "📚"
        }
    }
    
    private func skillColor(for name: String) -> Color {
        switch name {
        case "Speaking": return Color.App.speaking
        case "Listening": return Color.App.listening
        case "Reading": return Color.App.reading
        case "Writing": return Color.App.writing
        case "Grammar": return Color.App.grammar
        case "Vocabulary": return Color.App.vocabulary
        default: return Color.App.textSecondary
        }
    }
}
