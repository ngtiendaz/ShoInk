import SwiftUI

// Owner: B6 (Writing practice).
extension ScreenFactory {
    static func writing(wordId: Word.ID, container: AppContainer) -> some View {
        WritingView(
            viewModel: WritingViewModel(
                wordId: wordId, words: container.words, sessions: container.sessions, router: container.router,
                now: container.clock.now))
    }
}
