@testable import MyDaru

/// Từ giả cho test Learn (không phụ thuộc MockData.json).
enum LearnTestWords {
    static func word(
        _ id: String, _ written: String, _ reading: String, _ meaning: String, pos: String = "noun",
        jlpt: JLPTLevel = .n5
    ) -> Word {
        Word(
            id: id, written: written, reading: reading,
            furigana: Word.fallbackFurigana(written: written, reading: reading), partOfSpeech: pos, jlpt: jlpt,
            meanings: Localized(["en": [meaning]]), characters: written.map(String.init), examples: [])
    }

    static let ki = word("ki", "木", "き", "tree")
    static let kokage = word("kokage", "木陰", "こかげ", "shade of a tree", jlpt: .n2)
    static let komorebi = word("komorebi", "木漏れ日", "こもれび", "sunlight through leaves", jlpt: .n2)
    static let yama = word("yama", "山", "やま", "mountain")
    static let kawa = word("kawa", "川", "かわ", "river")
    static let mizu = word("mizu", "水", "みず", "water")
    static let aruku = word("aruku", "歩く", "あるく", "to walk", pos: "godan verb")
    static let ookii = word("ookii", "大きい", "おおきい", "big", pos: "i-adjective")
    static let tsumetai = word("tsumetai", "冷たい", "つめたい", "cold", pos: "i-adjective", jlpt: .n4)
    /// Từ toàn kana — không có câu hỏi cách đọc.
    static let kirei = word("kirei", "きれい", "きれい", "pretty", pos: "na-adjective")

    static let all = [ki, kokage, komorebi, yama, kawa, mizu, aruku, ookii, tsumetai, kirei]
}
