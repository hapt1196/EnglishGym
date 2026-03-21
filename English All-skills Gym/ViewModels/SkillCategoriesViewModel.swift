import Foundation
import Combine

class SkillCategoriesViewModel: ObservableObject {
    @Published var categories: [SkillCategory] = []
    
    let skill: SkillType
    
    init(skill: SkillType) {
        self.skill = skill
        loadCategories()
    }
    
    private func loadCategories() {
        // In a real app, this could be fetched from JSON or a local database.
        // For the scope of this project, we hardcode the structure for demonstrating the UI.
        
        switch skill {
        case .speaking:
            categories = [
                SkillCategory(title: "IPA Pronunciation", subtitle: "Master the 44 English sounds", icon: "🗣️", progress: 0.3),
                SkillCategory(title: "IELTS Speaking", subtitle: "Part 1, 2, and 3 practice", icon: "🎓", progress: 0.1),
                SkillCategory(title: "Business English", subtitle: "Meetings, negotiations, presentations", icon: "💼", progress: 0.65),
                SkillCategory(title: "Daily Conversations", subtitle: "Travel, shopping, small talk", icon: "☕", progress: 0.0),
                SkillCategory(title: "Shadowing Practice", subtitle: "Imitate native speakers' intonation", icon: "🎬", progress: 0.15)
            ]
        case .listening:
            categories = [
                SkillCategory(title: "Short Conversations", subtitle: "Daily life dialogues", icon: "💬", progress: 0.2),
                SkillCategory(title: "Lectures", subtitle: "Academic listening practice", icon: "🏛️", progress: 0.0)
            ]
        case .reading:
            categories = [
                SkillCategory(title: "News Articles", subtitle: "Current events and vocabulary", icon: "📰", progress: 0.4),
                SkillCategory(title: "Short Stories", subtitle: "Fiction and narratives", icon: "📖", progress: 0.1)
            ]
        case .writing:
            categories = [
                SkillCategory(title: "Sentence Building", subtitle: "Grammar structure practice", icon: "🏗️", progress: 0.0),
                SkillCategory(title: "Email Writing", subtitle: "Formal and informal emails", icon: "✉️", progress: 0.0)
            ]
        case .grammar:
            categories = [
                SkillCategory(title: "Tenses", subtitle: "Past, Present, Future", icon: "⏳", progress: 0.8),
                SkillCategory(title: "Conditionals", subtitle: "If clauses", icon: "🤔", progress: 0.3)
            ]
        case .vocabulary:
            categories = [
                SkillCategory(title: "Top 3000 Words", subtitle: "Essential vocabulary", icon: "⭐", progress: 0.05),
                SkillCategory(title: "Idioms & Phrasal Verbs", subtitle: "Advanced expressions", icon: "🔥", progress: 0.0)
            ]
        }
    }
}

enum SkillType: String {
    case speaking = "Speaking"
    case listening = "Listening"
    case reading = "Reading"
    case writing = "Writing"
    case grammar = "Grammar"
    case vocabulary = "Vocabulary"
}

struct SkillCategory: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let progress: Double
}
