import SwiftUI

// Owner: B7 (Notebook), B11 (tra từ, chọn mục words/characters/phrases, bottom sheet chi tiết).
extension ScreenFactory {
    static func notebook(container: AppContainer) -> some View {
        NotebookView(
            viewModel: NotebookViewModel(
                reviews: container.reviews, words: container.words, sessions: container.sessions,
                phrases: container.phrases, router: container.router, now: container.clock.now,
                makeDetail: wordDetailMaker(container: container)))
    }

    /// Dựng ViewModel cho bottom sheet chi tiết từ; `onLearn` do màn cha truyền vào (đóng sheet + mở Writing).
    @MainActor
    private static func wordDetailMaker(
        container: AppContainer
    ) -> (Word.ID, @escaping (Word.ID) -> Void) -> WordDetailViewModel {
        { wordId, onLearn in
            WordDetailViewModel(
                wordId: wordId, words: container.words, reviews: container.reviews, speech: container.speech,
                onLearn: onLearn)
        }
    }
}
