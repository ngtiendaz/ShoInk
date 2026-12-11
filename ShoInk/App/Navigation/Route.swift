import Foundation

/// Mọi màn có thể push. Associated value chỉ là id, không truyền object lớn.
enum Route: Hashable {
    /// 2 · Word of the day
    case word(id: Word.ID)
    /// 3 · Writing practice (luyện viết các ký tự của từ)
    case writing(wordId: Word.ID)
    /// 4 · Copy the phrase
    case phrase(id: Phrase.ID)
    /// 6 · Review (ôn tập SRS) — mở từ Notebook; không thuộc phiên ngày (2026-12-04)
    case review
    /// 9 · New entry (English)
    case journalNew
    /// 10 · Entry in Japanese
    case journalEntry(id: JournalEntry.ID)
    /// Chép tay câu nhật ký (dùng lại màn chép câu)
    case journalCopy(entryId: JournalEntry.ID)
    /// Notebook › My notebooks (lưới sổ tay 2 cột + FAB tạo sổ). `create` → mở sẵn sheet "New notebook".
    case notebooks(create: Bool = false)
    /// Notebook › By topic › See all (mọi chủ đề, danh sách dọc)
    case topics
    /// Learn › Deck detail (bộ từ)
    case deck(id: Deck.ID)
    /// Learn › Flashcards của một bộ
    case flashcards(deckId: Deck.ID)
    /// Learn › Quiz trắc nghiệm 4 đáp án của một bộ
    case quiz(deckId: Deck.ID)
    /// 11 · Me & settings — mở bằng avatar góc trên phải màn gốc, push trong stack tab đang mở (pivot 2026-12-09)
    case me
    /// Me › Credits & data licenses
    case credits
}
