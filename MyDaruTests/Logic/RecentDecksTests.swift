import Foundation
import Testing

@testable import MyDaru

struct RecentDecksTests {
    private func deck(_ id: String, _ wordIds: [String]) -> Deck {
        Deck(id: id, japanese: "自然", title: Localized(["en": id]), summary: Localized(["en": ""]), wordIds: wordIds)
    }

    private let base = Date(timeIntervalSince1970: 1_000_000)

    @Test func skipsDecksNeverStudied() {
        let decks = [deck("a", ["w1", "w2"]), deck("b", ["w3"])]
        let items = RecentDecks.pick(decks: decks, statuses: [:], studiedAt: ["w3": base])
        #expect(items.map(\.id) == ["b"])
    }

    @Test func newestFirstAndLimited() {
        let decks = [deck("a", ["w1"]), deck("b", ["w2"]), deck("c", ["w3"]), deck("d", ["w4"])]
        let studied = [
            "w1": base, "w2": base.addingTimeInterval(300), "w3": base.addingTimeInterval(100),
            "w4": base.addingTimeInterval(200),
        ]
        let items = RecentDecks.pick(decks: decks, statuses: [:], studiedAt: studied, limit: 3)
        #expect(items.map(\.id) == ["b", "d", "c"])
    }

    @Test func usesLatestWordAndCountsKnown() {
        let decks = [deck("a", ["w1", "w2", "w3"]), deck("b", ["w4"])]
        let studied = ["w1": base, "w2": base.addingTimeInterval(500), "w4": base.addingTimeInterval(400)]
        let statuses: [Word.ID: StudyStatus] = ["w1": .known, "w2": .learning, "w4": .known]
        let items = RecentDecks.pick(decks: decks, statuses: statuses, studiedAt: studied)
        #expect(items.map(\.id) == ["a", "b"])
        #expect(items[0].lastStudied == base.addingTimeInterval(500))
        #expect(items[0].knownCount == 1)
        #expect(items[0].isInProgress)
        #expect(!items[1].isInProgress)
        #expect(items[1].progress == 1)
    }

    @Test func tiesKeepDeckOrder() {
        let decks = [deck("a", ["w1"]), deck("b", ["w2"])]
        let items = RecentDecks.pick(decks: decks, statuses: [:], studiedAt: ["w1": base, "w2": base])
        #expect(items.map(\.id) == ["a", "b"])
    }
}
