import SwiftUI
import SwiftData

@main
struct EnglishGymApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            SkillRecord.self,
            FlashcardState.self,
            GrammarTopicProgress.self,
            ReviewEvent.self,
            DailyLog.self,
            UserProfile.self,
            ReadingCategory.self,
            ReadingArticle.self,
            ReadingParagraph.self,
            ReadingTask.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Không thể tạo ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .withAppLocale()
        }
        .modelContainer(sharedModelContainer)
    }
}
