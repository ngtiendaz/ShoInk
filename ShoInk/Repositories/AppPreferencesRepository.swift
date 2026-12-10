import Foundation

/// Tuỳ chọn **theo máy** (không đồng bộ iCloud, có trước khi đăng nhập): cờ đã xem onboarding và cờ người dùng
/// chọn "Find my level" ở onboarding (test xếp lớp chạy sau khi đăng nhập — PIVOT_PLAN §3.3).
/// Onboarding hiện trước Sign in nên chưa có tài khoản để lưu vào `SettingsRepository` (ONBOARDING_PLAN §5).
protocol AppPreferencesRepository: Sendable {
    func hasCompletedOnboarding() async -> Bool
    func markOnboardingCompleted() async
    func isPlacementTestRequested() async -> Bool
    func setPlacementTestRequested(_ requested: Bool) async
}

/// Lưu bằng `UserDefaults`.
final class DefaultAppPreferencesRepository: AppPreferencesRepository {
    private enum Key {
        static let onboardingCompleted = "preferences.onboardingCompleted"
        static let placementTestRequested = "preferences.placementTestRequested"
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

    func isPlacementTestRequested() async -> Bool {
        defaults.bool(forKey: Key.placementTestRequested)
    }

    func setPlacementTestRequested(_ requested: Bool) async {
        defaults.set(requested, forKey: Key.placementTestRequested)
    }
}
