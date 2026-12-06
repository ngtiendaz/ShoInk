import SwiftUI

// Owner: B7 (Notebook), B11 (tra từ, chọn mục words/characters/phrases, chi tiết từ).
extension ScreenFactory {
    static func notebook(container: AppContainer) -> some View {
        NotebookView(
            viewModel: NotebookViewModel(
                reviews: container.reviews, words: container.words, sessions: container.sessions,
                phrases: container.phrases, router: container.router, now: container.clock.now))
    }

    /// Chi tiết từ toàn màn hình (Router.presentedWord) — dùng chung mọi tab.
    static func wordDetail(id: Word.ID, container: AppContainer) -> some View {
        WordDetailView(
            viewModel: WordDetailViewModel(
                wordId: id, words: container.words, reviews: container.reviews, speech: container.speech,
                router: container.router))
    }
}
