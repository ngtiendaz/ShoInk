import Foundation
import Observation

/// 1 · Today — phiên học hôm nay: từ của ngày, câu của ngày, số từ cần ôn.
@Observable @MainActor
final class TodayViewModel {
    struct Content {
        let date: Date
        let sessionMinutes: Int
        let streak: Int
        /// 4 bước New word · Write · Copy · Review.
        let stepStates: [ShoStepState]
        let word: Word
        let wordMeaning: String
        let characterCount: Int
        let strokeTotal: Int
        let phrase: Phrase
        let phraseMeaning: String
        let phraseKind: String
        let phraseExplanation: String
        let isPhraseCopied: Bool
        let dueCount: Int
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    private(set) var state: ViewState = .loading

    private let words: any WordRepository
    private let phrases: any PhraseRepository
    private let reviews: any ReviewRepository
    private let sessions: any SessionRepository
    private let settings: any SettingsRepository
    private let router: Router
    private let now: () -> Date

    init(
        words: any WordRepository, phrases: any PhraseRepository, reviews: any ReviewRepository,
        sessions: any SessionRepository, settings: any SettingsRepository, router: Router,
        now: @escaping () -> Date = { .now }
    ) {
        self.words = words
        self.phrases = phrases
        self.reviews = reviews
        self.sessions = sessions
        self.settings = settings
        self.router = router
        self.now = now
    }

    /// Đổi khi tab Today được chọn lại → View tải lại (trạng thái phiên thay đổi ở tab khác).
    var isCurrentTab: Bool { router.selectedTab == .today }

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

            state = .loaded(
                Content(
                    date: date,
                    sessionMinutes: userSettings.dailySessionMinutes,
                    streak: streak,
                    stepStates: Self.stepStates(for: session.steps),
                    word: word,
                    wordMeaning: Self.sentenceCase(word.meanings.joined),
                    characterCount: word.characters.count,
                    strokeTotal: characters.reduce(0) { $0 + $1.strokeCount },
                    phrase: phrase,
                    phraseMeaning: phrase.meanings.joined,
                    phraseKind: Self.label(for: phrase.kind),
                    phraseExplanation: phrase.explanation.current ?? "",
                    isPhraseCopied: session.step(.copy)?.status == .done,
                    dueCount: due.count))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func learnWord() {
        guard case .loaded(let content) = state else { return }
        router.push(.word(id: content.word.id))
    }

    func copyPhrase() {
        guard case .loaded(let content) = state else { return }
        router.push(.phrase(id: content.phrase.id))
    }

    func openReview() {
        router.select(.review)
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

    private static func label(for kind: Phrase.Kind) -> String {
        switch kind {
        case .kotowaza: String(localized: "Proverb", comment: "Phrase kind: ことわざ")
        case .yojijukugo: String(localized: "Four-character idiom", comment: "Phrase kind: 四字熟語")
        case .quote: String(localized: "Saying", comment: "Phrase kind: famous quote")
        }
    }

    /// "sunlight filtering…" → "Sunlight filtering…".
    private static func sentenceCase(_ text: String) -> String {
        guard let first = text.first else { return text }
        return first.uppercased() + text.dropFirst()
    }
}
