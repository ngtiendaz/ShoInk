import Foundation
import Observation

/// 1 · Daily (trước gọi Today) — tổng quan hôm nay: phiên 3 bước, từ của ngày, câu của ngày, số từ cần ôn.
@Observable @MainActor
final class DailyViewModel {
    struct Content {
        let date: Date
        let sessionMinutes: Int
        let streak: Int
        /// 3 bước New word · Write · Copy.
        let stepStates: [ShoStepState]
        /// Nút chính "Continue: <bước kế>" / "See today's seal" (SCREEN_FLOWS §7 #5).
        let continueTitle: LocalizedStringResource
        let word: Word
        let wordMeaning: String
        let characterCount: Int
        let strokeTotal: Int
        let phrase: Phrase
        let phraseMeaning: String
        let phraseKind: LocalizedStringResource
        let phraseExplanation: String
        let isPhraseCopied: Bool
        let dueCount: Int
        /// Lịch con dấu tháng này (cuối màn).
        let sealCalendar: SealCalendar
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    private(set) var state: ViewState = .loading
    private var session: DailySession?

    private let words: any WordRepository
    private let phrases: any PhraseRepository
    private let reviews: any ReviewRepository
    private let sessions: any SessionRepository
    private let settings: any SettingsRepository
    private let router: Router
    private let calendar: Calendar
    private let now: () -> Date

    init(
        words: any WordRepository, phrases: any PhraseRepository, reviews: any ReviewRepository,
        sessions: any SessionRepository, settings: any SettingsRepository, router: Router,
        calendar: Calendar = .current, now: @escaping () -> Date = { .now }
    ) {
        self.words = words
        self.phrases = phrases
        self.reviews = reviews
        self.sessions = sessions
        self.settings = settings
        self.router = router
        self.calendar = calendar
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
            let due = try await reviews.dueCards(on: date)
            let userSettings = try await settings.settings()
            let history = try await sessions.history()

            self.session = session
            state = .loaded(
                Content(
                    date: date,
                    sessionMinutes: userSettings.dailySessionMinutes,
                    streak: streak,
                    stepStates: Self.stepStates(for: session.steps),
                    continueTitle: DailySession.continueTitle(for: session.currentStep),
                    word: word,
                    wordMeaning: Self.sentenceCase(word.meanings.joined),
                    characterCount: word.characters.count,
                    strokeTotal: characters.reduce(0) { $0 + $1.strokeCount },
                    phrase: phrase,
                    phraseMeaning: phrase.meanings.joined,
                    phraseKind: phrase.kind.title,
                    phraseExplanation: phrase.explanation.current ?? "",
                    isPhraseCopied: session.step(.copy)?.status == .done,
                    dueCount: due.count,
                    sealCalendar: SealCalendar(containing: date, history: history, calendar: calendar)))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    /// Nút chính: đi tới bước chưa xong kế tiếp; đủ 3 bước → Session complete.
    func continueSession() {
        guard let session else { return }
        router.continueSession(session)
    }

    func learnWord() {
        guard case .loaded(let content) = state else { return }
        router.push(.word(id: content.word.id))
    }

    func copyPhrase() {
        guard case .loaded(let content) = state else { return }
        router.push(.phrase(id: content.phrase.id))
    }

    /// Hàng "N words due": ôn tập nằm ở Notebook (không thuộc phiên) → mở Review trong stack Notebook.
    func openReview() {
        router.open(.review, in: .notebook)
    }

    // MARK: Helpers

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
