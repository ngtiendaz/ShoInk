import Foundation

/// TẠM (2026-12-10): sổ tay giữ trong bộ nhớ (4 sổ mẫu ban đầu) — tạo được sổ mới nhưng tắt app là mất;
/// Phase 2 thay bằng SwiftData + CloudKit. Chưa có trong `MockData.json`.
actor MockUserNotebookRepository: UserNotebookRepository {
    private var stored: [UserNotebook] = [
        UserNotebook(id: "nb-n5", name: "JLPT N5", japaneseName: "日本語 N5", cover: .indigo, wordCount: 48),
        UserNotebook(id: "nb-travel", name: "Travel", japaneseName: "旅行", cover: .ochre, wordCount: 21),
        UserNotebook(id: "nb-anime", name: "Anime lines", japaneseName: nil, cover: .moss, wordCount: 12),
        UserNotebook(id: "nb-cooking", name: "Cooking", japaneseName: "料理", cover: .charcoal, wordCount: 9),
    ]

    func notebooks() async throws -> [UserNotebook] {
        stored
    }

    func create(name: String, japaneseName: String?, cover: UserNotebook.Cover) async throws -> UserNotebook {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { throw AppError.unknown }
        let japanese = japaneseName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let notebook = UserNotebook(
            id: "nb-\(UUID().uuidString)", name: trimmedName,
            japaneseName: (japanese?.isEmpty ?? true) ? nil : japanese, cover: cover, wordCount: 0)
        stored.insert(notebook, at: 0)
        return notebook
    }
}
