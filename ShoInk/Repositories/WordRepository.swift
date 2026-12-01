import Foundation

/// Từ vựng và ký tự (dữ liệu đóng gói, chỉ đọc).
protocol WordRepository: Sendable {
    func word(id: Word.ID) async throws -> Word
    func words(ids: [Word.ID]) async throws -> [Word]
    /// Thông tin + nét chữ của từng ký tự, theo đúng thứ tự truyền vào.
    func characters(_ characters: [String]) async throws -> [Kanji]
}
