import SwiftUI
import SwiftData

struct SkillCategoriesView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: SkillCategoriesViewModel
    
    init(skill: SkillType) {
        _viewModel = StateObject(wrappedValue: SkillCategoriesViewModel(skill: skill))
    }
    
    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(viewModel.categories) { category in
                        if viewModel.skill == .vocabulary {
                            if let lesson = JSONLoader.shared.getLessons(for: "vocab").first {
                                NavigationLink(destination: VocabDeckDashboardView(lesson: lesson)) {
                                    CategoryCard(category: category)
                                }
                            } else {
                                NavigationLink(destination: Text("Lesson data missing")) {
                                    CategoryCard(category: category)
                                }
                            }
                        } else if viewModel.skill == .speaking {
                            if let lesson = JSONLoader.shared.getLessons(for: "speaking").first {
                                NavigationLink(destination: SpeakingPracticeView(lesson: lesson, modelContext: modelContext)) {
                                    CategoryCard(category: category)
                                }
                            } else {
                                NavigationLink(destination: Text("Lesson data missing")) {
                                    CategoryCard(category: category)
                                }
                            }
                        } else if viewModel.skill == .grammar {
                            NavigationLink(destination: GrammarDeckListView()) {
                                CategoryCard(category: category)
                            }
                        } else if viewModel.skill == .reading {
                            NavigationLink(destination: ReadingCategoryListView()) {
                                CategoryCard(category: category)
                            }
                        } else if viewModel.skill == .listening {
                            NavigationLink(destination: ListeningModuleEntryView()) {
                                CategoryCard(category: category)
                            }
                        } else if viewModel.skill == .writing {
                            NavigationLink(destination: WritingModuleEntryView()) {
                                CategoryCard(category: category)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, 100)
            }
        }
        .navigationTitle(viewModel.skill.rawValue)
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            print("🎯 SkillCategoriesView appeared - skill=\(viewModel.skill.rawValue)")
            if viewModel.skill == .listening {
                let cats = ListeningDataSeedingService.shared.loadCategories()
                print("📦 Listening categories loaded: \(cats.count)")
            }
        }
    }
}

struct CategoryCard: View {
    let category: SkillCategory
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.App.speaking.opacity(0.1))
                    .frame(width: 52, height: 52)
                
                Text(category.icon)
                    .font(.system(size: 24))
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(category.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color.App.textPrimary)
                
                Text(category.subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.textSecondary)
                
                // Progress Bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color(hex: "#E5E5EA"))
                            .frame(height: 4)
                        
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.App.speaking)
                            .frame(width: geometry.size.width * category.progress, height: 4)
                    }
                }
                .frame(height: 4)
                .padding(.top, 6)
            }
            
            Spacer(minLength: 0)
            
            // Chevron
            Image(systemName: "chevron.right")
                .foregroundColor(Color(hex: "#C7C7CC"))
                .font(.system(size: 14, weight: .bold))
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
}

#Preview {
    NavigationStack {
        SkillCategoriesView(skill: .speaking)
    }
}
