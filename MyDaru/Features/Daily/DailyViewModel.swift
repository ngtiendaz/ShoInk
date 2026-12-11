import Foundation
import Observation

/// 1 · Daily (trước gọi Today) — bố cục phương án C (`DailyDaruma.html`, chốt 2026-12-10): Daru chào + bong bóng
/// (ngủ khi chưa giữ chuỗi, thức khi đã giữ), thẻ streak 7 ngày, tiếp tục bộ từ gần nhất, số từ cần ôn, từ / câu của ngày.
/// Mọi chạm đều push trong stack Daily (không nhảy tab).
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
        /// Bộ từ Learn học gần đây / đang làm dở (rỗng → ẩn thẻ "Continue").
        let recent: [RecentDeck]
        /// Tuần lịch hiện tại S M T W T F S — ngày nào có con dấu 完.
        let week: [WeekDay]
        /// Số thẻ SRS đến hạn hôm nay.
        let reviewDueCount: Int
        /// Bài Daily Reading hôm nay (rỗng → ẩn mục).
        let readings: [Reading]
    }

    struct Reading: Identifiable, Hashable {
        let id: DailyReading.ID
        let title: String
        let glyph: String
        let level: String
        let subtitle: String
        let sentenceCount: Int
    }

    struct WeekDay: Identifiable, Hashable {
        var id: Date { date }
        let date: Date
        /// Ký hiệu thứ rất ngắn theo locale ("M", "T"…).
        let symbol: String
        let isSealed: Bool
        let isToday: Bool
    }

    /// Lời chào của Daru: câu Nhật (không dịch) + một dòng tiếng Anh theo việc nên làm hôm nay.
    struct Greeting {
        let japanese: String
        let message: LocalizedStringResource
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
    /// Thẻ mù (2026-12-06): câu của ngày úp cho tới khi chạm lật. Tự mở khi bước Copy đã bắt đầu.
    /// (Từ của ngày hiện thẳng trong ô nhỏ từ 2026-12-10.)
    private(set) var isPhraseRevealed = false
    /// TẠM (2026-12-10, demo): chạm Daru → coi như đã giữ chuỗi hôm nay để xem Daru thức. Chưa lưu gì;
    /// bỏ khi streak nối với phiên thật.
    private(set) var isStreakKeptPreview = false
    /// TẠM tắt để test thẻ mù — bật lại (`true`) trước khi chốt.
    static let autoRevealsStartedSteps = false

    private let words: any WordRepository
    private let phrases: any PhraseRepository
    private let sessions: any SessionRepository
    private let learn: any LearnRepository
    private let reviews: any ReviewRepository
    private let readings: any ReadingRepository
    private let settings: any SettingsRepository
    private let router: Router
    private let calendar: Calendar
    private let now: () -> Date

    init(
        words: any WordRepository, phrases: any PhraseRepository,
        sessions: any SessionRepository, learn: any LearnRepository, reviews: any ReviewRepository,
        readings: any ReadingRepository,
        settings: any SettingsRepository, router: Router,
        calendar: Calendar = .current, now: @escaping () -> Date = { .now }
    ) {
        self.words = words
        self.phrases = phrases
        self.sessions = sessions
        self.learn = learn
        self.reviews = reviews
        self.readings = readings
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
            let userSettings = try await settings.settings()
            let recent = try await recentDecks()
            let history = try await sessions.history()
            let dueCount = try await reviews.dueCards(on: date).count
            let todayReadings = try await readings.dailyReadings(on: date).map { reading in
                Reading(
                    id: reading.id, title: reading.title, glyph: reading.glyph, level: reading.level.label,
                    subtitle: reading.subtitle.current ?? "", sentenceCount: reading.sentenceCount)
            }

            // TẠM (2026-12-06, chủ dự án test thẻ mù): luôn úp thẻ khi mở app, không tự mở theo bước.
            if Self.autoRevealsStartedSteps {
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
                    recent: recent,
                    week: makeWeek(endingAt: date, history: history),
                    reviewDueCount: dueCount,
                    readings: todayReadings))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func revealPhrase() {
        isPhraseRevealed = true
    }

    /// TẠM (demo): bật / tắt trạng thái "đã giữ chuỗi" (chạm Daru).
    func toggleStreakKeptPreview() {
        isStreakKeptPreview.toggle()
    }

    // MARK: Streak & lời chào (gồm trạng thái demo)

    /// Hôm nay đã giữ chuỗi (phiên đủ 3 bước) — hoặc đang bật demo.
    var isStreakKept: Bool {
        guard case .loaded(let content) = state else { return false }
        return content.isStreakActiveToday || isStreakKeptPreview
    }

    /// Số ngày streak hiển thị (demo cộng hôm nay nếu thật sự chưa xong).
    var streakDays: Int {
        guard case .loaded(let content) = state else { return 0 }
        return content.streak + (isStreakKeptPreview && !content.isStreakActiveToday ? 1 : 0)
    }

    /// Dải tuần; hôm nay đóng dấu khi đã giữ chuỗi (kể cả demo).
    var week: [WeekDay] {
        guard case .loaded(let content) = state else { return [] }
        let kept = isStreakKept
        return content.week.map { day in
            day.isToday
                ? WeekDay(date: day.date, symbol: day.symbol, isSealed: day.isSealed || kept, isToday: true) : day
        }
    }

    var greeting: Greeting {
        guard case .loaded(let content) = state else {
            return Greeting(
                japanese: "こんにちは！",
                message: LocalizedStringResource("Welcome back.", comment: "Daily Daru greeting fallback"))
        }
        if isStreakKept {
            return Greeting(
                japanese: "やった！",
                message: LocalizedStringResource(
                    "Streak kept. See you tomorrow!", comment: "Daily Daru greeting: today's session done"))
        }
        let japanese = Self.timeGreeting(hour: calendar.component(.hour, from: content.date))
        let due = content.reviewDueCount
        let message: LocalizedStringResource =
            switch (due > 0, content.recent.first) {
            case (true, .some(let deck)):
                LocalizedStringResource(
                    "\(due) words are waiting, then \(deck.title).",
                    comment: "Daily Daru greeting: review count, then the deck to continue")
            case (true, .none):
                LocalizedStringResource(
                    "\(due) words are waiting for review.", comment: "Daily Daru greeting: review count only")
            case (false, .some(let deck)):
                LocalizedStringResource(
                    "Next up: \(deck.title).", comment: "Daily Daru greeting: deck to continue")
            case (false, .none):
                LocalizedStringResource(
                    "Learn today's word to keep your streak.", comment: "Daily Daru greeting: nothing else pending")
            }
        return Greeting(japanese: japanese, message: message)
    }

    /// Ước lượng phút ôn: ~5 thẻ / phút, tối thiểu 1.
    var reviewMinutes: Int {
        guard case .loaded(let content) = state else { return 0 }
        return max(1, (content.reviewDueCount + 4) / 5)
    }

    static func timeGreeting(hour: Int) -> String {
        switch hour {
        case 4..<11: "おはよう！"
        case 11..<18: "こんにちは！"
        default: "こんばんは！"
        }
    }

    /// Thẻ "words to review" → màn Review trong stack Daily.
    func openReview() {
        router.push(.review)
    }

    func learnWord() {
        guard case .loaded(let content) = state else { return }
        router.push(.word(id: content.word.id))
    }

    func copyPhrase() {
        guard case .loaded(let content) = state else { return }
        router.push(.phrase(id: content.phrase.id))
    }

    /// Thẻ "Continue": mở bộ từ trong stack Daily (không nhảy tab).
    func openDeck(_ deck: RecentDeck) {
        router.push(.deck(id: deck.id))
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

    private func makeWeek(endingAt date: Date, history: [SessionSummary]) -> [WeekDay] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        return StreakWeek.calendarWeek(containing: date, history: history, calendar: calendar).map { day in
            let weekday = calendar.component(.weekday, from: day.date)
            return WeekDay(
                date: day.date, symbol: symbols[(weekday - 1) % symbols.count], isSealed: day.isSealed,
                isToday: day.isToday)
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
