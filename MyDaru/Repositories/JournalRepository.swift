import Foundation

/// Nhật ký (Phase 2: SwiftData + CloudKit; dịch qua serverless ở Phase 3).
protocol JournalRepository: Sendable {
    /// Mới nhất trước.
    func entries() async throws -> [JournalEntry]
    func entry(id: JournalEntry.ID) async throws -> JournalEntry
    /// Dịch câu người dùng viết sang tiếng Nhật theo cấp JLPT, lưu thành bài mới.
    func translate(_ text: String, level: JLPTLevel, sourceLanguage: String) async throws -> JournalEntry
    @discardableResult
    func setWordSelected(_ isSelected: Bool, word: JournalWord.ID, in entryId: JournalEntry.ID) async throws
        -> JournalEntry
    @discardableResult
    func markAddedToReview(_ entryId: JournalEntry.ID) async throws -> JournalEntry
    @discardableResult
    func markCopiedByHand(_ entryId: JournalEntry.ID, at date: Date) async throws -> JournalEntry
}
