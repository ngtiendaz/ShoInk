import Foundation

/// Bộ từ (nội dung đóng gói, chỉ đọc) + trạng thái học từng từ ở tab Learn (Phase 2: SwiftData + CloudKit).
protocol LearnRepository: Sendable {
    func decks() async throws -> [Deck]
    func deck(id: Deck.ID) async throws -> Deck
    /// Lộ trình của một cấp: các chương theo thứ tự (`number`), mỗi chương các bài theo thứ tự.
    func chapters(level: JLPTLevel) async throws -> [Chapter]
    /// Bài đã học xong ở lộ trình (Phase 2: SwiftData + CloudKit).
    func completedLessonIds() async throws -> Set<Lesson.ID>
    /// Trạng thái học của từng từ; từ chưa có bản ghi là `.new`. Luôn có đủ khoá cho mọi id truyền vào.
    func statuses(for wordIds: [Word.ID]) async throws -> [Word.ID: StudyStatus]
    /// Lần học gần nhất của các từ đã học (từ chưa học không có khoá) — Daily › Recent.
    func lastStudied(for wordIds: [Word.ID]) async throws -> [Word.ID: Date]
    /// Ghi một kết quả học (luật `Logic/StudyProgress`), trả trạng thái mới.
    @discardableResult
    func record(_ outcome: StudyOutcome, for wordId: Word.ID, at date: Date) async throws -> StudyStatus
}
