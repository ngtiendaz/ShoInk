import Foundation

final class MockAuthRepository: AuthRepository {
    private let database: MockDatabase

    init(database: MockDatabase) {
        self.database = database
    }

    func currentProfile() async throws -> UserProfile? {
        database.profile.isSignedIn ? database.profile : nil
    }

    func signInWithApple() async throws -> UserProfile {
        try await Task.sleep(for: database.signInDelay)
        database.profile.isSignedIn = true
        database.profile.syncStatus = .synced
        return database.profile
    }

    func signOut() async throws {
        database.profile.isSignedIn = false
    }
}
