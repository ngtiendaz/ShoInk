import Foundation

/// Tuỳ chọn **theo máy** (không đồng bộ iCloud, có trước khi đăng nhập) — hiện chỉ có cờ đã xem onboarding.
/// Onboarding hiện trước Sign in nên chưa có tài khoản để lưu vào `SettingsRepository` (ONBOARDING_PLAN §5).
protocol AppPreferencesRepository: Sendable {
    func hasCompletedOnboarding() async -> Bool
    func markOnboardingCompleted() async
}

/// Lưu bằng `UserDefaults`.
final class DefaultAppPreferencesRepository: AppPreferencesRepository {
    private enum Key {
        static let onboardingCompleted = "preferences.onboardingCompleted"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func hasCompletedOnboarding() async -> Bool {
        defaults.bool(forKey: Key.onboardingCompleted)
    }

    func markOnboardingCompleted() async {
        defaults.set(true, forKey: Key.onboardingCompleted)
    }
}
