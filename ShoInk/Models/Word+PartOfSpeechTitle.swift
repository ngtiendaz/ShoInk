import Foundation

extension Word {
    /// Loại từ đã bản địa hoá ("noun", "godan verb") — `partOfSpeech` trong data là mã tiếng Anh.
    var partOfSpeechTitle: LocalizedStringResource {
        switch partOfSpeech {
        case "noun": LocalizedStringResource("noun", comment: "Part of speech")
        case "pronoun": LocalizedStringResource("pronoun", comment: "Part of speech")
        case "godan verb": LocalizedStringResource("godan verb", comment: "Part of speech: 五段動詞")
        case "ichidan verb": LocalizedStringResource("ichidan verb", comment: "Part of speech: 一段動詞")
        case "suru verb": LocalizedStringResource("suru verb", comment: "Part of speech: する動詞")
        case "verb": LocalizedStringResource("verb", comment: "Part of speech")
        case "i-adjective": LocalizedStringResource("i-adjective", comment: "Part of speech: い形容詞")
        case "na-adjective": LocalizedStringResource("na-adjective", comment: "Part of speech: な形容詞")
        case "adverb": LocalizedStringResource("adverb", comment: "Part of speech")
        case "expression": LocalizedStringResource("expression", comment: "Part of speech")
        // Mã lạ: tra động theo chính mã (không sinh key rác trong String Catalog).
        default: LocalizedStringResource(String.LocalizationValue(partOfSpeech))
        }
    }
}
