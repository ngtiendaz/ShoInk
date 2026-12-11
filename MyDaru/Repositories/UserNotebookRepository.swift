import Foundation

/// Sổ tay người dùng tự tạo (Phase 2: SwiftData + CloudKit private database).
protocol UserNotebookRepository: Sendable {
    /// Mọi sổ, sổ dùng gần nhất trước.
    func notebooks() async throws -> [UserNotebook]
    /// Tạo sổ mới (đứng đầu danh sách). `japaneseName` rỗng → `nil`.
    func create(name: String, japaneseName: String?, cover: UserNotebook.Cover) async throws -> UserNotebook
}
