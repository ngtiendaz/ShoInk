import Foundation
import Testing

@testable import ShoInk

/// Splash → (lần đầu) Onboarding → Sign in → app (ONBOARDING_PLAN §5).
struct OnboardingFlowTests {
    private let container = AppContainer.preview

    private func signedOut() async throws {
        try await container.auth.signOut()
    }

    // MARK: AppState.restore

    @Test func firstLaunchShowsOnboarding() async throws {
        try await signedOut()
        let state = AppState()
        await state.restore(using: container.auth, preferences: MockAppPreferencesRepository())
        #expect(state.phase == .onboarding)
    }

    @Test func seenOnboardingGoesToSignIn() async throws {
        try await signedOut()
        let state = AppState()
        await state.restore(
            using: container.auth, preferences: MockAppPreferencesRepository(onboardingCompleted: true))
        #expect(state.phase == .signedOut)
    }

    @Test func signedInSkipsOnboarding() async throws {
        _ = try await container.auth.signInWithApple()
        let state = AppState()
        await state.restore(using: container.auth, preferences: MockAppPreferencesRepository())
        #expect(state.phase == .signedIn)
    }

    // MARK: OnboardingViewModel

    private func viewModel(
        preferences: MockAppPreferencesRepository, onFinished: @escaping () -> Void = {}
    ) -> OnboardingViewModel {
        OnboardingViewModel(settings: container.settings, preferences: preferences, onFinished: onFinished)
    }

    @Test func nextWalksThroughAllStepsAndStopsAtLast() {
        let viewModel = viewModel(preferences: MockAppPreferencesRepository())
        #expect(viewModel.currentStep == .welcome)
        for _ in 0..<10 { viewModel.next() }
        #expect(viewModel.currentStep == .journal)
        #expect(viewModel.isLastStep)
    }

    @Test func skipJumpsToLevelStep() {
        let viewModel = viewModel(preferences: MockAppPreferencesRepository())
        viewModel.skip()
        #expect(viewModel.currentStep == .journal)
    }

    @Test func finishSavesLevelAndMarksSeen() async throws {
        let preferences = MockAppPreferencesRepository()
        var finished = false
        let viewModel = viewModel(preferences: preferences) { finished = true }
        await viewModel.load()
        viewModel.select(.n3)
        await viewModel.finish()
        #expect(finished)
        #expect(await preferences.hasCompletedOnboarding())
        #expect(try await container.settings.settings().jlptLevel == .n3)
    }

    @Test func finishingOnboardingLeadsToSignIn() {
        let state = AppState()
        state.showOnboarding()
        state.didFinishOnboarding()
        #expect(state.phase == .signedOut)
    }
}
