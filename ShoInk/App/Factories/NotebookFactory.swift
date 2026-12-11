import SwiftUI

// Owner: B7 (Notebook), kệ sổ tay (2026-12-10), dashboard mức nhớ (2026-12-11).
extension ScreenFactory {
    static func notebook(container: AppContainer) -> some View {
        NotebookView(
            viewModel: NotebookViewModel(
                reviews: container.reviews, words: container.words, notebooks: container.notebooks,
                learn: container.learn, router: container.router,
                now: container.clock.now))
    }

    /// Notebook › My notebooks.
    static func notebooks(startsCreating: Bool, container: AppContainer) -> some View {
        NotebookListView(
            viewModel: NotebookListViewModel(
                notebooks: container.notebooks, router: container.router, startsCreating: startsCreating))
    }

    /// Notebook › By topic › See all.
    static func topics(container: AppContainer) -> some View {
        TopicListView(
            viewModel: TopicListViewModel(
                reviews: container.reviews, learn: container.learn, router: container.router))
    }

    /// Chi tiết từ toàn màn hình (Router.presentedWord) — dùng chung mọi tab.
    static func wordDetail(id: Word.ID, container: AppContainer) -> some View {
        WordDetailView(
            viewModel: WordDetailViewModel(
                wordId: id, words: container.words, reviews: container.reviews, speech: container.speech,
                router: container.router))
    }
}
