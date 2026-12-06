import Foundation
import Testing

@testable import ShoInk

/// MockData v3: 4 bộ từ; 木 山 人 đã thuộc, 川 駅 季節 đang học.
struct MockLearnRepositoryTests {
    private let database = MockDatabase()
    private var repository: MockLearnRepository { MockLearnRepository(database: database) }

    @Test func decksHaveEnoughExistingWords() async throws {
        let decks = try await repository.decks()
        #expect(decks.count == 4)
        for deck in decks {
            #expect(deck.wordIds.count >= QuizGenerator.optionCount)
            #expect(deck.wordIds.allSatisfy { database.words[$0] != nil })
            #expect(deck.title.current?.isEmpty == false)
        }
    }

    @Test func statusesDefaultToNew() async throws {
        let statuses = try await repository.statuses(for: ["w-ki", "w-kawa", "w-mizu"])
        #expect(statuses == ["w-ki": .known, "w-kawa": .learning, "w-mizu": .new])
    }

    @Test func recordAppliesStudyProgressRules() async throws {
        #expect(try await repository.record(.quizCorrect, for: "w-mizu", at: .now) == .learning)
        #expect(try await repository.record(.quizCorrect, for: "w-mizu", at: .now) == .known)
        #expect(try await repository.record(.flashcardStillLearning, for: "w-mizu", at: .now) == .learning)
        let statuses = try await repository.statuses(for: ["w-mizu"])
        #expect(statuses["w-mizu"] == .learning)
    }

    @Test func unknownIdsThrowNotFound() async {
        await #expect(throws: AppError.notFound) { try await repository.deck(id: "d-missing") }
        await #expect(throws: AppError.notFound) { try await repository.record(.flashcardKnow, for: "w-nope", at: .now) }
    }
}
