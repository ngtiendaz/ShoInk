import SwiftUI

// Owner: B7 (Notebook).
extension ScreenFactory {
    static func notebook(container: AppContainer) -> some View {
        NotebookView(
            viewModel: NotebookViewModel(
                reviews: container.reviews, words: container.words, sessions: container.sessions,
                router: container.router, now: container.clock.now))
    }
}
