import Foundation

/// Một hàng từ trong Notebook (kết quả tìm kiếm, danh sách Learning / Known).
struct NotebookWordItem: Identifiable, Hashable {
    enum Status: Hashable {
        /// Có thẻ ôn, khoảng ôn < 21 ngày.
        case learning
        /// Có thẻ ôn, khoảng ôn ≥ 21 ngày (`ReviewCard.isKnown`).
        case known

        init(card: ReviewCard) {
            self = card.isKnown ? .known : .learning
        }

        var title: LocalizedStringResource {
            switch self {
            case .learning: LocalizedStringResource("learning", comment: "Notebook word status chip: word is in reviews")
            case .known: LocalizedStringResource("known", comment: "Notebook word status chip: word is well remembered")
            }
        }
    }

    let id: Word.ID
    let kanji: String
    let kana: String
    let meaning: String
    /// `nil` = chưa có trong ôn tập (từ tra được trong kho từ).
    let status: Status?

    init(word: Word, status: Status?) {
        id = word.id
        kanji = word.written
        kana = word.reading
        meaning = word.meanings.joined
        self.status = status
    }
}

/// Từ đang mở trong bottom sheet chi tiết (`.sheet(item:)`).
struct WordDetailItem: Identifiable, Hashable {
    let id: Word.ID
}
