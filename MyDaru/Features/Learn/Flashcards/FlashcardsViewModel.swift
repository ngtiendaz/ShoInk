import Foundation
import Observation

/// Learn › Flashcards: lật thẻ, Know / Still learning, lượt sau học lại thẻ chưa thuộc (`LEARN_PLAN.md` §3.3).
@Observable
@MainActor
final class FlashcardsViewModel {
    enum Phase {
        case loading
        case studying
        /// Hết một lượt — xem tổng kết, học tiếp thẻ Still learning hoặc Done.
        case roundFinished
        case failed(AppError)
    }

    private(set) var phase: Phase = .loading
    private(set) var deckTitle = ""
    private(set) var isFlipped = false
    private(set) var round = FlashcardRound<Word.ID>(cards: [])

    private let deckId: Deck.ID
    private let learn: any LearnRepository
    private let words: any WordRepository
    private let speech: any SpeechServicing
    private let router: Router
    private let now: () -> Date
    private var wordsById: [Word.ID: Word] = [:]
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

    var currentWord: Word? { round.current.flatMap { wordsById[$0] } }
    var position: Int { round.position }
    var total: Int { round.count }
    /// Tiến độ trong lượt: số thẻ đã chấm / tổng.
    var progress: Double { total == 0 ? 0 : Double(round.index) / Double(total) }
    var knownCount: Int { round.known.count }
    var stillLearningCount: Int { round.stillLearning.count }
    var canPracticeAgain: Bool { round.canPracticeAgain }
    /// Khoá thẻ đang xem để View làm hiệu ứng chuyển thẻ (cùng từ ở lượt sau vẫn là thẻ mới).
    var cardKey: String { "\(round.round)-\(round.index)" }

    // MARK: - Actions

    func load() async {
        guard case .loading = phase else { return }
        do {
            let deck = try await learn.deck(id: deckId)
            let deckWords = try await words.words(ids: deck.wordIds)
            deckTitle = deck.title.current ?? ""
            wordsById = Dictionary(deckWords.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            round = FlashcardRound(cards: deckWords.map(\.id).shuffled(using: &generator))
            isFlipped = false
            phase = round.isRoundFinished ? .roundFinished : .studying
        } catch {
            phase = .failed(error as? AppError ?? .unknown)
        }
    }

    func flip() {
        isFlipped.toggle()
    }

    /// Know (`true`) / Still learning (`false`): chuyển thẻ ngay, rồi ghi trạng thái học.
    func mark(known: Bool) async {
        guard case .studying = phase, let wordId = round.current else { return }
        round.mark(known: known)
        isFlipped = false
        if round.isRoundFinished { phase = .roundFinished }
        do {
            try await learn.record(known ? .flashcardKnow : .flashcardStillLearning, for: wordId, at: now())
        } catch {
            phase = .failed(error as? AppError ?? .unknown)
        }
    }

    /// Lượt mới chỉ với thẻ Still learning.
    func practiceAgain() {
        guard round.canPracticeAgain else { return }
        round.startNextRound(using: &generator)
        isFlipped = false
        phase = .studying
    }

    func listen() {
        guard let word = currentWord else { return }
        speech.speak(word.reading)
    }

    func close() {
        speech.stop()
        router.pop()
    }
}
