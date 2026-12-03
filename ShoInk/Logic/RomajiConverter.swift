import Foundation

/// Chuyển kana (hiragana/katakana) → romaji Hepburn, để hiện "kokage", "き · ki"… từ trường `reading`.
///
/// Quy ước (khớp dữ liệu hiện có, không dùng dấu macron):
/// - Âm ghép: きゃ → kya, しゅ → shu, ちょ → cho, ファ → fa, ティ → ti…
/// - Âm ngắt っ/ッ: gấp đôi phụ âm sau (きって → kitte; っち → tchi). っ cuối chuỗi bị bỏ.
/// - Trường âm ー: lặp nguyên âm trước (コーヒー → koohii). Kana kéo dài viết bằng chữ giữ nguyên (おおきい → ookii).
/// - ん trước nguyên âm hoặc y → n' (きんえん → kin'en, ほんや → hon'ya).
/// - Nguyên âm nhỏ đứng riêng (ぁ ぃ…) → a i…; は/へ luôn là ha/he (không biết vai trò trợ từ), を → o.
/// - Ký tự không phải kana giữ nguyên; 、。→ ", " ". " (cắt khoảng trắng cuối).
nonisolated enum RomajiConverter {
    /// Romaji của chuỗi kana. Ví dụ: `romaji("こもれび") == "komorebi"`.
    static func romaji(_ kana: String) -> String {
        let scalars = Array(hiragana(kana).unicodeScalars)
        var output = ""
        var geminate = false
        var index = 0

        while index < scalars.count {
            let current = String(scalars[index])

            if current == "っ" {
                geminate = true
                index += 1
                continue
            }

            if current == "ー" {
                if let vowel = output.last(where: { "aeiou".contains($0) }) { output.append(vowel) }
                index += 1
                continue
            }

            // Ưu tiên cặp 2 ký tự (きゃ, ふぁ…).
            var syllable: String?
            var length = 1
            if index + 1 < scalars.count, let pair = digraphs[current + String(scalars[index + 1])] {
                syllable = pair
                length = 2
            } else {
                syllable = monographs[current]
            }

            guard var romaji = syllable else {
                // Không phải kana: っ treo bị bỏ, ký tự giữ nguyên (dấu câu Nhật → ASCII).
                geminate = false
                output += punctuation[current] ?? current
                index += 1
                continue
            }

            if current == "ん" {
                // n' khi theo sau là nguyên âm hoặc hàng y (để không đọc nhầm な/にゃ).
                if index + 1 < scalars.count, let next = monographs[String(scalars[index + 1])],
                    let first = next.first, "aeiouy".contains(first)
                {
                    romaji = "n'"
                }
            }

            if geminate {
                geminate = false
                if romaji.hasPrefix("ch") {
                    romaji = "t" + romaji
                } else if let first = romaji.first, !"aeioun".contains(first) {
                    romaji = String(first) + romaji
                }
            }

            output += romaji
            index += length
        }
        return output.trimmingCharacters(in: .whitespaces)
    }

    /// Katakana → hiragana (ァ…ヶ dời về ぁ…ゖ); ー và ký tự khác giữ nguyên.
    static func hiragana(_ text: String) -> String {
        var scalars = String.UnicodeScalarView()
        for scalar in text.unicodeScalars {
            if (0x30A1...0x30F6).contains(scalar.value), let shifted = Unicode.Scalar(scalar.value - 0x60) {
                scalars.append(shifted)
            } else {
                scalars.append(scalar)
            }
        }
        return String(scalars)
    }

    /// `true` nếu mọi ký tự là kana (hiragana, katakana, ー).
    static func isKana(_ text: String) -> Bool {
        !text.isEmpty
            && text.unicodeScalars.allSatisfy { (0x3041...0x3096).contains($0.value) || (0x30A1...0x30FC).contains($0.value) }
    }

    // MARK: - Bảng

    private static let monographs: [String: String] = [
        "あ": "a", "い": "i", "う": "u", "え": "e", "お": "o",
        "か": "ka", "き": "ki", "く": "ku", "け": "ke", "こ": "ko",
        "が": "ga", "ぎ": "gi", "ぐ": "gu", "げ": "ge", "ご": "go",
        "さ": "sa", "し": "shi", "す": "su", "せ": "se", "そ": "so",
        "ざ": "za", "じ": "ji", "ず": "zu", "ぜ": "ze", "ぞ": "zo",
        "た": "ta", "ち": "chi", "つ": "tsu", "て": "te", "と": "to",
        "だ": "da", "ぢ": "ji", "づ": "zu", "で": "de", "ど": "do",
        "な": "na", "に": "ni", "ぬ": "nu", "ね": "ne", "の": "no",
        "は": "ha", "ひ": "hi", "ふ": "fu", "へ": "he", "ほ": "ho",
        "ば": "ba", "び": "bi", "ぶ": "bu", "べ": "be", "ぼ": "bo",
        "ぱ": "pa", "ぴ": "pi", "ぷ": "pu", "ぺ": "pe", "ぽ": "po",
        "ま": "ma", "み": "mi", "む": "mu", "め": "me", "も": "mo",
        "や": "ya", "ゆ": "yu", "よ": "yo",
        "ら": "ra", "り": "ri", "る": "ru", "れ": "re", "ろ": "ro",
        "わ": "wa", "ゐ": "i", "ゑ": "e", "を": "o", "ん": "n",
        "ゔ": "vu",
        "ぁ": "a", "ぃ": "i", "ぅ": "u", "ぇ": "e", "ぉ": "o",
        "ゃ": "ya", "ゅ": "yu", "ょ": "yo", "ゎ": "wa", "ゕ": "ka", "ゖ": "ke",
    ]

    private static let digraphs: [String: String] = {
        var table: [String: String] = [:]
        // Hàng -i + ゃゅょ.
        let youon: [(String, String)] = [
            ("き", "ky"), ("ぎ", "gy"), ("に", "ny"), ("ひ", "hy"), ("び", "by"), ("ぴ", "py"),
            ("み", "my"), ("り", "ry"), ("し", "sh"), ("じ", "j"), ("ち", "ch"), ("ぢ", "j"),
        ]
        for (kana, stem) in youon {
            table[kana + "ゃ"] = stem + "a"
            table[kana + "ゅ"] = stem + "u"
            table[kana + "ょ"] = stem + "o"
        }
        // Âm mở rộng (chủ yếu từ ngoại lai katakana).
        let extended: [String: String] = [
            "しぇ": "she", "じぇ": "je", "ちぇ": "che",
            "てぃ": "ti", "でぃ": "di", "とぅ": "tu", "どぅ": "du", "てゅ": "tyu", "でゅ": "dyu",
            "つぁ": "tsa", "つぃ": "tsi", "つぇ": "tse", "つぉ": "tso",
            "ふぁ": "fa", "ふぃ": "fi", "ふぇ": "fe", "ふぉ": "fo", "ふゅ": "fyu",
            "うぃ": "wi", "うぇ": "we", "うぉ": "wo",
            "ゔぁ": "va", "ゔぃ": "vi", "ゔぇ": "ve", "ゔぉ": "vo",
            "いぇ": "ye", "くぁ": "kwa", "ぐぁ": "gwa",
        ]
        table.merge(extended) { $1 }
        return table
    }()

    private static let punctuation: [String: String] = [
        "、": ", ", "。": ". ", "・": " ", "「": "\"", "」": "\"", "！": "!", "？": "?", "　": " ",
    ]
}
