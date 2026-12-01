import Foundation
import Observation

/// 0 · Sign in — chọn cấp JLPT rồi đăng nhập bằng Apple (Phase 1: mock).
@Observable @MainActor
final class SignInViewModel {
    enum Status: Equatable {
        case idle
        case signingIn
        case failed(AppError)
    }

    let levels: [JLPTLevel] = JLPTLevel.allCases
    private(set) var selectedLevel: JLPTLevel = .n5
    private(set) var status: Status = .idle

    var isSigningIn: Bool { status == .signingIn }

    private let settingsRepository: any SettingsRepository
    private let auth: any AuthRepository
    private let onSignedIn: () -> Void

    init(settings: any SettingsRepository, auth: any AuthRepository, onSignedIn: @escaping () -> Void) {
        self.settingsRepository = settings
        self.auth = auth
        self.onSignedIn = onSignedIn
    }

    /// Chọn sẵn cấp đang lưu trong cài đặt.
    func load() async {
        guard let settings = try? await settingsRepository.settings() else { return }
        selectedLevel = settings.jlptLevel
    }

    func select(_ level: JLPTLevel) {
        guard !isSigningIn else { return }
        selectedLevel = level
    }

    func signIn() async {
        guard !isSigningIn else { return }
        status = .signingIn
        do {
            var settings = try await settingsRepository.settings()
            settings.jlptLevel = selectedLevel
            try await settingsRepository.update(settings)
            _ = try await auth.signInWithApple()
            status = .idle
            onSignedIn()
        } catch {
            status = .failed(error as? AppError ?? .unknown)
        }
    }
}
