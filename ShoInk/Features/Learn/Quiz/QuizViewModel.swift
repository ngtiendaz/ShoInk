import Foundation
import Observation

/// Learn › Quiz: trắc nghiệm 4 đáp án; câu sai quay lại cuối lượt một lần; điểm tính lần đầu (`LEARN_PLAN.md` §3.4).
@Observable
@MainActor
final class QuizViewModel {
    enum Phase {
        case loading
        case answering
        case finished
        case failed(AppError)
    }

    /// Trạng thái hiển thị của một phương án.
    enum OptionState: Hashable {
        case idle
        /// Đáp án đúng (sau khi đã chọn).
        case correct
        /// Phương án người dùng chọn sai.
        case wrong
        /// Phương án khác, làm mờ sau khi đã chọn.
        case dimmed
    }

    private(set) var phase: Phase = .loading
    private(set) var deckTitle = ""
    private(set) var run = QuizRun(questions: [])
    /// Kết quả lần chọn vừa rồi (`nil` khi chưa chọn) — thanh phản hồi đáy màn.
    private(set) var lastAnswer: QuizRun.Answer?

    private let deckId: Deck.ID
    private let learn: any LearnRepository
    private let words: any WordRepository
    private let speech: any SpeechServicing
    private let router: Router
    private let now: () -> Date
    private var deckWords: [Word] = []
    private var pool: [Word] = []
    private var generator = SystemRandomNumberGenerator()

    init(
        deckId: Deck.ID, learn: any LearnRepository, words: any WordRepository, speech: any SpeechServicing,
        router: Router, now: @escaping () -> Date = { .now }
    ) {
        self.deckId = deckId
        self.learn = learn
        self.words = words
        self.speech = speech
        self.router = router
        self.now = now
    }

    // MARK: - Derived state

    var question: QuizQuestion? { run.current }
    var position: Int { run.position }
    var total: Int { run.total }
    var progress: Double { total == 0 ? 0 : Double(run.index) / Double(total) }
    var isAnswered: Bool { run.isAnswered }
    var score: Int { run.correctOnFirstTry }
    var questionCount: Int { run.questionCount }
    var missedWords: [Word] { run.missed.map(\.word) }

    func state(ofOption index: Int) -> OptionState {
        guard let question, let selected = run.selectedIndex else { return .idle }
        if index == question.correctIndex { return .correct }
        if index == selected { return .wrong }
        return .dimmed
    }

    // MARK: - Actions

    func load() async {
        guard case .loading = phase else { return }
        do {
            let deck = try await learn.deck(id: deckId)
            deckTitle = deck.title.current ?? ""
            deckWords = try await words.words(ids: deck.wordIds)
            pool = try await words.allWords()
            startRun()
        } catch {
            phase = .failed(error as? AppError ?? .unknown)
        }
    }

    /// Chọn đáp án: lần đầu gặp câu thì ghi trạng thái học; đúng thì đọc to cách đọc.
    func select(_ index: Int) async {
        guard case .answering = phase, let question, let answer = run.answer(index) else { return }
        lastAnswer = answer
        if answer.isCorrect { speech.speak(question.word.reading) }
        guard case .firstTry(let correct) = answer else { return }
        do {
            try await learn.record(correct ? .quizCorrect : .quizWrong, for: question.word.id, at: now())
        } catch {
            phase = .failed(error as? AppError ?? .unknown)
        }
    }

    func next() {
        guard run.isAnswered else { return }
        run.advance()
        lastAnswer = nil
        if run.isFinished {
            phase = .finished
        } else {
            playPromptIfListening()
        }
    }

    /// Lượt mới, câu hỏi sinh lại.
    func tryAgain() {
        startRun()
    }

    /// Đọc to từ của câu hiện tại (nút loa ở đề `listening`, hoặc sau khi đã trả lời).
    func listen() {
        guard let question else { return }
        speech.speak(question.word.reading)
    }

    /// Chạm một từ trong "Missed words" → chi tiết từ toàn màn hình.
    func open(_ word: Word) {
        router.showWord(word.id)
    }

    func close() {
        speech.stop()
        router.pop()
    }

    // MARK: - Private

    private func startRun() {
        run = QuizRun(questions: QuizGenerator.questions(for: deckWords, pool: pool, using: &generator))
        lastAnswer = nil
        phase = run.isFinished ? .finished : .answering
        playPromptIfListening()
    }

    private func playPromptIfListening() {
        guard question?.kind == .listening else { return }
        listen()
    }
}
