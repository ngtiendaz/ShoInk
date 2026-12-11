import Foundation
import Observation

/// 5 · Notebook — dashboard mức nhớ (`design/screens/NotebookDashboard.html`, phương án B chốt 2026-12-11):
/// tổng số từ + thanh chồng, hàng 4 ô Known · Learning · Tricky · Saved (chỉ để xem), kệ "My notebooks",
/// "By topic" (bộ từ theo chủ đề, cuộn ngang) và "By JLPT level" (N5 → N1, cuộn ngang).
/// Phân nhóm theo `WordMasteryRules` (một định nghĩa dùng chung).
@Observable
@MainActor
final class NotebookViewModel {
    /// Một bộ từ theo chủ đề (Learn deck) — "x / y known" theo `WordMasteryRules`.
    struct TopicItem: Identifiable, Hashable {
        let id: Deck.ID
        /// Tên Nhật (自然) — dữ liệu, không dịch.
        let japanese: String
        let title: String
        let wordCount: Int
        let knownCount: Int
    }

    /// Một cấp JLPT: số từ của cấp trong kho từ + số đã thuộc.
    struct LevelItem: Identifiable, Hashable {
        var id: JLPTLevel { level }
        let level: JLPTLevel
        let wordCount: Int
        let knownCount: Int
        /// Cấp đang học theo lộ trình (`WordMasteryRules.learningLevel`).
        let isCurrent: Bool
        /// Khó hơn cấp hiện tại → hiện ổ khoá (chưa mở).
        let isLocked: Bool
    }

    struct Content {
        let summary: WordMasteryRules.Summary
        /// Kệ "My notebooks" (sổ người dùng tự tạo).
        let notebooks: [UserNotebook]
        let topics: [TopicItem]
        /// Đủ N5 → N1.
        let levels: [LevelItem]
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    private(set) var state: ViewState = .loading

    private let reviews: any ReviewRepository
    private let words: any WordRepository
    private let notebooks: any UserNotebookRepository
    private let learn: any LearnRepository
    private let router: Router
    private let now: () -> Date
    private var hasLoaded = false

    init(
        reviews: any ReviewRepository,
        words: any WordRepository,
        notebooks: any UserNotebookRepository,
        learn: any LearnRepository,
        router: Router,
        now: @escaping () -> Date = { .now }
    ) {
        self.reviews = reviews
        self.words = words
        self.notebooks = notebooks
        self.learn = learn
        self.router = router
        self.now = now
    }

    var isTabSelected: Bool { router.selectedTab == .notebook }

    // MARK: - Actions

    /// Tải lần đầu và mỗi khi tab Notebook được chọn lại (số liệu đổi sau khi học / ôn).
    func appear() async {
        guard !hasLoaded || isTabSelected else { return }
        await load()
    }

    func load() async {
        hasLoaded = true
        if case .failed = state { state = .loading }
        do {
            let cards = try await reviews.allCards()
            // TẠM: sổ chưa lưu danh sách từ (Phase 2) → chưa biết từ nào "chỉ lưu, chưa ôn" → Saved = 0.
            let summary = WordMasteryRules.summarize(cards: cards, savedWordIds: [], now: now())
            let known = WordMasteryRules.knownWordIds(cards: cards)
            let topics = Self.topics(from: try await learn.decks(), knownWordIds: known)
            let progress = WordMasteryRules.levelProgress(words: try await words.allWords(), knownWordIds: known)
            let currentLevel = WordMasteryRules.learningLevel(progress: progress)
            let levels = JLPTLevel.allCases.map { level in
                LevelItem(
                    level: level, wordCount: progress[level]?.total ?? 0, knownCount: progress[level]?.known ?? 0,
                    isCurrent: level == currentLevel,
                    isLocked: level.isHarder(than: currentLevel))
            }

            state = .loaded(
                Content(
                    summary: summary, notebooks: try await notebooks.notebooks(), topics: topics, levels: levels))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    /// "See all ›" → lưới My notebooks (push trong stack Notebook).
    func openAllNotebooks() {
        router.push(.notebooks())
    }

    /// Ô "New notebook" cuối kệ → My notebooks, mở sẵn sheet tạo sổ.
    func createNotebook() {
        router.push(.notebooks(create: true))
    }

    /// "See all ›" của By topic → danh sách mọi chủ đề (push trong stack Notebook).
    func openAllTopics() {
        router.push(.topics)
    }

    /// Chạm thẻ chủ đề → màn bộ từ (push trong stack Notebook, không nhảy tab).
    func open(_ topic: TopicItem) {
        router.push(.deck(id: topic.id))
    }

    /// Bộ từ → thẻ chủ đề, "known" theo `WordMasteryRules` (dùng chung với màn All topics).
    static func topics(from decks: [Deck], knownWordIds: Set<Word.ID>) -> [TopicItem] {
        decks.map { deck in
            TopicItem(
                id: deck.id, japanese: deck.japanese, title: deck.title.current ?? "",
                wordCount: deck.wordIds.count, knownCount: Set(deck.wordIds).intersection(knownWordIds).count)
        }
    }

    /// Chỉ tải lại kệ sổ (đã tải xong màn) — khi quay về từ My notebooks.
    func refreshNotebooks() async {
        guard case .loaded = state, let shelf = try? await notebooks.notebooks() else { return }
        // Đọc lại state sau `await` để không ghi đè lần tải mới hơn.
        guard case .loaded(let content) = state else { return }
        state = .loaded(
            Content(summary: content.summary, notebooks: shelf, topics: content.topics, levels: content.levels))
    }
}
