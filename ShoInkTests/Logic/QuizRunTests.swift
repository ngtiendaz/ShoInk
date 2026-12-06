import Testing

@testable import ShoInk

struct QuizRunTests {
    private func questions() -> [QuizQuestion] {
        var generator = SeededGenerator(seed: 9)
        let deck = [LearnTestWords.ki, LearnTestWords.yama, LearnTestWords.kawa]
        return QuizGenerator.questions(for: deck, pool: LearnTestWords.all, using: &generator)
    }

    private func wrongIndex(_ question: QuizQuestion) -> Int {
        (question.correctIndex + 1) % question.options.count
    }

    @Test func allCorrectFinishesWithFullScore() throws {
        var run = QuizRun(questions: questions())
        while let question = run.current {
            #expect(run.answer(question.correctIndex) == .firstTry(correct: true))
            run.advance()
        }
        #expect(run.isFinished)
        #expect(run.correctOnFirstTry == 3)
        #expect(run.missed.isEmpty)
        #expect(run.total == 3)
    }

    @Test func wrongAnswerComesBackOnceAtTheEnd() throws {
        var run = QuizRun(questions: questions())
        let first = try #require(run.current)
        #expect(run.answer(wrongIndex(first)) == .firstTry(correct: false))
        #expect(run.total == 4)
        #expect(run.missed.map(\.id) == [first.id])
        run.advance()
        for _ in 0..<2 {
            let question = try #require(run.current)
            run.answer(question.correctIndex)
            run.advance()
        }
        let retry = try #require(run.current)
        #expect(retry.id == first.id)
        // Sai lần nữa: không thêm câu, không tính điểm.
        #expect(run.answer(wrongIndex(retry)) == .retry(correct: false))
        #expect(run.total == 4)
        run.advance()
        #expect(run.isFinished)
        #expect(run.correctOnFirstTry == 2)
    }

    @Test func answeringTwiceOrAdvancingEarlyIsIgnored() throws {
        var run = QuizRun(questions: questions())
        run.advance()
        #expect(run.index == 0)
        let question = try #require(run.current)
        run.answer(question.correctIndex)
        #expect(run.answer(wrongIndex(question)) == nil)
        #expect(run.selectedIndex == question.correctIndex)
    }
}
