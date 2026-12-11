import Foundation
import Testing

@testable import ShoInk

struct WordMasteryTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()
    private let now = Date(timeIntervalSince1970: 1_796_000_000)

    private func card(
        _ wordId: String, interval: Int = 1, lapses: Int = 0, addedDaysAgo: Int = 30
    ) -> ReviewCard {
        ReviewCard(
            id: "rc-\(wordId)", wordId: wordId, source: .dailyWord,
            addedAt: now.addingTimeInterval(-Double(addedDaysAgo) * 86_400), repetitions: 1, easeFactor: 2.5,
            intervalDays: interval, dueAt: now, lastReviewedAt: nil, lastRating: nil, lastStrokeAccuracy: nil,
            lapses: lapses)
    }

    @Test func knownNeedsLongInterval() {
        #expect(WordMasteryRules.mastery(of: card("a", interval: ReviewCard.knownIntervalDays)) == .known)
        #expect(WordMasteryRules.mastery(of: card("a", interval: ReviewCard.knownIntervalDays - 1)) == .learning)
    }

    @Test func manyLapsesMakeTrickyUntilKnown() {
        let lapses = WordMasteryRules.trickyLapses
        #expect(WordMasteryRules.mastery(of: card("a", lapses: lapses - 1)) == .learning)
        #expect(WordMasteryRules.mastery(of: card("a", lapses: lapses)) == .tricky)
        #expect(WordMasteryRules.mastery(of: card("a", interval: 30, lapses: lapses + 2)) == .known)
    }

    @Test func summaryCountsEachGroup() {
        let cards = [
            card("k1", interval: 25), card("k2", interval: 40),
            card("l1"), card("l2", lapses: 1),
            card("t1", lapses: 3), card("t2", lapses: 5),
        ]
        let summary = WordMasteryRules.summarize(
            cards: cards, savedWordIds: ["l1", "s1", "s2"], now: now, calendar: calendar)
        #expect(summary.known == 2)
        #expect(summary.learning == 2)
        #expect(summary.tricky == 2)
        #expect(summary.savedOnly == 2)
        #expect(summary.total == 8)
        #expect(summary.trickyWordIds == ["t2", "t1"])
    }

    @Test func duplicateWordsCountOnce() {
        let summary = WordMasteryRules.summarize(cards: [card("a"), card("a", interval: 30)], now: now, calendar: calendar)
        #expect(summary.total == 1)
        #expect(summary.learning == 1)
    }

    @Test func addedRecentlyCoversLastSevenDays() {
        let cards = [
            card("today", addedDaysAgo: 0), card("six", addedDaysAgo: 6), card("seven", addedDaysAgo: 7),
            card("old", addedDaysAgo: 20),
        ]
        let summary = WordMasteryRules.summarize(cards: cards, now: now, calendar: calendar)
        #expect(summary.addedRecently == 2)
    }

    @Test func knownWordIdsOnlyIncludeKnownCards() {
        let cards = [card("k", interval: 30), card("l"), card("t", lapses: 4)]
        #expect(WordMasteryRules.knownWordIds(cards: cards) == ["k"])
    }

    @Test func levelProgressCountsEveryLevel() {
        let words = LearnTestWords.all + [LearnTestWords.ki]
        let progress = WordMasteryRules.levelProgress(words: words, knownWordIds: ["ki", "kokage", "tsumetai"])
        #expect(progress.count == JLPTLevel.allCases.count)
        #expect(progress[.n5] == WordMasteryRules.Progress(total: 7, known: 1))
        #expect(progress[.n4] == WordMasteryRules.Progress(total: 1, known: 1))
        #expect(progress[.n2] == WordMasteryRules.Progress(total: 2, known: 1))
        #expect(progress[.n1] == WordMasteryRules.Progress(total: 0, known: 0))
    }

    @Test func learningLevelIsLowestUnfinishedLevel() {
        typealias P = WordMasteryRules.Progress
        #expect(WordMasteryRules.learningLevel(progress: [.n5: P(total: 10, known: 3)]) == .n5)
        #expect(
            WordMasteryRules.learningLevel(progress: [.n5: P(total: 2, known: 2), .n4: P(total: 5, known: 0)]) == .n4)
        #expect(WordMasteryRules.learningLevel(progress: [.n5: P(total: 2, known: 2)]) == .n1)
    }

    @Test func harderLevelsFollowN5ToN1() {
        #expect(JLPTLevel.n4.isHarder(than: .n5))
        #expect(!JLPTLevel.n5.isHarder(than: .n5))
        #expect(!JLPTLevel.n3.isHarder(than: .n1))
    }

    @Test func emptyNotebook() {
        let summary = WordMasteryRules.summarize(cards: [], now: now, calendar: calendar)
        #expect(summary == WordMasteryRules.Summary())
        #expect(summary.total == 0)
    }
}
