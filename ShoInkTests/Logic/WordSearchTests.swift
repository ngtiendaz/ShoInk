import Foundation
import Testing

@testable import ShoInk

struct WordSearchTests {
    private static func word(
        _ id: String, _ written: String, _ reading: String, _ meanings: [String], jlpt: JLPTLevel = .n5,
        vi: [String]? = nil
    ) -> Word {
        var values = ["en": meanings]
        if let vi { values["vi"] = vi }
        return Word(
            id: id, written: written, reading: reading,
            furigana: Word.fallbackFurigana(written: written, reading: reading), partOfSpeech: "noun", jlpt: jlpt,
            meanings: Localized(values), characters: written.map(String.init), examples: [])
    }

    private static let words = [
        word("w-ki", "木", "き", ["tree", "wood"]),
        word("w-komorebi", "木漏れ日", "こもれび", ["sunlight filtering through the leaves"], jlpt: .n1),
        word("w-kokage", "木陰", "こかげ", ["shade of a tree"], jlpt: .n2),
        word("w-aruku", "歩く", "あるく", ["to walk"]),
        word("w-tsumetai", "冷たい", "つめたい", ["cold (to the touch)"], jlpt: .n4),
        word("w-kisetsu", "季節", "きせつ", ["season"], jlpt: .n4),
        word("w-kawa", "川", "かわ", ["river"], vi: ["sông"]),
    ]

    private func ids(_ query: String, limit: Int = 10) -> [String] {
        WordSearch.search(Self.words, query: query, limit: limit).map(\.id)
    }

    @Test func englishExactMeaningComesFirst() {
        // "tree" trùng hẳn nghĩa của 木; 木陰 chỉ chứa "tree" trong cụm.
        #expect(ids("tree") == ["w-ki", "w-kokage"])
    }

    @Test func isCaseAndWhitespaceInsensitive() {
        #expect(ids("  TREE ").first == "w-ki")
    }

    @Test func verbMatchesWithoutInfinitiveTo() {
        #expect(ids("walk") == ["w-aruku"])
    }

    @Test func parentheticalIsIgnoredForExactMatch() {
        #expect(ids("cold") == ["w-tsumetai"])
    }

    @Test func wordPrefixMatches() {
        #expect(ids("sun") == ["w-komorebi"])
        #expect(ids("riv") == ["w-kawa"])
    }

    @Test func substringInsideWordMatchesLast() {
        #expect(ids("ason") == ["w-kisetsu"])
    }

    @Test func japaneseKanaAndKanji() {
        #expect(ids("き").first == "w-ki")
        #expect(ids("木").first == "w-ki")
        #expect(ids("こもれび") == ["w-komorebi"])
        // Katakana gõ vào được đổi về hiragana.
        #expect(ids("コモレビ") == ["w-komorebi"])
    }

    @Test func romaji() {
        #expect(ids("komorebi") == ["w-komorebi"])
        #expect(ids("aruku") == ["w-aruku"])
    }

    @Test func otherLanguageMeaningsAreSearchedToo() {
        #expect(ids("song") == ["w-kawa"])
    }

    @Test func emptyOrTooShortLatinQueryReturnsNothing() {
        #expect(ids("").isEmpty)
        #expect(ids("   ").isEmpty)
        #expect(ids("t").isEmpty)
    }

    @Test func noMatchReturnsEmpty() {
        #expect(ids("volcano").isEmpty)
    }

    @Test func respectsLimit() {
        #expect(ids("tree", limit: 1) == ["w-ki"])
    }
}
