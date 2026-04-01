// English All-skills Gym/Scoring/VocabSRSService.swift

import Foundation
import SwiftData

@MainActor
final class VocabSRSService {
    static let shared = VocabSRSService()

    private init() {}

    /// Updates FlashcardState using SM-2 algorithm.
    /// - Parameters:
    ///   - state: the FlashcardState to update (fetched or newly created)
    ///   - isCorrect: true = pass (Know), false = fail (Don't Know)
    func updateState(_ state: FlashcardState, isCorrect: Bool) {
        state.totalReviews += 1
        state.lastReviewDate = Date()

        if isCorrect {
            state.totalCorrect += 1
            state.successfulReps += 1
            state.repetition += 1

            switch state.repetition {
            case 1:
                state.interval = 1
            case 2:
                state.interval = 3
            default:
                state.interval = Int(Double(state.interval) * state.easeFactor)
            }
            state.easeFactor = min(2.5, state.easeFactor + 0.15)
        } else {
            // Fail: reset repetition as well (fixes bug)
            state.repetition = 0
            state.successfulReps = 0
            state.interval = 1
            state.easeFactor = max(1.3, state.easeFactor - 0.20)
        }
    }

    /// Applies graduation logic and schedules next review date.
    /// Call after updateState.
    func finalizeState(_ state: FlashcardState, masteryThreshold: Int) {
        state.updateStatus(masteryThreshold: masteryThreshold)
        state.nextReviewDate = Calendar.current.date(
            byAdding: .day,
            value: state.interval,
            to: Date()
        ) ?? Date()
    }

    /// Gets or creates FlashcardState for a wordId within a lesson.
    func getOrCreateState(
        wordId: String,
        lessonId: String,
        modelContext: ModelContext
    ) -> FlashcardState {
        let descriptor = FetchDescriptor<FlashcardState>(
            predicate: #Predicate { $0.wordId == wordId }
        )
        let states = try? modelContext.fetch(descriptor)

        if let existing = states?.first {
            return existing
        }

        let newState = FlashcardState(wordId: wordId, deckId: lessonId)
        newState.firstLearnedDate = Date()
        modelContext.insert(newState)
        return newState
    }
}
