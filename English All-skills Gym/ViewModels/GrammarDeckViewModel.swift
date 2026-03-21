import SwiftUI
import SwiftData
import Combine

/// Quản lý danh sách Grammar Decks và tiến độ topics.
@MainActor
class GrammarDeckViewModel: ObservableObject {
    @Published var decks: [GrammarDeck] = []
    @Published var progressMap: [String: GrammarTopicProgress] = [:] // key: topicId

    private var modelContext: ModelContext?

    init() {}

    func loadDecks(context: ModelContext) {
        self.modelContext = context
        decks = GrammarDataLoader.shared.loadAllDecks()
        loadProgress()
    }

    /// Overload cho .onAppear khi modelContext đã set
    func loadDecks() {
        guard modelContext != nil else { return }
        decks = GrammarDataLoader.shared.loadAllDecks()
        loadProgress()
    }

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
