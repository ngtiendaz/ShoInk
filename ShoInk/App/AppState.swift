import Observation

/// Trạng thái khởi động — quyết định RootView hiện Onboarding, Sign in hay MainTabView.
/// Splash → (lần đầu trên máy) Onboarding → Sign in → MainTabView (ONBOARDING_PLAN §5).
@Observable
final class AppState {
    enum Phase: Equatable {
        case launching, onboarding, signedOut, signedIn
    }

    private(set) var phase: Phase = .launching

    #if DEBUG
        /// TẠM (2026-12-04): luôn mở Onboarding mỗi lần chạy app để chủ dự án kiểm tra. Đặt `false` / xoá khi xong.
        static let forcesOnboarding = true
    #endif

    /// Đã đăng nhập → vào app (bỏ qua onboarding); chưa: lần đầu → Onboarding, còn lại → Sign in.
    func restore(using auth: any AuthRepository, preferences: any AppPreferencesRepository) async {
        #if DEBUG
            if Self.forcesOnboarding {
                phase = .onboarding
                return
            }
        #endif
        if (try? await auth.currentProfile()) != nil {
            phase = .signedIn
        } else if await preferences.hasCompletedOnboarding() {
            phase = .signedOut
        } else {
            phase = .onboarding
        }
    }

    /// Xem lại phần giới thiệu (DebugLaunch; sau này có thể mở từ Me).
    func showOnboarding() {
        phase = .onboarding
    }

    /// Xong / Skip onboarding → Sign in.
    func didFinishOnboarding() {
        phase = .signedOut
    }

    func didSignIn() {
        phase = .signedIn
    }

    /// Đăng xuất → Sign in (không hiện lại onboarding).
    func didSignOut() {
        phase = .signedOut
    }
}
