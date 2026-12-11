import Foundation
import Observation

/// 0 · Sign in — đăng nhập bằng Apple (Phase 1: mock). Mục tiêu ngày / test xếp lớp đã chọn ở màn cuối Onboarding.
@Observable @MainActor
final class SignInViewModel {
    enum Status: Equatable {
        case idle
        case signingIn
        case failed(AppError)
    }

    private(set) var status: Status = .idle

    var isSigningIn: Bool { status == .signingIn }

    private let auth: any AuthRepository
    private let onSignedIn: () -> Void

    init(auth: any AuthRepository, onSignedIn: @escaping () -> Void) {
        self.auth = auth
        self.onSignedIn = onSignedIn
    }

    func signIn() async {
        guard !isSigningIn else { return }
        status = .signingIn
        do {
            _ = try await auth.signInWithApple()
            status = .idle
            onSignedIn()
        } catch {
            status = .failed(error as? AppError ?? .unknown)
        }
    }
}
