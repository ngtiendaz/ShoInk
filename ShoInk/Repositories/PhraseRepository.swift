import Foundation

/// Câu của ngày (dữ liệu đóng gói, chỉ đọc).
protocol PhraseRepository: Sendable {
    func phrase(id: Phrase.ID) async throws -> Phrase
    func phrases() async throws -> [Phrase]
}
