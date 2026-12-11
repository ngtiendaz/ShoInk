import Foundation

final class MockLearnRepository: LearnRepository {
    private let database: MockDatabase

    init(database: MockDatabase) {
        self.database = database
    }

    func decks() async throws -> [Deck] {
        database.decks
    }

    func deck(id: Deck.ID) async throws -> Deck {
        guard let deck = database.decks.first(where: { $0.id == id }) else { throw AppError.notFound }
        return deck
    }

    func chapters(level: JLPTLevel) async throws -> [Chapter] {
        database.chapters.filter { $0.level == level }.sorted { $0.number < $1.number }
    }

    func completedLessonIds() async throws -> Set<Lesson.ID> {
        database.completedLessonIds
    }

    func statuses(for wordIds: [Word.ID]) async throws -> [Word.ID: StudyStatus] {
        Dictionary(
            wordIds.map { ($0, database.studyProgress[$0]?.status ?? .new) },
            uniquingKeysWith: { first, _ in first })
    }

    func lastStudied(for wordIds: [Word.ID]) async throws -> [Word.ID: Date] {
        Dictionary(
            wordIds.compactMap { id in database.studyProgress[id].map { (id, $0.updatedAt) } },
            uniquingKeysWith: { first, _ in first })
    }

    func record(_ outcome: StudyOutcome, for wordId: Word.ID, at date: Date) async throws -> StudyStatus {
        guard database.words[wordId] != nil else { throw AppError.notFound }
        let current = database.studyProgress[wordId]?.status ?? .new
        let status = StudyProgress.next(current, after: outcome)
        database.studyProgress[wordId] = MockDatabase.StudyRecord(status: status, updatedAt: date)
        return status
    }
}
