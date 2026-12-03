import Testing

@testable import ShoInk

struct RomajiConverterTests {
    @Test(arguments: [
        ("こもれび", "komorebi"), ("こかげ", "kokage"), ("かわぞい", "kawazoi"), ("さんろく", "sanroku"),
        ("おおきい", "ookii"), ("じんこう", "jinkou"), ("くうき", "kuuki"), ("つめたい", "tsumetai"),
        ("しずか", "shizuka"), ("かざん", "kazan"),
    ])
    func basicSyllables(kana: String, expected: String) {
        #expect(RomajiConverter.romaji(kana) == expected)
    }

    @Test(arguments: [
        ("きゃく", "kyaku"), ("しゅくだい", "shukudai"), ("ちょっと", "chotto"), ("じゃ", "ja"),
        ("ぎゅうにゅう", "gyuunyuu"),
    ])
    func youon(kana: String, expected: String) {
        #expect(RomajiConverter.romaji(kana) == expected)
    }

    @Test(arguments: [
        ("きって", "kitte"), ("がっこう", "gakkou"), ("いっしょ", "issho"), ("まっちゃ", "matcha"), ("あっ", "a"),
    ])
    func sokuon(kana: String, expected: String) {
        #expect(RomajiConverter.romaji(kana) == expected)
    }

    @Test(arguments: [("きんえん", "kin'en"), ("ほんや", "hon'ya"), ("こんにちは", "konnichiha"), ("さんぽ", "sanpo")])
    func syllabicN(kana: String, expected: String) {
        #expect(RomajiConverter.romaji(kana) == expected)
    }

    @Test(arguments: [
        ("コーヒー", "koohii"), ("ラーメン", "raamen"), ("ファイル", "fairu"), ("パーティー", "paatii"),
        ("ヴァイオリン", "vaiorin"), ("ぁ", "a"),
    ])
    func katakanaLongVowelsAndSmallVowels(kana: String, expected: String) {
        #expect(RomajiConverter.romaji(kana) == expected)
    }

    @Test func nonKanaPassesThrough() {
        #expect(RomajiConverter.romaji("友達") == "友達")
        #expect(RomajiConverter.romaji("けさ、えき。") == "kesa, eki.")
    }

    @Test func kanaDetection() {
        #expect(RomajiConverter.isKana("こもれび"))
        #expect(RomajiConverter.isKana("ラーメン"))
        #expect(!RomajiConverter.isKana("木漏れ日"))
        #expect(!RomajiConverter.isKana(""))
        #expect(RomajiConverter.hiragana("カタカナー") == "かたかなー")
    }
}
