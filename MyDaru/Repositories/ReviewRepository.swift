import Foundation

/// Thẻ ôn SRS của người dùng (Phase 2: SwiftData + CloudKit).
protocol ReviewRepository: Sendable {
    func allCards() async throws -> [ReviewCard]
    /// Thẻ đến hạn tính đến cuối ngày `date`, quá hạn trước.
    func dueCards(on date: Date) async throws -> [ReviewCard]
    /// Khoảng thời gian tới lần ôn sau cho từng mức đánh giá (hiện dưới nút Again/Hard/Good/Easy).
    func nextIntervals(for cardId: ReviewCard.ID) async throws -> [ReviewRating: TimeInterval]
    @discardableResult
    func rate(cardId: ReviewCard.ID, rating: ReviewRating, strokeAccuracy: Double?, at date: Date) async throws
        -> ReviewCard
    /// Thêm từ vào ôn tập (bỏ qua từ đã có). Trả về các thẻ mới tạo.
    @discardableResult
    func addWords(_ wordIds: [Word.ID], source: ReviewCard.Source) async throws -> [ReviewCard]
    func removeWord(_ wordId: Word.ID) async throws
    func containsWord(_ wordId: Word.ID) async throws -> Bool
}
