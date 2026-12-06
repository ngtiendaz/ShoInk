import Foundation

final class MockWordRepository: WordRepository {
    private let database: MockDatabase

    init(database: MockDatabase) {
        self.database = database
    }

    func word(id: Word.ID) async throws -> Word {
        guard let word = database.words[id] else { throw AppError.notFound }
        return word
    }

    func words(ids: [Word.ID]) async throws -> [Word] {
        ids.compactMap { database.words[$0] }
    }

    func allWords() async throws -> [Word] {
        database.words.values.sorted { $0.id < $1.id }
    }

    func characters(_ characters: [String]) async throws -> [Kanji] {
        characters.map { character in
            database.characters[character]
                ?? Kanji(
                    character: character, kind: .kanji, strokeCount: 0, strokes: nil, meanings: nil, onyomi: [],
                    kunyomi: [], jlpt: nil)
        }
    }

    func search(_ query: String, limit: Int) async throws -> [Word] {
        WordSearch.search(Array(database.words.values), query: query, limit: limit)
    }
}
