import Foundation

/// Learn › lộ trình (PIVOT_PLAN §3, `design/screens/LearnPath.html`, chốt 2026-12-11): một chương của một cấp
/// (vd. N5 · Chapter 1 · 基本の言葉 Basic words) gồm các bài theo thứ tự, checkpoint xen giữa, bài kiểm tra cuối.
/// Nội dung đóng gói, chỉ đọc.
struct Chapter: Identifiable, Hashable, Sendable {
    let id: String
    let level: JLPTLevel
    /// Số thứ tự trong cấp, từ 1.
    let number: Int
    /// Tên Nhật (基本の言葉) — dữ liệu, không dịch.
    let japanese: String
    let title: Localized<String>
    /// Theo thứ tự học.
    let lessons: [Lesson]
}

/// Một bài trong chương. Bài sau chỉ mở khi xong bài trước (`Logic/LessonPath`).
struct Lesson: Identifiable, Hashable, Sendable {
    enum Kind: String, Hashable, Sendable {
        /// Bài thường — nút tròn, chữ số Nhật 一 二 三…
        case lesson
        /// 関 Checkpoint xen giữa chương.
        case checkpoint
        /// 試 Bài kiểm tra cuối chương.
        case chapterTest
    }

    let id: String
    let kind: Kind
    /// Tên Nhật (時間と曜日) — dữ liệu, không dịch.
    let japanese: String
    let title: Localized<String>
    /// Từ mới của bài (vào SRS khi học xong).
    let wordIds: [Word.ID]
    /// Điểm ngữ pháp (〜は〜です) — dữ liệu, không dịch; `nil` khi bài không có bước ngữ pháp.
    let grammar: String?
    /// Các bước theo thứ tự (PIVOT_PLAN §3.2); thiếu bước nếu không có nội dung.
    let steps: [LessonStep]
    /// Thời lượng ước tính (phút).
    let minutes: Int
    /// TẠM (Phase 1): chưa có màn Lesson — "Start" mở Flashcards của bộ từ này.
    let deckId: Deck.ID?
}

/// Bước của một bài (PIVOT_PLAN §3.2).
enum LessonStep: String, CaseIterable, Hashable, Sendable {
    case newWords, grammar, writing, quiz, listenWrite, speaking
}
