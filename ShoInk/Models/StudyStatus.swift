import Foundation

/// Trạng thái học của một từ ở tab Learn (chưa học → đang học → đã thuộc). Không có bản ghi = `.new`.
enum StudyStatus: String, CaseIterable, Codable, Hashable, Sendable {
    case new
    case learning
    case known
}

/// Kết quả một lần học từ ở tab Learn; `Logic/StudyProgress` đổi nó thành trạng thái mới.
enum StudyOutcome: Hashable, Sendable {
    /// Flashcards: vuốt phải / "Know".
    case flashcardKnow
    /// Flashcards: vuốt trái / "Still learning".
    case flashcardStillLearning
    /// Quiz: trả lời đúng ngay lần đầu.
    case quizCorrect
    /// Quiz: trả lời sai lần đầu.
    case quizWrong
}
