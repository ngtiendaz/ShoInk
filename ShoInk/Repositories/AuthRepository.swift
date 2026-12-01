import Foundation

/// Đăng nhập (Phase 3: Sign in with Apple thật).
protocol AuthRepository: Sendable {
    func currentProfile() async throws -> UserProfile?
    func signInWithApple() async throws -> UserProfile
    func signOut() async throws
}
