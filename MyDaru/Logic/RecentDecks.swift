import Foundation

/// Daily › mục "Recent": các bộ từ ở tab Learn học gần đây nhất (có ít nhất một từ đã học), mới nhất trước.
/// Thuần, có test (`RecentDecksTests`).
enum RecentDecks {
    struct Item: Identifiable, Hashable, Sendable {
        var id: Deck.ID { deck.id }
        let deck: Deck
        /// Lần học gần nhất của một từ trong bộ.
        let lastStudied: Date
        let knownCount: Int
        let wordCount: Int

        /// Còn từ chưa thuộc → đang làm dở.
        var isInProgress: Bool { knownCount < wordCount }
        var progress: Double { wordCount == 0 ? 0 : Double(knownCount) / Double(wordCount) }
    }

    static let defaultLimit = 3

    /// - Parameters:
    ///   - studiedAt: lần học gần nhất của từng từ (chỉ từ đã học).
    ///   - limit: số bộ tối đa.
    static func pick(
        decks: [Deck], statuses: [Word.ID: StudyStatus], studiedAt: [Word.ID: Date], limit: Int = defaultLimit
    ) -> [Item] {
        let items = decks.enumerated().compactMap { offset, deck -> (offset: Int, item: Item)? in
            guard let last = deck.wordIds.compactMap({ studiedAt[$0] }).max() else { return nil }
            let known = deck.wordIds.filter { statuses[$0] == .known }.count
            return (offset, Item(deck: deck, lastStudied: last, knownCount: known, wordCount: deck.wordIds.count))
        }
        return items
            .sorted { $0.item.lastStudied != $1.item.lastStudied ? $0.item.lastStudied > $1.item.lastStudied : $0.offset < $1.offset }
            .prefix(max(0, limit))
            .map(\.item)
    }
}
