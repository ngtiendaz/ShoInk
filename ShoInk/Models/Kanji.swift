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

    /// Cách đọc chính để hiện cạnh chữ ("き"): kana = chính nó; kanji = kun đầu tiên, rồi on đầu tiên.
    /// Bỏ phần okurigana sau "." (も.れる → も) và dấu "-" của tiền/hậu tố. Rỗng nếu không có.
    var primaryReading: String {
        guard kind == .kanji else { return character }
        let reading = kunyomi.first ?? onyomi.first ?? ""
        let stem = reading.split(separator: ".").first.map(String.init) ?? reading
        return stem.replacingOccurrences(of: "-", with: "")
    }

    /// Romaji của `primaryReading` ("ki") — hiện "き · ki" ở màn Writing.
    var primaryReadingRomaji: String { RomajiConverter.romaji(primaryReading) }
}
