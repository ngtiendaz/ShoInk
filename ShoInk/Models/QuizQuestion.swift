import Foundation

/// Một câu trắc nghiệm 4 đáp án ở tab Learn (`Logic/QuizGenerator` sinh).
struct QuizQuestion: Identifiable, Hashable, Sendable {
    enum Kind: CaseIterable, Hashable, Sendable {
        /// Đề: chữ Nhật → chọn nghĩa.
        case meaning
        /// Đề: nghĩa → chọn chữ Nhật.
        case word
        /// Đề: chữ Nhật → chọn cách đọc (kana). Bỏ với từ toàn kana.
        case reading
        /// Đề: nghe phát âm → chọn chữ Nhật.
        case listening
    }

    struct Option: Hashable, Sendable {
        let wordId: Word.ID
        /// Chữ hiển thị của phương án (nghĩa, chữ Nhật hoặc kana tuỳ `Kind`).
        let text: String
    }

    var id: String { "\(word.id)#\(kind)" }
    let word: Word
    let kind: Kind
    let options: [Option]
    let correctIndex: Int

    var correctOption: Option { options[correctIndex] }

    /// Phương án hiển thị bằng chữ Nhật (font Kanji) hay bằng ngôn ngữ người dùng.
    var optionsAreJapanese: Bool { kind != .meaning }
}
