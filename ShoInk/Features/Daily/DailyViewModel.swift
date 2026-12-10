import Foundation
import Observation

/// 1 · Daily (trước gọi Today) — tổng quan hôm nay: phiên 3 bước + streak (trong header), từ của ngày, câu của ngày,
/// mục "Recent" (bộ từ học gần đây ở Learn). Ôn tập (Review) chỉ mở từ Notebook (bỏ khỏi Daily, 2026-12-06).
@Observable @MainActor
final class DailyViewModel {
    struct Content {
        let date: Date
        let sessionMinutes: Int
        let streak: Int
        /// Hôm nay đã đủ 3 bước (giữ chuỗi) → lửa sáng; chưa → lửa xám.
        let isStreakActiveToday: Bool
        /// 3 bước New word · Write · Copy.
        let stepStates: [ShoStepState]
        let word: Word
        let wordMeaning: String
        let characterCount: Int
        let strokeTotal: Int
        let phrase: Phrase
        let phraseMeaning: String
        let phraseKind: LocalizedStringResource
        let phraseExplanation: String
        let isPhraseCopied: Bool
        /// Bộ từ Learn học gần đây / đang làm dở (rỗng → ẩn mục "Recent").
        let recent: [RecentDeck]
    }

    struct RecentDeck: Identifiable, Hashable {
        var id: Deck.ID { item.id }
        let item: RecentDecks.Item
        /// "N5" hoặc "N3–N1".
        let level: String?

        var japanese: String { item.deck.japanese }
        var title: String { item.deck.title.current ?? "" }
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    private(set) var state: ViewState = .loading
    /// Thẻ mù (2026-12-06): từ / câu của ngày úp cho tới khi chạm lật. Tự mở khi bước tương ứng đã bắt đầu.
    private(set) var isWordRevealed = false
    private(set) var isPhraseRevealed = false
    /// TẠM (2026-12-10, demo): chạm thẻ streak → coi như đã giữ chuỗi hôm nay để xem Daru thức. Chưa lưu gì;
    /// bỏ khi streak nối với phiên thật.
    private(set) var isStreakKeptPreview = false
    /// TẠM tắt để test thẻ mù — bật lại (`true`) trước khi chốt.
    static let autoRevealsStartedSteps = false

    private let words: any WordRepository
    private let phrases: any PhraseRepository
    private let sessions: any SessionRepository
    private let learn: any LearnRepository
    private let settings: any SettingsRepository
    private let router: Router
    private let now: () -> Date

    init(
        words: any WordRepository, phrases: any PhraseRepository,
        sessions: any SessionRepository, learn: any LearnRepository, settings: any SettingsRepository, router: Router,
        now: @escaping () -> Date = { .now }
    ) {
        self.words = words
        self.phrases = phrases
        self.sessions = sessions
        self.learn = learn
        self.settings = settings
        self.router = router
        self.now = now
    }

    /// Đổi khi tab Daily được chọn lại → View tải lại (trạng thái phiên thay đổi ở tab khác).
    var isCurrentTab: Bool { router.selectedTab == .daily }

    func load() async {
        if case .failed = state { state = .loading }
        let date = now()
        do {
            let session = try await sessions.session(on: date)
            let word = try await words.word(id: session.wordId)
            let characters = try await words.characters(word.characters)
            let phrase = try await phrases.phrase(id: session.phraseId)
            let streak = try await sessions.streak(asOf: date)
            let userSettings = try await settings.settings()
            let recent = try await recentDecks()

            // TẠM (2026-12-06, chủ dự án test thẻ mù): luôn úp thẻ khi mở app, không tự mở theo bước.
            if Self.autoRevealsStartedSteps {
                if session.step(.newWord)?.status != .notStarted { isWordRevealed = true }
                if session.step(.copy)?.status != .notStarted { isPhraseRevealed = true }
            }
            state = .loaded(
                Content(
                    date: date,
                    sessionMinutes: userSettings.dailySessionMinutes,
                    streak: streak,
                    isStreakActiveToday: session.isComplete,
                    stepStates: Self.stepStates(for: session.steps),
                    word: word,
                    wordMeaning: Self.sentenceCase(word.meanings.joined),
                    characterCount: word.characters.count,
                    strokeTotal: characters.reduce(0) { $0 + $1.strokeCount },
                    phrase: phrase,
                    phraseMeaning: phrase.meanings.joined,
                    phraseKind: phrase.kind.title,
                    phraseExplanation: phrase.explanation.current ?? "",
                    isPhraseCopied: session.step(.copy)?.status == .done,
                    recent: recent))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func revealWord() {
        isWordRevealed = true
    }

    func revealPhrase() {
        isPhraseRevealed = true
    }

    /// TẠM (demo): bật / tắt trạng thái "đã giữ chuỗi" của thẻ streak.
    func toggleStreakKeptPreview() {
        isStreakKeptPreview.toggle()
    }

    func learnWord() {
        guard case .loaded(let content) = state else { return }
        router.push(.word(id: content.word.id))
    }

    func copyPhrase() {
        guard case .loaded(let content) = state else { return }
        router.push(.phrase(id: content.phrase.id))
    }

    /// Mục "Recent": mở bộ từ trong stack tab Learn.
    func openDeck(_ deck: RecentDeck) {
        router.open(.deck(id: deck.id), in: .learn)
    }

    // MARK: Helpers

    private func recentDecks() async throws -> [RecentDeck] {
        let decks = try await learn.decks()
        let wordIds = Array(Set(decks.flatMap(\.wordIds)))
        let studiedAt = try await learn.lastStudied(for: wordIds)
        guard !studiedAt.isEmpty else { return [] }
        let statuses = try await learn.statuses(for: wordIds)
        let items = RecentDecks.pick(decks: decks, statuses: statuses, studiedAt: studiedAt)
        let itemWordIds = Array(Set(items.flatMap(\.deck.wordIds)))
        let levels = Dictionary(
            try await words.words(ids: itemWordIds).map { ($0.id, $0.jlpt) }, uniquingKeysWith: { first, _ in first })
        return items.map { item in
            RecentDeck(item: item, level: JLPTLevel.rangeLabel(item.deck.wordIds.compactMap { levels[$0] }))
        }
    }

    /// done → done; bước đầu tiên chưa xong → current; còn lại → pending.
    static func stepStates(for steps: [DailySession.Step]) -> [ShoStepState] {
        var hasCurrent = false
        return DailySession.StepKind.allCases.map { kind in
            let status = steps.first { $0.kind == kind }?.status ?? .notStarted
            if status == .done { return .done }
            if !hasCurrent {
                hasCurrent = true
                return .current
            }
            return .pending
        }
    }

    /// "sunlight filtering…" → "Sunlight filtering…".
    private static func sentenceCase(_ text: String) -> String {
        guard let first = text.first else { return text }
        return first.uppercased() + text.dropFirst()
    }
}
