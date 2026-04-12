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
                Label("shared.home".localized(), systemImage: "house.fill")
            }

            NavigationStack {
                DashboardView(modelContext: modelContext)
            }
            .navigationBarHidden(true)
            .tabItem {
                Label("shared.dashboard".localized(), systemImage: "chart.bar.xaxis")
            }

            NavigationStack {
                SettingsView()
            }
            .navigationBarHidden(true)
            .tabItem {
                Label("shared.settings".localized(), systemImage: "gearshape.fill")
            }
        }
        .tint(Color.App.speaking)
        .onAppear { ScreenLogger.log("MainTabView") }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SettingsViewModel?

    var body: some View {
        RealSettingsView()
            .environment(\.modelContext, modelContext)
            .onAppear {
                if viewModel == nil {
                    viewModel = SettingsViewModel(modelContext: modelContext)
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
