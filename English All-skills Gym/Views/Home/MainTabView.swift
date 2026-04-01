import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            NavigationStack {
                HomeView(modelContext: modelContext)
            }
            .navigationBarHidden(true)
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }

            NavigationStack {
                DashboardView(modelContext: modelContext)
            }
            .navigationBarHidden(true)
            .tabItem {
                Label("Dashboard", systemImage: "chart.bar.xaxis")
            }

            NavigationStack {
                SettingsView()
            }
            .navigationBarHidden(true)
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .tint(Color.App.speaking)
    }
}

// MARK: - Settings View

struct SettingsView: View {
    var body: some View {
        ZStack {
            Color.Surface.base.ignoresSafeArea()

            VStack(spacing: Spacing.lg) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 56))
                    .foregroundColor(Color.App.textSecondary)

                Text("Settings")
                    .font(.headlineMD)
                    .foregroundColor(Color.App.textPrimary)

                Text("Cài đặt ứng dụng sẽ được cập nhật sớm.")
                    .font(.bodyMD)
                    .foregroundColor(Color.App.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.xxl)
            }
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
    return MainTabView()
        .modelContainer(container)
}
