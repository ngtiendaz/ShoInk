import Foundation

/// Cài đặt học của người dùng (đồng bộ CloudKit).
protocol SettingsRepository: Sendable {
    func settings() async throws -> UserSettings
    @discardableResult
    func update(_ settings: UserSettings) async throws -> UserSettings
}
