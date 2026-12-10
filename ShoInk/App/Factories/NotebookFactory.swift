import SwiftUI

// Owner: B7 (Notebook), B11 (chọn mục words/characters/phrases, chi tiết từ), kệ sổ tay (2026-12-10).
extension ScreenFactory {
    static func notebook(container: AppContainer) -> some View {
        NotebookView(
            viewModel: NotebookViewModel(
                reviews: container.reviews, words: container.words, sessions: container.sessions,
                phrases: container.phrases, notebooks: container.notebooks, router: container.router,
                now: container.clock.now))
    }

    /// Notebook › My notebooks.
    static func notebooks(startsCreating: Bool, container: AppContainer) -> some View {
        NotebookListView(
            viewModel: NotebookListViewModel(
                notebooks: container.notebooks, router: container.router, startsCreating: startsCreating))
    }

    /// Chi tiết từ toàn màn hình (Router.presentedWord) — dùng chung mọi tab.
    static func wordDetail(id: Word.ID, container: AppContainer) -> some View {
        WordDetailView(
            viewModel: WordDetailViewModel(
                wordId: id, words: container.words, reviews: container.reviews, speech: container.speech,
                router: container.router))
    }
}
