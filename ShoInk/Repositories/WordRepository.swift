import Foundation

/// Từ vựng và ký tự (dữ liệu đóng gói, chỉ đọc).
protocol WordRepository: Sendable {
    func word(id: Word.ID) async throws -> Word
    func words(ids: [Word.ID]) async throws -> [Word]
    /// Cả kho từ (Learn › Quiz lấy đáp án nhiễu từ đây).
    func allWords() async throws -> [Word]
    /// Thông tin + nét chữ của từng ký tự, theo đúng thứ tự truyền vào.
    func characters(_ characters: [String]) async throws -> [Kanji]
    /// Tra từ (Notebook › Search): nghĩa tiếng Anh/ngôn ngữ khác, kana, kanji hoặc romaji → từ khớp nhất trước.
    func search(_ query: String, limit: Int) async throws -> [Word]
}
