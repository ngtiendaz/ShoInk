import Foundation

final class MockPhraseRepository: PhraseRepository {
    private let database: MockDatabase

    init(database: MockDatabase) {
        self.database = database
    }

    func phrase(id: Phrase.ID) async throws -> Phrase {
        guard let phrase = database.phrases.first(where: { $0.id == id }) else { throw AppError.notFound }
        return phrase
    }

    func phrases() async throws -> [Phrase] {
        database.phrases
    }
}
