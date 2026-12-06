import SwiftUI

// Owner: B13 (tab Learn), B15 (bộ từ, Flashcards, Quiz — LEARN_PLAN.md).
extension ScreenFactory {
    static func learn(container: AppContainer) -> some View {
        LearnView(
            viewModel: LearnViewModel(learn: container.learn, words: container.words, router: container.router))
    }

    static func deck(id: Deck.ID, container: AppContainer) -> some View {
        DeckView(
            viewModel: DeckViewModel(
                deckId: id, learn: container.learn, words: container.words, router: container.router))
    }

    static func flashcards(deckId: Deck.ID, container: AppContainer) -> some View {
        FlashcardsView(
            viewModel: FlashcardsViewModel(
                deckId: deckId, learn: container.learn, words: container.words, speech: container.speech,
                router: container.router, now: container.clock.now))
    }

    static func quiz(deckId: Deck.ID, container: AppContainer) -> some View {
        QuizView(
            viewModel: QuizViewModel(
                deckId: deckId, learn: container.learn, words: container.words, speech: container.speech,
                router: container.router, now: container.clock.now))
    }
}
