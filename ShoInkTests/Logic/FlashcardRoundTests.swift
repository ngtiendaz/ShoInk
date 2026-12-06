import Testing

@testable import ShoInk

struct FlashcardRoundTests {
    @Test func walksThroughCardsAndSortsThem() {
        var round = FlashcardRound(cards: ["a", "b", "c"])
        #expect(round.current == "a")
        #expect(round.position == 1)
        round.mark(known: true)
        round.mark(known: false)
        #expect(round.position == 3)
        round.mark(known: false)
        #expect(round.isRoundFinished)
        #expect(round.current == nil)
        #expect(round.known == ["a"])
        #expect(round.stillLearning == ["b", "c"])
        #expect(round.canPracticeAgain)
    }

    @Test func nextRoundOnlyRepeatsStillLearningCards() {
        var round = FlashcardRound(cards: ["a", "b", "c"])
        round.mark(known: true)
        round.mark(known: false)
        round.mark(known: false)
        var generator = SeededGenerator(seed: 7)
        round.startNextRound(using: &generator)
        #expect(round.round == 2)
        #expect(Set(round.cards) == ["b", "c"])
        #expect(round.index == 0)
        #expect(round.known.isEmpty)
        #expect(round.stillLearning.isEmpty)
    }

    @Test func cannotStartNextRoundWhenEverythingKnownOrMidRound() {
        var generator = SeededGenerator(seed: 1)
        var round = FlashcardRound(cards: ["a", "b"])
        round.mark(known: false)
        round.startNextRound(using: &generator)  // giữa lượt → bỏ qua
        #expect(round.round == 1)
        round.mark(known: true)
        round.startNextRound(using: &generator)
        #expect(round.round == 2)
        round.mark(known: true)
        #expect(!round.canPracticeAgain)
        round.startNextRound(using: &generator)
        #expect(round.round == 2)
    }

    @Test func markAfterRoundEndsIsIgnored() {
        var round = FlashcardRound(cards: ["a"])
        round.mark(known: true)
        round.mark(known: false)
        #expect(round.known == ["a"])
        #expect(round.stillLearning.isEmpty)
    }
}
