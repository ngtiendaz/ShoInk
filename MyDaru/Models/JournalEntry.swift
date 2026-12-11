import Foundation

/// Một bài nhật ký: câu người dùng viết + bản dịch tiếng Nhật có furigana.
struct JournalEntry: Identifiable, Hashable, Sendable {
    let id: String
    let date: Date
    /// Ngôn ngữ người dùng viết (hiện là "en").
    let sourceLanguage: String
    /// Cấp JLPT dùng khi dịch.
    let level: JLPTLevel
    let sourceText: String
    let tokens: [JournalToken]
    var vocabulary: [JournalWord]
    var addedToReview: Bool
    /// Đã chép tay cả câu → đóng dấu 書.
    var copiedByHand: Bool
    var copiedAt: Date?

    /// Câu tiếng Nhật đầy đủ (ghép các token).
    var japaneseText: String { tokens.map(\.text).joined() }
    /// Cả câu bằng kana (furigana thay cho kanji) — TTS đọc trường này.
    var reading: String { tokens.map { $0.reading ?? $0.text }.joined() }
    /// Romaji của cả câu (từ `reading`).
    var romaji: String { RomajiConverter.romaji(reading) }
    var selectedWords: [JournalWord] { vocabulary.filter(\.isSelected) }
}

/// Một đoạn của câu tiếng Nhật; `reading` là furigana (chỉ có ở đoạn chứa kanji).
struct JournalToken: Hashable, Sendable {
    let text: String
    let reading: String?
}

/// Từ xuất hiện trong bài, người dùng có thể chọn để thêm vào ôn tập.
struct JournalWord: Hashable, Sendable, Identifiable {
    var id: String { written }
    /// Từ tương ứng trong dữ liệu đóng gói (nếu có) — cần có để thêm vào ôn tập.
    let wordId: Word.ID?
    let written: String
    let reading: String
    let meanings: Localized<[String]>
    var isSelected: Bool
}
