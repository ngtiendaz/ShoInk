import SwiftUI

// Owner: B7 (Review).
extension ScreenFactory {
    static func review(container: AppContainer) -> some View {
        ReviewView(
            viewModel: ReviewViewModel(
                reviews: container.reviews, words: container.words, sessions: container.sessions,
                router: container.router, now: container.clock.now))
    }
}
