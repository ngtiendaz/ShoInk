import Foundation
import Observation

/// Learn › Deck detail: thông tin bộ, tiến độ, chọn kiểu học (Flashcards / Quiz), danh sách từ.
@Observable
@MainActor
final class DeckViewModel {
    struct WordItem: Identifiable, Hashable {
        var id: Word.ID { word.id }
        let word: Word
        let status: StudyStatus

        var meaning: String { word.meanings.joined }
    }

    enum Phase {
        case loading
        case loaded
        case failed(AppError)
    }

    private(set) var phase: Phase = .loading
    private(set) var deck: Deck?
    private(set) var items: [WordItem] = []

    private let deckId: Deck.ID
    private let learn: any LearnRepository
    private let words: any WordRepository
    private let router: Router

    init(deckId: Deck.ID, learn: any LearnRepository, words: any WordRepository, router: Router) {
        self.deckId = deckId
        self.learn = learn
        self.words = words
        self.router = router
    }

    var japanese: String { deck?.japanese ?? "" }
    var title: String { deck?.title.current ?? "" }
    var summary: String { deck?.summary.current ?? "" }
    var level: String? { JLPTLevel.rangeLabel(items.map(\.word.jlpt)) }
    var wordCount: Int { items.count }
    var progress: Double { items.isEmpty ? 0 : Double(count(.known)) / Double(items.count) }
    /// Quiz cần ít nhất một từ (đáp án nhiễu lấy từ cả kho).
    var canStudy: Bool { !items.isEmpty }

    func count(_ status: StudyStatus) -> Int { items.filter { $0.status == status }.count }

    func load() async {
        if items.isEmpty { phase = .loading }
        do {
            let deck = try await learn.deck(id: deckId)
            let deckWords = try await words.words(ids: deck.wordIds)
            let statuses = try await learn.statuses(for: deck.wordIds)
            self.deck = deck
            items = deckWords.map { WordItem(word: $0, status: statuses[$0.id] ?? .new) }
            phase = .loaded
        } catch {
            phase = .failed(error as? AppError ?? .unknown)
        }
    }

    func startFlashcards() {
        guard canStudy else { return }
        router.push(.flashcards(deckId: deckId))
    }

    func startQuiz() {
        guard canStudy else { return }
        router.push(.quiz(deckId: deckId))
    }

    /// Chạm một từ trong danh sách → chi tiết từ toàn màn hình.
    func open(_ item: WordItem) {
        router.showWord(item.id)
    }

    func back() {
        router.pop()
    }
}
