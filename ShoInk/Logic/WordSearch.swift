import Foundation

/// Tra từ trong kho từ đóng gói (Notebook › Search): gõ tiếng Anh (hoặc nghĩa ở ngôn ngữ khác),
/// kana, kanji hay romaji → các từ tiếng Nhật khớp nhất, xếp theo độ khớp.
///
/// Độ khớp (nhỏ = tốt hơn):
/// - 0: trùng hẳn (nghĩa "tree", nghĩa bỏ "to " của động từ "walk" ↔ "to walk", chữ viết, kana, romaji).
/// - 1: một từ trong nghĩa bắt đầu bằng chuỗi gõ ("riv" → "river"); chữ viết / kana bắt đầu bằng chuỗi gõ.
/// - 2: romaji bắt đầu bằng chuỗi gõ; chữ viết / kana chứa chuỗi gõ.
/// - 3: nghĩa chứa chuỗi gõ ở giữa từ ("ason" → "season").
enum WordSearch {
    /// Chuỗi gõ ngắn hơn số này (sau khi chuẩn hoá) không tìm, trừ khi là chữ Nhật.
    static let minimumLatinQueryLength = 2

    static func search(_ words: [Word], query: String, limit: Int) -> [Word] {
        let needle = normalize(query)
        guard !needle.isEmpty, limit > 0 else { return [] }
        if !containsJapanese(needle), needle.count < minimumLatinQueryLength { return [] }

        let scored: [(word: Word, score: Int)] = words.compactMap { word in
            score(word, needle: needle).map { (word, $0) }
        }
        return
            scored
            .sorted { lhs, rhs in
                if lhs.score != rhs.score { return lhs.score < rhs.score }
                if lhs.word.jlpt != rhs.word.jlpt { return lhs.word.jlpt.difficulty < rhs.word.jlpt.difficulty }
                if lhs.word.written.count != rhs.word.written.count {
                    return lhs.word.written.count < rhs.word.written.count
                }
                return lhs.word.id < rhs.word.id
            }
            .prefix(limit)
            .map(\.word)
    }

    /// Độ khớp của `word` với chuỗi đã chuẩn hoá; `nil` = không khớp.
    static func score(_ word: Word, needle: String) -> Int? {
        var best: Int?
        func consider(_ value: Int) { best = min(best ?? value, value) }

        // Chữ Nhật: so cả chữ viết và kana (katakana gõ vào được đổi về hiragana).
        let written = normalize(word.written)
        let reading = normalize(word.reading)
        for text in [written, reading] {
            if text == needle {
                consider(0)
            } else if text.hasPrefix(needle) {
                consider(1)
            } else if text.contains(needle) {
                consider(2)
            }
        }

        // Romaji: "komorebi", gõ không dấu cách.
        let romaji = normalize(word.romaji).replacingOccurrences(of: " ", with: "")
        let compactNeedle = needle.replacingOccurrences(of: " ", with: "")
        if !compactNeedle.isEmpty {
            if romaji == compactNeedle {
                consider(0)
            } else if romaji.hasPrefix(compactNeedle), compactNeedle.count >= 3 {
                consider(2)
            }
        }

        // Nghĩa ở mọi ngôn ngữ có trong data (gõ tiếng Anh khi app đang tiếng Việt vẫn ra).
        for meanings in word.meanings.values.values {
            for meaning in meanings {
                let text = normalize(meaning)
                if text == needle || strippingInfinitive(text) == needle || strippingParenthetical(text) == needle {
                    consider(0)
                } else if words(in: text).contains(where: { $0.hasPrefix(needle) }) || text.hasPrefix(needle) {
                    consider(1)
                } else if text.contains(needle) {
                    consider(3)
                }
            }
        }
        return best
    }

    /// Chữ thường, bỏ dấu, bỏ khoảng trắng thừa, katakana → hiragana.
    static func normalize(_ text: String) -> String {
        let folded = text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
        let hiragana = folded.applyingTransform(.hiraganaToKatakana, reverse: true) ?? folded
        return hiragana.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    // MARK: Private

    private static func containsJapanese(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            (0x3040...0x30FF).contains(scalar.value) || (0x4E00...0x9FFF).contains(scalar.value)
                || (0x3400...0x4DBF).contains(scalar.value)
        }
    }

    /// "to walk" → "walk".
    private static func strippingInfinitive(_ text: String) -> String {
        text.hasPrefix("to ") ? String(text.dropFirst(3)) : text
    }

    /// "cold (to the touch)" → "cold".
    private static func strippingParenthetical(_ text: String) -> String {
        guard let open = text.firstIndex(of: "(") else { return text }
        return text[..<open].trimmingCharacters(in: .whitespaces)
    }

    private static func words(in text: String) -> [Substring] {
        text.split { !$0.isLetter && !$0.isNumber }
    }
}

extension JLPTLevel {
    /// 0 = N5 (dễ nhất) … 4 = N1.
    fileprivate var difficulty: Int {
        JLPTLevel.allCases.firstIndex(of: self) ?? 0
    }
}
