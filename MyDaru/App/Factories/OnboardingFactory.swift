import SwiftUI

// Owner: B5 (Sign in), B14 (Onboarding).
extension ScreenFactory {
    static func onboarding(container: AppContainer) -> some View {
        OnboardingView(
            viewModel: OnboardingViewModel(
                settings: container.settings,
                preferences: container.preferences,
                onFinished: { container.appState.didFinishOnboarding() }))
    }

    static func signIn(container: AppContainer) -> some View {
        SignInView(
            viewModel: SignInViewModel(
                auth: container.auth,
                onSignedIn: { container.appState.didSignIn() }))
    }
}
