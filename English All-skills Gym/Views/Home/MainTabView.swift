import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(modelContext: modelContext)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .tag(0)
            
            DashboardView(modelContext: modelContext)
                .tabItem {
                    Image(systemName: "chart.bar.xaxis")
                    Text("Dashboard")
                }
                .tag(1)
            
            Text("Settings") // Placeholder cho Settings
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
                .tag(2)
        }
        .accentColor(Color.App.speaking) // Default active color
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
