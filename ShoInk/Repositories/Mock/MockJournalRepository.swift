import Foundation

/// Dịch giả lập: luôn trả `mockBehavior.translateResult` sau một khoảng trễ.
final class MockJournalRepository: JournalRepository {
    private let database: MockDatabase

    init(database: MockDatabase) {
        self.database = database
    }

    func entries() async throws -> [JournalEntry] {
        database.journalEntries.sorted { $0.date > $1.date }
    }

    func entry(id: JournalEntry.ID) async throws -> JournalEntry {
        guard let entry = database.journalEntries.first(where: { $0.id == id }) else { throw AppError.notFound }
        return entry
    }

    func translate(_ text: String, level: JLPTLevel, sourceLanguage: String) async throws -> JournalEntry {
        try await Task.sleep(for: database.translateDelay)
        let template = database.translationTemplate
        let entry = JournalEntry(
            id: "j-\(UUID().uuidString.prefix(8))", date: .now, sourceLanguage: sourceLanguage, level: level,
            sourceText: text.trimmingCharacters(in: .whitespacesAndNewlines), tokens: template.tokens,
            vocabulary: template.vocabulary, addedToReview: false, copiedByHand: false, copiedAt: nil)
        database.journalEntries.insert(entry, at: 0)
        return entry
    }

    func setWordSelected(_ isSelected: Bool, word: JournalWord.ID, in entryId: JournalEntry.ID) async throws
        -> JournalEntry
    {
        try update(entryId) { entry in
            guard let index = entry.vocabulary.firstIndex(where: { $0.id == word }) else { return }
            entry.vocabulary[index].isSelected = isSelected
        }
    }

    func markAddedToReview(_ entryId: JournalEntry.ID) async throws -> JournalEntry {
        try update(entryId) { $0.addedToReview = true }
    }

    func markCopiedByHand(_ entryId: JournalEntry.ID, at date: Date) async throws -> JournalEntry {
        try update(entryId) { entry in
            entry.copiedByHand = true
            entry.copiedAt = date
        }
    }

    private func update(_ entryId: JournalEntry.ID, _ change: (inout JournalEntry) -> Void) throws -> JournalEntry {
        guard let index = database.journalEntries.firstIndex(where: { $0.id == entryId }) else {
            throw AppError.notFound
        }
        change(&database.journalEntries[index])
        return database.journalEntries[index]
    }
}
