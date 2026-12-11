import Foundation

/// Một bộ từ ở tab Learn (vd. 自然 Nature). Nội dung đóng gói, chỉ đọc — `LEARN_PLAN.md` §6.
struct Deck: Identifiable, Hashable, Sendable {
    let id: String
    /// Tên tiếng Nhật (自然) — dữ liệu, không dịch.
    let japanese: String
    let title: Localized<String>
    let summary: Localized<String>
    /// Các từ trong bộ, theo thứ tự hiển thị.
    let wordIds: [Word.ID]
}
