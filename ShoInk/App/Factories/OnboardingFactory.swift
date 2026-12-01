import SwiftUI

// Owner: B5 (Sign in).
extension ScreenFactory {
    static func signIn(container: AppContainer) -> some View {
        SignInView(
            viewModel: SignInViewModel(
                settings: container.settings,
                auth: container.auth,
                onSignedIn: { container.appState.didSignIn() }))
    }
}
