import Foundation
import SwiftUI
import SwiftData
import Combine

/// Grammar deck list + progress tracking.
/// ✅ Converted: ObservableObject → @Observable (Priority 1)
@Observable @MainActor
final class GrammarDeckViewModel {

    // MARK: - State

    var decks: [GrammarDeck] = []
    var progressMap: [String: GrammarTopicProgress] = [:]

    // MARK: - Private

    private var modelContext: ModelContext?

    // MARK: - Init

    init() {}

    // MARK: - Data Loading

    /// Gọi từ .onAppear khi modelContext đã sẵn sàng.
    func loadDecks(context: ModelContext) {
        self.modelContext = context
        decks = GrammarDataLoader.shared.loadAllDecks()
        loadProgress()
    }

    /// Overload an toàn khi gọi lại sau khi context đã set.
    func loadDecks() {
        guard modelContext != nil else { return }
        decks = GrammarDataLoader.shared.loadAllDecks()
        loadProgress()
    }

    // MARK: - Query Helpers

    private func loadProgress() {
        guard let ctx = modelContext else { return }
        let descriptor = FetchDescriptor<GrammarTopicProgress>()
        let all = (try? ctx.fetch(descriptor)) ?? []
        progressMap = Dictionary(uniqueKeysWithValues: all.map { ($0.topicId, $0) })
    }

    func progress(for topic: GrammarTopic) -> GrammarTopicProgress? {
        progressMap[topic.id]
    }

    func completedCount(in deck: GrammarDeck) -> Int {
        deck.topics.filter { progressMap[$0.id]?.isCompleted == true }.count
    }
}
