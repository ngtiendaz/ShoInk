import Foundation

/// Luật đổi trạng thái học ở tab Learn (`LEARN_PLAN.md` §4).
///
/// - Flashcards "Know" → đã thuộc; "Still learning" → đang học.
/// - Quiz đúng: chưa học → đang học (nhận ra được chưa phải là thuộc); đang học / đã thuộc → đã thuộc.
/// - Quiz sai → đang học.
enum StudyProgress {
    static func next(_ current: StudyStatus, after outcome: StudyOutcome) -> StudyStatus {
        switch outcome {
        case .flashcardKnow:
            .known
        case .flashcardStillLearning, .quizWrong:
            .learning
        case .quizCorrect:
            current == .new ? .learning : .known
        }
    }
}
