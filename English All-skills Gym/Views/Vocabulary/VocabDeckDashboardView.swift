import SwiftUI
import SwiftData

struct VocabDeckDashboardView: View {
    let lesson: Lesson
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Query private var flashcardStates: [FlashcardState]
    
    init(lesson: Lesson) {
        self.lesson = lesson
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.App.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Nav Bar
                HStack {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 8) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                            Text("Back")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        .foregroundColor(Color.App.textPrimary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        
                        // Title Area
                        VStack(alignment: .leading, spacing: 4) {
                            Text("BỘ TỪ VỰNG")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color.App.vocabulary)
                                .textCase(.uppercase)
                            
                            Text("TOP 3000 WORDS") // Mock generic deck
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(Color.App.textPrimary)
                        }
                        
                        // Performance Card
                        WorkoutPerformanceCard(lesson: lesson, states: flashcardStates)
                        
                        // Inventory Preview
                        VocabularyInventoryPreview(lesson: lesson)
                        
                        // Spacer to ensure scroll doesn't hide behind bottom button
                        Spacer().frame(height: 120)
                    }
                    .padding(.horizontal, 20)
                }
            }
            
            // Giant Start Button
            VStack {
                Spacer()
                
                // Let's compute due tasks mock since we don't calculate on view
                let dueReviewCount = 38
                let newlyAddedCount = UserDefaults.standard.integer(forKey: "newWordsIntake") == 0 ? 20 : UserDefaults.standard.integer(forKey: "newWordsIntake")
                let totalTasks = dueReviewCount + newlyAddedCount
                
                NavigationLink(destination: VocabularyPracticeView(lesson: lesson, modelContext: modelContext)) {
                    HStack(spacing: 16) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 24, weight: .semibold))
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Bắt đầu Ôn tập")
                                .font(.system(size: 18, weight: .bold))
                            Text("\(totalTasks) từ cần học hôm nay")
                                .font(.system(size: 13, weight: .medium))
                                .opacity(0.8)
                        }
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 20, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color.App.vocabulary)
                    .cornerRadius(16)
                    .shadow(color: Color.App.vocabulary.opacity(0.3), radius: 10, x: 0, y: 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Components

struct WorkoutPerformanceCard: View {
    let lesson: Lesson
    let states: [FlashcardState]
    
    var totalWords: Int { lesson.content.vocabulary?.count ?? 0 }
    var masteredCount: Int { states.filter { $0.status == "mastered" }.count }
    var learningCount: Int { states.filter { $0.status == "learning" }.count }
    var newCount: Int { totalWords - (masteredCount + learningCount) }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Đã thuộc")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.App.textSecondary)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(masteredCount)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Color.App.vocabulary)
                        Text("/ \(totalWords) từ")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.App.textSecondary)
                    }
                }
                
                Spacer()
                
                // Gym Plate Ring -> Standard Ring
                ZStack {
                    Circle()
                        .stroke(Color.black.opacity(0.05), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: totalWords > 0 ? CGFloat(masteredCount) / CGFloat(totalWords) : 0)
                        .stroke(Color.App.vocabulary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 20))
                        .foregroundColor(masteredCount > 0 ? Color.App.vocabulary : Color.black.opacity(0.1))
                }
                .frame(width: 64, height: 64)
            }
            
            // Muscle State Breakdown -> Standard Summary
            VStack(alignment: .leading, spacing: 12) {
                Text("TIẾN ĐỘ TỪ VỰNG")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                
                HStack(spacing: 12) {
                    StateMetric(title: "Từ mới", count: newCount, color: Color.App.textSecondary)
                    StateMetric(title: "Đang học", count: learningCount, color: Color.App.accentBlue)
                    StateMetric(title: "Đã thuộc", count: masteredCount, color: Color.App.vocabulary)
                }
            }
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
}

struct StateMetric: View {
    let title: String
    let count: Int
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)
            
            Text("\(count)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.App.background)
        .cornerRadius(12)
    }
}

struct VocabularyInventoryPreview: View {
    let lesson: Lesson
    private let previewLimit = 20
    
    var previewWords: [VocabularyItem] {
        Array((lesson.content.vocabulary ?? []).prefix(previewLimit))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Danh sách từ vựng")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                Spacer()
                NavigationLink(destination: VocabWordListView(lesson: lesson)) {
                    Text("Xem tất cả")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.App.accentBlue)
                }
            }
            
            if previewWords.isEmpty {
                Text("Chưa có từ vựng nào")
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 1) {
                    ForEach(Array(previewWords.enumerated()), id: \.offset) { index, word in
                        WordRowItem(word: word, isLast: index == previewWords.count - 1)
                    }
                }
                .background(Color.App.surface)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.02), radius: 10, x: 0, y: 4)
                
                // See all button if there are more words
                if (lesson.content.vocabulary?.count ?? 0) > previewLimit {
                    NavigationLink(destination: VocabWordListView(lesson: lesson)) {
                        Text("Xem tất cả \(lesson.content.vocabulary?.count ?? 0) từ")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color.App.accentBlue)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.App.surface)
                            .cornerRadius(12)
                    }
                }
            }
        }
    }
}

struct WordRowItem: View {
    let word: VocabularyItem
    let isLast: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(word.word)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                
                HStack(spacing: 6) {
                    Text(word.ipa)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color.App.textSecondary)
                    
                    Circle()
                        .fill(Color.App.textSecondary.opacity(0.4))
                        .frame(width: 3, height: 3)
                    
                    Text(word.meaning)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                        .lineLimit(1)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) {
            if !isLast {
                Rectangle()
                    .fill(Color.App.textSecondary.opacity(0.08))
                    .frame(height: 1)
                    .padding(.horizontal, 16)
            }
        }
    }
}
