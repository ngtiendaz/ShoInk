import Observation

/// Trạng thái phiên đăng nhập — quyết định RootView hiện Sign in hay MainTabView.
@Observable
final class AppState {
    enum Phase: Equatable {
        case launching, signedOut, signedIn
    }

    private(set) var phase: Phase = .launching

    func restore(using auth: any AuthRepository) async {
        let profile = try? await auth.currentProfile()
        phase = profile == nil ? .signedOut : .signedIn
    }

    func didSignIn() {
        phase = .signedIn
    }

    func didSignOut() {
        phase = .signedOut
    }
}
