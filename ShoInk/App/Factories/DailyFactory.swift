import SwiftUI

// Owner: B5 (Today).
extension ScreenFactory {
    static func daily(container: AppContainer) -> some View {
        DailyView(
            viewModel: DailyViewModel(
                words: container.words,
                phrases: container.phrases,
                sessions: container.sessions,
                learn: container.learn,
                reviews: container.reviews,
                readings: container.readings,
                settings: container.settings,
                router: container.router,
                now: container.clock.now))
    }
}
