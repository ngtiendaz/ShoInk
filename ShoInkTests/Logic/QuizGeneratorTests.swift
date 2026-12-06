import Testing

@testable import ShoInk

/// LEARN_PLAN §5.
struct QuizGeneratorTests {
    private typealias W = LearnTestWords

    @Test(arguments: [1, 2, 3, 42, 999] as [UInt64])
    func everyQuestionHasFourDistinctOptionsWithOneCorrect(seed: UInt64) {
        var generator = SeededGenerator(seed: seed)
        let deck = [W.ki, W.yama, W.kawa, W.mizu, W.kirei]
        let questions = QuizGenerator.questions(for: deck, pool: W.all, using: &generator)
        #expect(questions.count == deck.count)
        #expect(Set(questions.map(\.word.id)) == Set(deck.map(\.id)))
        for question in questions {
            #expect(question.options.count == QuizGenerator.optionCount)
            #expect(Set(question.options.map(\.text)).count == QuizGenerator.optionCount)
            #expect(question.correctOption.wordId == question.word.id)
            #expect(question.correctOption.text == QuizGenerator.text(of: question.word, for: question.kind))
            #expect(question.options.filter { $0.wordId == question.word.id }.count == 1)
        }
    }

    @Test func kindsRotateAcrossQuestions() {
        var generator = SeededGenerator(seed: 5)
        let deck = [W.ki, W.yama, W.kawa, W.mizu]
        let kinds = QuizGenerator.questions(for: deck, pool: W.all, using: &generator).map(\.kind)
        #expect(Set(kinds) == Set(QuizQuestion.Kind.allCases))
    }

    @Test func kanaOnlyWordNeverGetsReadingQuestion() {
        #expect(!QuizGenerator.isApplicable(.reading, to: W.kirei))
        #expect(QuizGenerator.isApplicable(.reading, to: W.ki))
        var generator = SeededGenerator(seed: 3)
        let question = QuizGenerator.question(
            for: W.kirei, kind: .reading, pool: W.all, deckIds: [], using: &generator)
        #expect(question == nil)
    }

    @Test func notEnoughDistractorsGivesNoQuestion() {
        var generator = SeededGenerator(seed: 3)
        let question = QuizGenerator.question(
            for: W.ki, kind: .meaning, pool: [W.ki, W.yama, W.kawa], deckIds: [], using: &generator)
        #expect(question == nil)
    }

    @Test func wordsSharingKanjiAreFavouredAsDistractors() {
        // 木陰 và 木漏れ日 chung chữ 木 (+3) → luôn nằm trong 3 đáp án nhiễu của 木, dù khác cấp.
        for seed in [1, 2, 3, 4, 5] as [UInt64] {
            var generator = SeededGenerator(seed: seed)
            let question = QuizGenerator.question(
                for: W.ki, kind: .word, pool: W.all, deckIds: [], using: &generator)
            let ids = Set(try! #require(question).options.map(\.wordId))
            #expect(ids.isSuperset(of: [W.kokage.id, W.komorebi.id]))
        }
    }

    @Test func sharedOkuriganaDoesNotCountAsSharedKanji() {
        #expect(QuizGenerator.confusability(of: W.tsumetai, with: W.ookii, deckIds: []) == 2)  // chỉ cùng loại từ
        #expect(QuizGenerator.confusability(of: W.kokage, with: W.ki, deckIds: [W.kokage.id]) == 3 + 2 + 2)
    }

    @Test func sameSeedGivesSameQuiz() {
        var first = SeededGenerator(seed: 11)
        var second = SeededGenerator(seed: 11)
        let deck = [W.ki, W.yama, W.kawa, W.mizu]
        #expect(
            QuizGenerator.questions(for: deck, pool: W.all, using: &first)
                == QuizGenerator.questions(for: deck, pool: W.all, using: &second))
    }
}
