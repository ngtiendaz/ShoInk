import Foundation

/// Mọi màn có thể push. Associated value chỉ là id, không truyền object lớn.
enum Route: Hashable {
    /// 2 · Word of the day
    case word(id: Word.ID)
    /// 3 · Writing practice (luyện viết các ký tự của từ)
    case writing(wordId: Word.ID)
    /// 4 · Copy the phrase
    case phrase(id: Phrase.ID)
    /// 7 · Session complete
    case sessionComplete
    /// 9 · New entry (English)
    case journalNew
    /// 10 · Entry in Japanese
    case journalEntry(id: JournalEntry.ID)
    /// Chép tay câu nhật ký (dùng lại màn chép câu)
    case journalCopy(entryId: JournalEntry.ID)
    /// Me › Credits & data licenses
    case credits
}
