import Foundation
import Observation

/// 5 · Notebook — số liệu tích luỹ, lịch con dấu trong tháng, các từ đến hạn ôn.
@Observable
@MainActor
final class NotebookViewModel {
    enum DayStatus: Hashable {
        /// Phiên đủ 4 bước → con dấu.
        case sealed
        /// Có học nhưng chưa đủ 4 bước.
        case started
        case missed
        case today
        case future
    }

    struct Day: Identifiable, Hashable {
        let id: Int
        /// `nil` = ô trống đầu tháng (trước ngày 1).
        let number: Int?
        let status: DayStatus
        /// Ngày đầy đủ cho VoiceOver ("November 3").
        let accessibilityDate: String
    }

    struct DueWord: Identifiable, Hashable {
        let id: ReviewCard.ID
        let kanji: String
        let kana: String
        let meaning: String
        /// "today", "yesterday", "3 days ago".
        let dueLabel: String
    }

    struct Content: Hashable {
        let wordCount: Int
        let characterCount: Int
        let phraseCount: Int
        /// "November".
        let monthName: String
        let sealedDays: Int
        let elapsedDays: Int
        let weekdaySymbols: [String]
        let days: [Day]
        let dueWords: [DueWord]
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    private(set) var state: ViewState = .loading

    private let reviews: any ReviewRepository
    private let words: any WordRepository
    private let sessions: any SessionRepository
    private let router: Router
    private let calendar: Calendar
    private var hasLoaded = false

    init(
        reviews: any ReviewRepository,
        words: any WordRepository,
        sessions: any SessionRepository,
        router: Router,
        calendar: Calendar = .current
    ) {
        self.reviews = reviews
        self.words = words
        self.sessions = sessions
        self.router = router
        self.calendar = calendar
    }

    var isTabSelected: Bool { router.selectedTab == .notebook }

    // MARK: - Actions

    /// Tải lần đầu và mỗi khi tab Notebook được chọn lại (số liệu đổi sau phiên học).
    func appear() async {
        guard !hasLoaded || isTabSelected else { return }
        await load()
    }

    func load() async {
        hasLoaded = true
        if case .failed = state { state = .loading }
        do {
            let now = Date.now
            let cards = try await reviews.allCards()
            let dueCards = try await reviews.dueCards(on: now)
            let history = try await sessions.history()

            let wordIds = Array(Set(cards.map(\.wordId)).union(dueCards.map(\.wordId)))
            let cardWords = try await words.words(ids: wordIds)
            let wordsById = Dictionary(cardWords.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

            let cardWordIds = Set(cards.map(\.wordId))
            let characterCount = Set(cardWords.filter { cardWordIds.contains($0.id) }.flatMap(\.characters)).count
            let phraseCount = Set(history.filter(\.sealEarned).map(\.phraseId)).count
            let calendarData = month(containing: now, history: history)

            state = .loaded(
                Content(
                    wordCount: cardWordIds.count,
                    characterCount: characterCount,
                    phraseCount: phraseCount,
                    monthName: now.formatted(.dateTime.month(.wide)),
                    sealedDays: calendarData.sealed,
                    elapsedDays: calendarData.elapsed,
                    weekdaySymbols: weekdaySymbols(),
                    days: calendarData.days,
                    dueWords: dueCards.compactMap { card in
                        guard let word = wordsById[card.wordId] else { return nil }
                        return DueWord(
                            id: card.id, kanji: word.written, kana: word.reading, meaning: word.meanings.joined,
                            dueLabel: dueLabel(for: card.dueAt, now: now))
                    }))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func reviewNow() {
        router.select(.review)
    }

    // MARK: - Private

    private func month(containing now: Date, history: [SessionSummary]) -> (days: [Day], sealed: Int, elapsed: Int) {
        let today = calendar.startOfDay(for: now)
        guard let monthStart = calendar.dateInterval(of: .month, for: now)?.start,
            let dayRange = calendar.range(of: .day, in: .month, for: now)
        else { return ([], 0, 0) }

        var recordsByDay: [Date: SessionSummary] = [:]
        for record in history {
            recordsByDay[calendar.startOfDay(for: record.date)] = record
        }

        let leadingBlanks = (calendar.component(.weekday, from: monthStart) - calendar.firstWeekday + 7) % 7
        var days = (0..<leadingBlanks).map { Day(id: -($0 + 1), number: nil, status: .future, accessibilityDate: "") }
        var sealed = 0
        var elapsed = 0

        for number in dayRange {
            guard let date = calendar.date(byAdding: .day, value: number - 1, to: monthStart) else { continue }
            let record = recordsByDay[date]
            let status: DayStatus
            if date > today {
                status = .future
            } else {
                elapsed += 1
                if record?.sealEarned == true {
                    status = .sealed
                    sealed += 1
                } else if date == today {
                    status = .today
                } else if record != nil {
                    status = .started
                } else {
                    status = .missed
                }
            }
            days.append(
                Day(
                    id: number, number: number, status: status,
                    accessibilityDate: date.formatted(.dateTime.month(.wide).day())))
        }
        return (days, sealed, elapsed)
    }

    /// Chữ viết tắt thứ trong tuần theo locale, bắt đầu từ `firstWeekday`.
    private func weekdaySymbols() -> [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = max(0, min(calendar.firstWeekday - 1, symbols.count - 1))
        return Array(symbols[first...] + symbols[..<first])
    }

    private func dueLabel(for dueAt: Date, now: Date) -> String {
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: dueAt)
        ).day ?? 0
        return Self.relativeFormatter.localizedString(from: DateComponents(day: min(days, 0)))
    }

    /// "today" / "yesterday" / "3 days ago" — theo ngôn ngữ của app.
    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.dateTimeStyle = .named
        formatter.unitsStyle = .full
        formatter.formattingContext = .middleOfSentence
        return formatter
    }()
}
