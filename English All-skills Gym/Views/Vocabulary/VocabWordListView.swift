import SwiftUI
import SwiftData

struct VocabWordListView: View {
    let lesson: Lesson
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var flashcardStates: [FlashcardState]
    
    @State private var searchText = ""
    
    var words: [VocabularyItem] {
        lesson.content.vocabulary ?? []
    }
    
    var filteredWords: [VocabularyItem] {
        if searchText.isEmpty {
            return words
        } else {
            return words.filter { $0.word.lowercased().contains(searchText.lowercased()) || $0.meaning.lowercased().contains(searchText.lowercased()) }
        }
    }
    
    var body: some View {
        ZStack {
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
                    Text("Inventory")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color.App.textPrimary)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Search Bar
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(Color.App.textSecondary)
                            TextField("Search words or meanings", text: $searchText)
                                .font(.system(size: 16))
                        }
                        .padding(12)
                        .background(Color.black.opacity(0.05))
                        .cornerRadius(12)
                        
                        // Sort Header
                        HStack {
                            Text("\(filteredWords.count) words")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.App.textSecondary)
                            Spacer()
                            Text("Sort: Newest")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color.App.accentBlue)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color.App.accentBlue)
                        }
                        
                        // List
                        LazyVStack(spacing: 12) {
                            ForEach(filteredWords) { item in
                                WordListItem(item: item)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct WordListItem: View {
    let item: VocabularyItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Text(item.word)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                
                Spacer()
                
                HStack(spacing: 16) {
                    Button(action: {}) {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 14))
                            .padding(8)
                            .background(Color.App.vocabulary.opacity(0.1))
                            .foregroundColor(Color.App.vocabulary)
                            .cornerRadius(8)
                    }
                }
            }
            
            HStack(spacing: 8) {
                Text(item.ipa)
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(Color.App.textSecondary)
                
                Circle()
                    .fill(Color.App.textSecondary.opacity(0.5))
                    .frame(width: 4, height: 4)
                
                Text(item.meaning)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color.App.textPrimary)
            }
        }
        .padding(16)
        .background(Color.App.surface)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
}
