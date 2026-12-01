import Foundation

struct UserProfile: Identifiable, Hashable, Sendable {
    enum SyncStatus: String, Hashable, Sendable {
        case synced, syncing, localOnly
    }

    let id: String
    var displayName: String
    var isSignedIn: Bool
    var syncStatus: SyncStatus
}
