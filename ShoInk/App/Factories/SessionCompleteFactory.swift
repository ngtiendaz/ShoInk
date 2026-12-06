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

// Màn ăn mừng streak trước Session complete (2026-12-06).
extension ScreenFactory {
    static func streakCelebration(container: AppContainer) -> some View {
        StreakCelebrationView(
            viewModel: StreakCelebrationViewModel(
                sessions: container.sessions, router: container.router, now: container.clock.now))
    }
}
