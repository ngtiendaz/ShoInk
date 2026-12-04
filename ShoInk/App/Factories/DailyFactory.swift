import SwiftUI

// Owner: B5 (Today).
extension ScreenFactory {
    static func daily(container: AppContainer) -> some View {
        DailyView(
            viewModel: DailyViewModel(
                words: container.words,
                phrases: container.phrases,
                reviews: container.reviews,
                sessions: container.sessions,
                settings: container.settings,
                router: container.router,
                now: container.clock.now))
    }
}
