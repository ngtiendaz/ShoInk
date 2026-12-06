import Foundation
import Observation

/// Tab Learn (gốc): tổng quan trạng thái học + danh sách bộ từ (`LEARN_PLAN.md` §3.1).
@Observable
@MainActor
final class LearnViewModel {
    struct DeckItem: Identifiable, Hashable {
        var id: Deck.ID { deck.id }
        let deck: Deck
        /// "N5" hoặc "N3–N1".
        let level: String?
        let wordCount: Int
        let knownCount: Int

        var title: String { deck.title.current ?? "" }
        var progress: Double { wordCount == 0 ? 0 : Double(knownCount) / Double(wordCount) }
    }

    enum Phase {
        case loading
        case loaded
        case failed(AppError)
    }

    private(set) var phase: Phase = .loading
    private(set) var decks: [DeckItem] = []
    /// Số từ (khác nhau, trong mọi bộ) theo trạng thái học.
    private(set) var counts: [StudyStatus: Int] = [:]

    private let learn: any LearnRepository
    private let words: any WordRepository
    private let router: Router

    init(learn: any LearnRepository, words: any WordRepository, router: Router) {
        self.learn = learn
        self.words = words
        self.router = router
    }

    func count(_ status: StudyStatus) -> Int { counts[status] ?? 0 }

    /// Gọi mỗi lần màn hiện lại (sau Flashcards / Quiz) để cập nhật tiến độ; không nháy loading khi đã có dữ liệu.
    func load() async {
        if decks.isEmpty { phase = .loading }
        do {
            let allDecks = try await learn.decks()
            let wordIds = Array(Set(allDecks.flatMap(\.wordIds)))
            let deckWords = try await words.words(ids: wordIds)
            let levels = Dictionary(deckWords.map { ($0.id, $0.jlpt) }, uniquingKeysWith: { first, _ in first })
            let statuses = try await learn.statuses(for: wordIds)

            decks = allDecks.map { deck in
                DeckItem(
                    deck: deck,
                    level: JLPTLevel.rangeLabel(deck.wordIds.compactMap { levels[$0] }),
                    wordCount: deck.wordIds.count,
                    knownCount: deck.wordIds.filter { statuses[$0] == .known }.count)
            }
            counts = Dictionary(grouping: statuses.values, by: { $0 }).mapValues(\.count)
            phase = .loaded
        } catch {
            phase = .failed(error as? AppError ?? .unknown)
        }
    }

    func open(_ item: DeckItem) {
        router.push(.deck(id: item.id))
    }
}
