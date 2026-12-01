import Foundation

/// Một từ vựng (từ của ngày, thẻ ôn, từ trong nhật ký).
struct Word: Identifiable, Hashable, Sendable {
    let id: String
    let written: String
    /// Cách đọc bằng kana — TTS luôn đọc trường này.
    let reading: String
    let romaji: String
    let partOfSpeech: String
    let jlpt: JLPTLevel
    let meanings: Localized<[String]>
    /// Các ký tự của `written`, theo thứ tự.
    let characters: [String]
    let examples: [ExampleSentence]
}

struct ExampleSentence: Hashable, Sendable {
    let text: String
    /// Đoạn trong `text` cần tô màu (chính là từ đang học).
    let highlight: String
    let translation: Localized<String>
}
