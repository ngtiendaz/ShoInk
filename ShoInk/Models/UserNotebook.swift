import Foundation

/// Sổ tay người dùng tự tạo (PIVOT_PLAN: sổ tay tự tạo + SRS). Phase 2 lưu SwiftData + CloudKit;
/// hiện là dữ liệu giả trong `MockUserNotebookRepository`.
struct UserNotebook: Identifiable, Hashable, Sendable {
    typealias ID = String

    /// Màu bìa da người dùng chọn khi tạo sổ (màu thật nằm ở DesignSystem — `Color.sho.notebookCover`).
    enum Cover: String, CaseIterable, Hashable, Sendable {
        case indigo, ochre, moss, charcoal
    }

    let id: ID
    /// Tên người dùng đặt ("JLPT N5", "Travel").
    let name: String
    /// Tên phụ tiếng Nhật tuỳ chọn ("日本語 N5") — dữ liệu, không dịch.
    let japaneseName: String?
    let cover: Cover
    let wordCount: Int
}
