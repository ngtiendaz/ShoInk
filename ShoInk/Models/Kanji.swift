import Foundation

/// Một ký tự (kanji hoặc kana) kèm dữ liệu nét chữ KanjiVG.
struct Kanji: Identifiable, Hashable, Sendable {
    enum Kind: String, Hashable, Sendable {
        case kanji, hiragana, katakana
    }

    var id: String { character }
    let character: String
    let kind: Kind
    let strokeCount: Int
    /// Path SVG `d` từng nét theo thứ tự (viewBox 0 0 109 109). `nil` = chưa có dữ liệu nét.
    let strokes: [String]?
    let meanings: Localized<[String]>?
    let onyomi: [String]
    let kunyomi: [String]
    let jlpt: JLPTLevel?

    var hasStrokeData: Bool { strokes?.isEmpty == false }
}
