import Foundation

final class MockSettingsRepository: SettingsRepository {
    private let database: MockDatabase

    init(database: MockDatabase) {
        self.database = database
    }

    func settings() async throws -> UserSettings {
        database.settings
    }

    func update(_ settings: UserSettings) async throws -> UserSettings {
        database.settings = settings
        return settings
    }
}
