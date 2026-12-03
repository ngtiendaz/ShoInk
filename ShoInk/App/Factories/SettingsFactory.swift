import SwiftUI

// Owner: B8 (Me & settings, Credits).
extension ScreenFactory {
    static func me(container: AppContainer) -> some View {
        SettingsView(
            viewModel: SettingsViewModel(
                auth: container.auth, settings: container.settings, router: container.router,
                now: container.clock.now,
                onSignedOut: {
                    container.router.reset()
                    container.appState.didSignOut()
                }))
    }

    static func credits(container: AppContainer) -> some View {
        CreditsView(viewModel: CreditsViewModel(router: container.router))
    }
}
