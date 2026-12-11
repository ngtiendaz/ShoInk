import Foundation

/// Mức nhớ của một từ — **một định nghĩa dùng chung** cho Notebook (và sau này Learn / ước tính level),
/// chốt 2026-12-11 (`Docs/design/screens/NotebookDashboard.html`).
enum WordMastery: String, CaseIterable, Hashable, Sendable {
    /// Có thẻ ôn, khoảng ôn ≥ `ReviewCard.knownIntervalDays` (21 ngày).
    case known
    /// Có thẻ ôn, chưa thuộc, quên ít.
    case learning
    /// Có thẻ ôn, chưa thuộc, quên ≥ `WordMasteryRules.trickyLapses` lần.
    case tricky
    /// Đã lưu vào sổ nhưng chưa có thẻ ôn.
    case savedOnly
}

/// Quy tắc phân nhóm + tổng hợp số liệu cho dashboard Notebook. Thuần, có test (`WordMasteryTests`).
enum WordMasteryRules {
    /// Quên từ ngần này lần trở lên (và chưa thuộc) → "Tricky".
    static let trickyLapses = 3
    /// "+N this week" = thẻ thêm trong ngần này ngày gần nhất (tính cả hôm nay).
    static let recentDays = 7

    /// Thuộc rồi thì không còn "Tricky" dù từng quên nhiều (đã vượt qua).
    static func mastery(of card: ReviewCard) -> WordMastery {
        if card.isKnown { return .known }
        return card.lapses >= trickyLapses ? .tricky : .learning
    }

    struct Summary: Equatable, Sendable {
        var known = 0
        var learning = 0
        var tricky = 0
        var savedOnly = 0
        /// Thẻ ôn thêm trong `recentDays` ngày gần nhất.
        var addedRecently = 0
        /// Từ "Tricky", quên nhiều trước (cùng số lần → thêm trước đứng trước).
        var trickyWordIds: [Word.ID] = []

        var total: Int { known + learning + tricky + savedOnly }

        func count(_ mastery: WordMastery) -> Int {
            switch mastery {
            case .known: known
            case .learning: learning
            case .tricky: tricky
            case .savedOnly: savedOnly
            }
        }
    }

    /// Từ đã thuộc (`.known`) — dùng đếm "x / y known" cho chủ đề và cấp JLPT.
    static func knownWordIds(cards: [ReviewCard]) -> Set<Word.ID> {
        Set(cards.filter { mastery(of: $0) == .known }.map(\.wordId))
    }

    struct Progress: Equatable, Sendable {
        var total = 0
        var known = 0
    }

    /// Số từ và số từ đã thuộc của từng cấp JLPT trong `words` (trùng id chỉ tính một lần). Đủ mọi cấp N5 → N1.
    static func levelProgress(words: [Word], knownWordIds: Set<Word.ID>) -> [JLPTLevel: Progress] {
        var result = Dictionary(uniqueKeysWithValues: JLPTLevel.allCases.map { ($0, Progress()) })
        var seen = Set<Word.ID>()
        for word in words where seen.insert(word.id).inserted {
            result[word.jlpt, default: Progress()].total += 1
            if knownWordIds.contains(word.id) { result[word.jlpt, default: Progress()].known += 1 }
        }
        return result
    }

    /// Cấp đang học theo lộ trình (N5 → N1): cấp thấp nhất còn từ chưa thuộc; thuộc hết mọi cấp → N1.
    /// Các cấp khó hơn cấp này bị khoá ở Notebook.
    static func learningLevel(progress: [JLPTLevel: Progress]) -> JLPTLevel {
        JLPTLevel.allCases.first { level in
            let item = progress[level] ?? Progress()
            return item.known < item.total
        } ?? .n1
    }

    /// - Parameters:
    ///   - cards: mọi thẻ ôn (mỗi từ một thẻ; trùng `wordId` chỉ tính thẻ đầu).
    ///   - savedWordIds: từ đã lưu vào sổ; từ không có thẻ ôn → "Saved only".
    static func summarize(
        cards: [ReviewCard], savedWordIds: Set<Word.ID> = [], now: Date, calendar: Calendar = .current
    ) -> Summary {
        var summary = Summary()
        var seen = Set<Word.ID>()
        var tricky: [ReviewCard] = []
        let since = calendar.date(byAdding: .day, value: -(recentDays - 1), to: calendar.startOfDay(for: now))

        for card in cards where seen.insert(card.wordId).inserted {
            switch mastery(of: card) {
            case .known: summary.known += 1
            case .learning: summary.learning += 1
            case .tricky:
                summary.tricky += 1
                tricky.append(card)
            case .savedOnly: break
            }
            if let since, card.addedAt >= since, card.addedAt <= now { summary.addedRecently += 1 }
        }
        summary.savedOnly = savedWordIds.subtracting(seen).count
        summary.trickyWordIds = tricky
            .sorted { ($0.lapses, $0.addedAt) > ($1.lapses, $1.addedAt) }
            .map(\.wordId)
        return summary
    }
}
