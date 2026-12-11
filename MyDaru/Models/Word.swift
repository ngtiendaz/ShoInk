import Foundation

/// Một từ vựng (từ của ngày, thẻ ôn, từ trong nhật ký).
struct Word: Identifiable, Hashable, Sendable {
    let id: String
    let written: String
    /// Cách đọc bằng kana — TTS luôn đọc trường này.
    let reading: String
    /// Furigana từng chữ (木/こ 漏/も れ 日/び). Ghép `text` = `written`, ghép `reading ?? text` = `reading`.
    let furigana: [ReadingSegment]
    let partOfSpeech: String
    let jlpt: JLPTLevel
    let meanings: Localized<[String]>
    /// Các ký tự của `written`, theo thứ tự.
    let characters: [String]
    let examples: [ExampleSentence]

    /// Romaji Hepburn tính từ `reading` ("komorebi").
    var romaji: String { RomajiConverter.romaji(reading) }

    /// Furigana khi dữ liệu không có `furigana`: cả từ một đoạn; từ toàn kana thì không có cách đọc.
    static func fallbackFurigana(written: String, reading: String) -> [ReadingSegment] {
        [ReadingSegment(written, reading: written == reading || RomajiConverter.isKana(written) ? nil : reading)]
    }
}

struct ExampleSentence: Hashable, Sendable {
    let text: String
    /// Đoạn trong `text` cần tô màu (chính là từ đang học).
    let highlight: String
    let translation: Localized<String>
}
