import Foundation

/// Một bài Daily Reading (PIVOT_PLAN §5.1): bài đọc ngắn theo cấp JLPT. Phase 3 lấy từ BE + cache;
/// hiện là dữ liệu giả trong `MockReadingRepository`.
struct DailyReading: Identifiable, Hashable, Sendable {
    typealias ID = String

    let id: ID
    /// Tiêu đề tiếng Nhật ("朝ごはん") — dữ liệu, không dịch.
    let title: String
    /// Một chữ đại diện cho ảnh thu nhỏ ("朝").
    let glyph: String
    let level: JLPTLevel
    /// Tên tiếng Anh / theo ngôn ngữ app ("My breakfast").
    let subtitle: Localized<String>
    let sentenceCount: Int
}
