import Foundation

/// Service load và cache GrammarDeck từ bundle JSON.
/// Offline-only, zero-server.
final class GrammarDataLoader {

    static let shared = GrammarDataLoader()
    private init() {}

    private var cache: [String: GrammarDeck] = [:]

    /// Load deck với tên file (không cần đuôi .json).
    /// Ví dụ: `loadDeck(named: "GrammarDeck_Tenses")`
    func loadDeck(named fileName: String) -> GrammarDeck? {
        if let cached = cache[fileName] { return cached }

        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("❌ [GrammarDataLoader] Không tìm thấy \(fileName).json trong bundle.")
            return nil
        }

        let decoder = JSONDecoder()
        do {
            let deck = try decoder.decode(GrammarDeck.self, from: data)
            cache[fileName] = deck
            print("✅ [GrammarDataLoader] Loaded deck '\(deck.title)' — \(deck.topics.count) topics")
            return deck
        } catch {
            print("❌ [GrammarDataLoader] Decode lỗi \(fileName): \(error)")
            return nil
        }
    }

    /// Load tất cả decks có tên bắt đầu bằng "GrammarDeck_"
    func loadAllDecks() -> [GrammarDeck] {
        let deckFileNames = [
            "GrammarDeck_Tenses",
            "GrammarDeck_Conditionals",
        ]
        return deckFileNames.compactMap { loadDeck(named: $0) }
    }
}
