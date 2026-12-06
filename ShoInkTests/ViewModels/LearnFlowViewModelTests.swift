import Foundation
import SwiftUI
import Testing

@testable import ShoInk

/// Tab Learn: gốc → Deck → Flashcards / Quiz (LEARN_PLAN §2–§4). MockData: bộ 自然 = 木 山 川 水.
@MainActor
struct LearnFlowViewModelTests {
    private let container = AppContainer.preview
    private var router: Router { container.router }
    private let deckId = "d-nature"

    private func statuses() async throws -> [Word.ID: StudyStatus] {
        try await container.learn.statuses(for: ["w-ki", "w-yama", "w-kawa", "w-mizu"])
    }

    @Test func learnRootListsDecksAndOpensDeck() async throws {
        router.select(.learn)
        let viewModel = LearnViewModel(learn: container.learn, words: container.words, router: router)
        await viewModel.load()
        #expect(viewModel.decks.count == 4)
        let nature = try #require(viewModel.decks.first { $0.id == deckId })
        #expect(nature.level == "N5")
        #expect(nature.knownCount == 2)
        viewModel.open(nature)
        #expect(router.path(for: .learn).wrappedValue == [.deck(id: deckId)])
    }

    @Test func deckStartsStudyModes() async throws {
        router.select(.learn)
        let viewModel = DeckViewModel(deckId: deckId, learn: container.learn, words: container.words, router: router)
        await viewModel.load()
        #expect(viewModel.wordCount == 4)
        #expect(viewModel.count(.new) == 1)
        viewModel.startFlashcards()
        viewModel.startQuiz()
        #expect(router.path(for: .learn).wrappedValue == [.flashcards(deckId: deckId), .quiz(deckId: deckId)])
    }

    @Test func deckWordOpensWordDetail() async throws {
        let viewModel = DeckViewModel(deckId: deckId, learn: container.learn, words: container.words, router: router)
        await viewModel.load()
        let item = try #require(viewModel.items.first)
        viewModel.open(item)
        #expect(router.presentedWord == WordDetailItem(id: item.id))
    }

    @Test func flashcardsRecordEachCardAndRepeatStillLearning() async throws {
        let viewModel = FlashcardsViewModel(
            deckId: deckId, learn: container.learn, words: container.words, speech: container.speech, router: router)
        await viewModel.load()
        #expect(viewModel.total == 4)
        var stillLearning: Word.ID?
        for index in 0..<4 {
            let word = try #require(viewModel.currentWord)
            let known = index != 0
            if !known { stillLearning = word.id }
            await viewModel.mark(known: known)
        }
        guard case .roundFinished = viewModel.phase else {
            Issue.record("expected roundFinished")
            return
        }
        #expect(viewModel.knownCount == 3)
        #expect(viewModel.canPracticeAgain)
        let saved = try await statuses()
        #expect(saved[try #require(stillLearning)] == .learning)
        #expect(saved.values.filter { $0 == .known }.count == 3)

        viewModel.practiceAgain()
        #expect(viewModel.total == 1)
        #expect(viewModel.currentWord?.id == stillLearning)
    }

    @Test func quizRecordsFirstAnswerOnly() async throws {
        let viewModel = QuizViewModel(
            deckId: deckId, learn: container.learn, words: container.words, speech: container.speech, router: router)
        await viewModel.load()
        #expect(viewModel.questionCount == 4)
        let question = try #require(viewModel.question)
        let wrong = (question.correctIndex + 1) % question.options.count
        await viewModel.select(wrong)
        #expect(viewModel.lastAnswer == .firstTry(correct: false))
        #expect(viewModel.state(ofOption: wrong) == .wrong)
        #expect(viewModel.state(ofOption: question.correctIndex) == .correct)
        #expect(try await statuses()[question.word.id] == .learning)
        #expect(viewModel.total == 5)

        viewModel.next()
        while let current = viewModel.question {
            await viewModel.select(current.correctIndex)
            viewModel.next()
        }
        guard case .finished = viewModel.phase else {
            Issue.record("expected finished")
            return
        }
        #expect(viewModel.score == 3)
        #expect(viewModel.missedWords.map(\.id) == [question.word.id])
        // Câu làm lại trả lời đúng không đổi trạng thái (vẫn learning sau lần sai đầu).
        #expect(try await statuses()[question.word.id] == .learning)
    }
}
