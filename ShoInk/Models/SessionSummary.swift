import Foundation

/// Một ngày đã học (lịch sử). Ngày không có bản ghi = bỏ lỡ.
struct SessionSummary: Identifiable, Hashable, Sendable {
    var id: Date { date }
    /// Đầu ngày (theo lịch người dùng).
    let date: Date
    let wordId: Word.ID
    let phraseId: Phrase.ID
    let minutes: Int
    let charactersWritten: Int
    let wordsReviewed: Int
    let strokeAccuracy: Double
    /// Hoàn thành đủ 4 bước → được con dấu.
    let sealEarned: Bool
}
