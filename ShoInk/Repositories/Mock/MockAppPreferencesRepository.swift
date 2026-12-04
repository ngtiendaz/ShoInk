import Foundation

/// Tuỳ chọn theo máy trong bộ nhớ — cho `#Preview` và test.
final class MockAppPreferencesRepository: AppPreferencesRepository {
    private var onboardingCompleted: Bool

    init(onboardingCompleted: Bool = false) {
        self.onboardingCompleted = onboardingCompleted
    }

    func hasCompletedOnboarding() async -> Bool {
        onboardingCompleted
    }

    func markOnboardingCompleted() async {
        onboardingCompleted = true
    }
}
