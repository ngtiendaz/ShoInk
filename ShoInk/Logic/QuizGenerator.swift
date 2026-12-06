import Foundation

/// Sinh câu trắc nghiệm 4 đáp án cho tab Learn (`LEARN_PLAN.md` §5).
///
/// - Mỗi từ một câu; dạng câu hỏi xoay vòng `meaning → word → reading → listening` theo thứ tự từ,
///   bỏ dạng không hợp (từ toàn kana không có câu `reading`) hoặc không đủ đáp án nhiễu → thử dạng kế.
/// - Đáp án nhiễu lấy từ cả kho (`pool`), chấm điểm "dễ nhầm": chung kanji +3, cùng bộ +2, cùng loại từ +2,
///   cùng cấp JLPT +1, cộng nhiễu ngẫu nhiên < 1 để phá thế hoà; chọn 3 điểm cao nhất có chữ hiển thị khác nhau
///   và khác đáp án đúng.
enum QuizGenerator {
    static let optionCount = 4

    /// - Parameters:
    ///   - words: các từ cần hỏi (thứ tự câu được xáo).
    ///   - pool: kho từ để lấy đáp án nhiễu (thường là mọi từ; có thể chứa cả `words`).
    static func questions<G: RandomNumberGenerator>(
        for words: [Word], pool: [Word], using generator: inout G
    ) -> [QuizQuestion] {
        let deckIds = Set(words.map(\.id))
        let kinds = QuizQuestion.Kind.allCases
        return words.shuffled(using: &generator).enumerated().compactMap { offset, word in
            for step in 0..<kinds.count {
                let kind = kinds[(offset + step) % kinds.count]
                if let question = question(
                    for: word, kind: kind, pool: pool, deckIds: deckIds, using: &generator)
                {
                    return question
                }
            }
            return nil
        }
    }

    /// Một câu cho `word` theo dạng `kind`; `nil` nếu dạng không hợp hoặc không đủ đáp án nhiễu.
    static func question<G: RandomNumberGenerator>(
        for word: Word, kind: QuizQuestion.Kind, pool: [Word], deckIds: Set<Word.ID>, using generator: inout G
    ) -> QuizQuestion? {
        guard isApplicable(kind, to: word) else { return nil }
        let answer = text(of: word, for: kind)
        guard !answer.isEmpty else { return nil }

        let candidates: [(word: Word, text: String, score: Double)] = pool.compactMap { candidate in
            guard candidate.id != word.id else { return nil }
            let candidateText = text(of: candidate, for: kind)
            guard !candidateText.isEmpty, candidateText != answer else { return nil }
            let score =
                Double(confusability(of: candidate, with: word, deckIds: deckIds))
                + Double.random(in: 0..<1, using: &generator)
            return (candidate, candidateText, score)
        }

        var distractors: [QuizQuestion.Option] = []
        var usedTexts: Set<String> = [answer]
        for candidate in candidates.sorted(by: { $0.score > $1.score }) {
            guard distractors.count < optionCount - 1 else { break }
            guard usedTexts.insert(candidate.text).inserted else { continue }
            distractors.append(QuizQuestion.Option(wordId: candidate.word.id, text: candidate.text))
        }
        guard distractors.count == optionCount - 1 else { return nil }

        let correct = QuizQuestion.Option(wordId: word.id, text: answer)
        let options = (distractors + [correct]).shuffled(using: &generator)
        guard let correctIndex = options.firstIndex(of: correct) else { return nil }
        return QuizQuestion(word: word, kind: kind, options: options, correctIndex: correctIndex)
    }

    /// Dạng `reading` vô nghĩa với từ viết toàn kana (đề và đáp án trùng nhau).
    static func isApplicable(_ kind: QuizQuestion.Kind, to word: Word) -> Bool {
        switch kind {
        case .reading: word.written != word.reading && !RomajiConverter.isKana(word.written)
        case .meaning, .word, .listening: true
        }
    }

    /// Chữ hiển thị trên phương án của `word` cho dạng câu hỏi `kind`.
    static func text(of word: Word, for kind: QuizQuestion.Kind) -> String {
        switch kind {
        case .meaning: word.meanings.joined
        case .word, .listening: word.written
        case .reading: word.reading
        }
    }

    /// Điểm "dễ nhầm" (chưa cộng nhiễu): càng cao càng hay được chọn làm đáp án nhiễu.
    static func confusability(of candidate: Word, with word: Word, deckIds: Set<Word.ID>) -> Int {
        var score = 0
        // Chỉ tính kanji chung (木 ↔ 木陰); okurigana chung như い (大きい ↔ 冷たい) không làm hai từ dễ nhầm.
        let kanji = Set(word.characters.filter { !RomajiConverter.isKana($0) })
        if !kanji.isDisjoint(with: candidate.characters) { score += 3 }
        if deckIds.contains(candidate.id) { score += 2 }
        if candidate.partOfSpeech == word.partOfSpeech { score += 2 }
        if candidate.jlpt == word.jlpt { score += 1 }
        return score
    }
}
