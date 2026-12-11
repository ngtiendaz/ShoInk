import Foundation

/// Một đoạn chữ Nhật kèm cách đọc (furigana) — dùng cho furigana từng chữ của `Word`.
/// `reading == nil` với đoạn chỉ có kana (れ trong 木漏れ日). Từ đọc ghép (今朝 → けさ) là một đoạn.
/// View chuyển sang `FuriganaSegment` của DesignSystem.
struct ReadingSegment: Hashable, Sendable {
    let text: String
    let reading: String?

    init(_ text: String, reading: String? = nil) {
        self.text = text
        self.reading = reading
    }
}
