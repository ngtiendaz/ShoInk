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
        #expect(viewModel.currentStep == .goal)
        #expect(viewModel.isLastStep)
    }

    @Test func skipJumpsToGoalStep() {
        let viewModel = viewModel(preferences: MockAppPreferencesRepository())
        viewModel.skip()
        #expect(viewModel.currentStep == .goal)
    }

    @Test func selectGoalIgnoresUnknownOptions() {
        let viewModel = viewModel(preferences: MockAppPreferencesRepository())
        viewModel.selectGoal(15)
        #expect(viewModel.selectedGoal == 15)
        viewModel.selectGoal(7)
        #expect(viewModel.selectedGoal == 15)
    }

    @Test func finishWithFindLevelSavesGoalAndRequestsPlacement() async throws {
        let preferences = MockAppPreferencesRepository()
        var finished = false
        let viewModel = viewModel(preferences: preferences) { finished = true }
        await viewModel.load()
        viewModel.selectGoal(20)
        await viewModel.finish(findLevel: true)
        #expect(finished)
        #expect(await preferences.hasCompletedOnboarding())
        #expect(await preferences.isPlacementTestRequested())
        #expect(try await container.settings.settings().dailySessionMinutes == 20)
    }

    @Test func finishFromN5DoesNotRequestPlacement() async {
        let preferences = MockAppPreferencesRepository()
        let viewModel = viewModel(preferences: preferences)
        await viewModel.finish(findLevel: false)
        #expect(await preferences.hasCompletedOnboarding())
        let requested = await preferences.isPlacementTestRequested()
        #expect(!requested)
    }

    @Test func finishingOnboardingLeadsToSignIn() {
        let state = AppState()
        state.showOnboarding()
        state.didFinishOnboarding()
        #expect(state.phase == .signedOut)
    }
}
