import SwiftUI

// Owner: B5 (Word of the day).
extension ScreenFactory {
    static func word(id: Word.ID, container: AppContainer) -> some View {
        WordView(
            viewModel: WordViewModel(
                wordId: id,
                words: container.words,
                reviews: container.reviews,
                sessions: container.sessions,
                router: container.router,
                speech: container.speech,
                now: container.clock.now))
    }
}
