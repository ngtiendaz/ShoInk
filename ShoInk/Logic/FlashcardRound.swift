import Foundation

/// Hàng đợi thẻ của màn Flashcards: đi hết một lượt, chia thẻ thành Know / Still learning;
/// lượt sau chỉ học lại thẻ Still learning (xáo lại). `Card` thường là `Word.ID`.
struct FlashcardRound<Card: Hashable> {
    private(set) var cards: [Card]
    private(set) var index = 0
    private(set) var known: [Card] = []
    private(set) var stillLearning: [Card] = []
    /// Lượt thứ mấy (bắt đầu từ 1).
    private(set) var round = 1

    init(cards: [Card]) {
        self.cards = cards
    }

    var current: Card? { cards.indices.contains(index) ? cards[index] : nil }
    /// Vị trí 1-based của thẻ đang xem ("3 / 8").
    var position: Int { min(index + 1, cards.count) }
    var count: Int { cards.count }
    var isRoundFinished: Bool { index >= cards.count }
    /// Hết lượt mà còn thẻ chưa thuộc → có thể học tiếp.
    var canPracticeAgain: Bool { isRoundFinished && !stillLearning.isEmpty }

    /// Đánh dấu thẻ hiện tại rồi chuyển thẻ kế. Bỏ qua khi đã hết lượt.
    mutating func mark(known isKnown: Bool) {
        guard let card = current else { return }
        if isKnown {
            known.append(card)
        } else {
            stillLearning.append(card)
        }
        index += 1
    }

    /// Lượt mới chỉ gồm thẻ Still learning của lượt vừa xong, xáo ngẫu nhiên.
    mutating func startNextRound<G: RandomNumberGenerator>(using generator: inout G) {
        guard canPracticeAgain else { return }
        cards = stillLearning.shuffled(using: &generator)
        index = 0
        known = []
        stillLearning = []
        round += 1
    }
}
