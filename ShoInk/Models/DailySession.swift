import Foundation

/// Phiên học hôm nay: 3 bước Từ mới → Luyện viết → Chép câu. Ôn tập (Review) độc lập ở Notebook, không thuộc
/// phiên (chốt 2026-12-04, SCREEN_FLOWS §0).
struct DailySession: Hashable, Sendable {
    enum StepKind: String, CaseIterable, Hashable, Sendable {
        case newWord, write, copy
    }

    enum StepStatus: String, Hashable, Sendable {
        case notStarted, inProgress, done
    }

    struct Step: Hashable, Sendable {
        let kind: StepKind
        var status: StepStatus
        var progress: Int?
        var total: Int?
    }

    let date: Date
    let wordId: Word.ID
    let phraseId: Phrase.ID
    var steps: [Step]
    var minutesSoFar: Int
    var charactersWritten: Int
    var wordsReviewed: Int
    /// 0…1, `nil` khi chưa viết nét nào.
    var strokeAccuracy: Double?

    func step(_ kind: StepKind) -> Step? { steps.first { $0.kind == kind } }
    var isComplete: Bool { steps.allSatisfy { $0.status == .done } }
    /// Bước đang làm (bước đầu tiên chưa xong).
    var currentStep: StepKind? { steps.first { $0.status != .done }?.kind }
}
