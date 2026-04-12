import SwiftUI
import SwiftData
import UIKit

struct VocabWordListView: View {
    let lesson: Lesson
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var flashcardStates: [FlashcardState]

    @State private var searchText = ""
    @State private var sortOption = "vocab.sortNewest"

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
                VocabNavBar(
                    title: "vocab.inventory".localized(),
                    showBackButton: true,
                    onBack: { dismiss() }
                )

                ScrollView {
                    VStack(spacing: 20) {
                        // Search Bar
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(Color.App.textSecondary)
                            TextField("vocab.searchPlaceholder".localized(), text: $searchText)
                                .font(.bodyMD)
                        }
                        .padding(Spacing.sm)
                        .background(Color.Surface.containerLow)
                        .cornerRadius(CornerRadius.lg)

                        // Sort Header
                        HStack {
                            Text("\(filteredWords.count) ".localized()) + Text("vocab.wordCount".localized())
                                .font(.labelSM)
                                .foregroundColor(Color.App.textSecondary)
                            Spacer()
                            Menu {
                                Button("vocab.sortNewest".localized()) { sortOption = "vocab.sortNewest" }
                                Button("vocab.sortAZ".localized())      { sortOption = "vocab.sortAZ" }
                                Button("vocab.sortZA".localized())      { sortOption = "vocab.sortZA" }
                            } label: {
                                HStack(spacing: 4) {
                                    Text("vocab.sortBy".localized() + " \(sortOption.localized())")
                                        .font(.labelMD)
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 12, weight: .bold))
                                }
                                .foregroundColor(Color.App.vocabulary)
                            }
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
        .onAppear { ScreenLogger.log("VocabWordListView", details: lesson.title) }
    }
}

struct WordListItem: View {
    let item: VocabularyItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Text(item.word)
                    .font(.headlineMD)
                    .foregroundColor(Color.App.textPrimary)

                Spacer()

                Button(action: {
                    TextToSpeechService.shared.speak(item.word)
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }) {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 14))
                        .padding(8)
                        .background(Color.App.vocabularyContainer)
                        .foregroundColor(Color.App.vocabulary)
                        .cornerRadius(CornerRadius.lg)
                }
            }

            HStack(spacing: 8) {
                Text(item.ipa)
                    .font(.bodySM)
                    .foregroundColor(Color.App.textSecondary)

                Circle()
                    .fill(Color.App.textSecondary.opacity(0.5))
                    .frame(width: 4, height: 4)

                Text(item.meaning)
                    .font(.bodySM)
                    .foregroundColor(Color.App.textPrimary)
            }
        }
        .padding(16)
        .background(Color.Surface.card)
        .cornerRadius(CornerRadius.lg)
    }
}
