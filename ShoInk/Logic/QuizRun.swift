import Foundation

/// Một lượt Quiz: lần lượt từng câu; câu trả lời sai lần đầu được đưa lại **cuối lượt một lần**.
/// Điểm chỉ tính lần trả lời đầu tiên của mỗi câu.
struct QuizRun {
    /// Kết quả của một lần chọn đáp án.
    enum Answer: Equatable {
        /// Lần đầu gặp câu này — kết quả này đổi trạng thái học của từ.
        case firstTry(correct: Bool)
        /// Câu làm lại (đã sai trước đó) — không tính điểm.
        case retry(correct: Bool)

        var isCorrect: Bool {
            switch self {
            case .firstTry(let correct), .retry(let correct): correct
            }
        }
    }

    private(set) var queue: [QuizQuestion]
    private(set) var index = 0
    /// Đáp án người dùng chọn cho câu hiện tại (`nil` = chưa chọn).
    private(set) var selectedIndex: Int?
    /// Câu sai lần đầu, theo thứ tự gặp.
    private(set) var missed: [QuizQuestion] = []
    private(set) var correctOnFirstTry = 0
    /// Số câu khác nhau trong lượt (không tính câu làm lại).
    let questionCount: Int

    private var seen: Set<QuizQuestion.ID> = []

    init(questions: [QuizQuestion]) {
        queue = questions
        questionCount = questions.count
    }

    var current: QuizQuestion? { queue.indices.contains(index) ? queue[index] : nil }
    var isAnswered: Bool { selectedIndex != nil }
    var isFinished: Bool { index >= queue.count }
    /// Vị trí 1-based ("3 / 8"); tổng tăng khi có câu làm lại.
    var position: Int { min(index + 1, queue.count) }
    var total: Int { queue.count }

    /// Chọn đáp án cho câu hiện tại. Trả `nil` khi đã chọn rồi hoặc hết lượt.
    @discardableResult
    mutating func answer(_ optionIndex: Int) -> Answer? {
        guard let question = current, selectedIndex == nil, question.options.indices.contains(optionIndex) else {
            return nil
        }
        selectedIndex = optionIndex
        let correct = optionIndex == question.correctIndex
        let isFirstTry = seen.insert(question.id).inserted
        guard isFirstTry else { return .retry(correct: correct) }
        if correct {
            correctOnFirstTry += 1
        } else {
            missed.append(question)
            queue.append(question)
        }
        return .firstTry(correct: correct)
    }

    /// Sang câu kế (chỉ sau khi đã chọn đáp án).
    mutating func advance() {
        guard isAnswered else { return }
        selectedIndex = nil
        index += 1
    }
}
