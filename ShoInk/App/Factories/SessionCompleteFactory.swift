import SwiftUI

// Owner: B7 (Session complete).
extension ScreenFactory {
    static func sessionComplete(container: AppContainer) -> some View {
        SessionCompleteView(
            viewModel: SessionCompleteViewModel(
                sessions: container.sessions, reviews: container.reviews, router: container.router,
                now: container.clock.now))
    }
}
