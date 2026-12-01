import Foundation
import Observation

/// 7 · Session complete — lưu phiên hôm nay vào lịch sử (con dấu 完) và tóm tắt số liệu.
@Observable
@MainActor
final class SessionCompleteViewModel {
    struct Content: Hashable {
        let record: SessionSummary
        let streak: Int
        /// Số thẻ đến hạn tính đến hết ngày mai.
        let tomorrowReviewCount: Int

        var minutes: String { record.minutes.formatted() }
        var charactersWritten: String { record.charactersWritten.formatted() }
        var wordsReviewed: String { record.wordsReviewed.formatted() }
        var strokeAccuracy: String { record.strokeAccuracy.formatted(.percent.precision(.fractionLength(0))) }
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    private(set) var state: ViewState = .loading

    private let sessions: any SessionRepository
    private let reviews: any ReviewRepository
    private let router: Router
    private let calendar: Calendar

    init(
        sessions: any SessionRepository,
        reviews: any ReviewRepository,
        router: Router,
        calendar: Calendar = .current
    ) {
        self.sessions = sessions
        self.reviews = reviews
        self.router = router
        self.calendar = calendar
    }

    func load() async {
        if case .loaded = state { return }
        state = .loading
        do {
            let now = Date.now
            let record = try await sessions.completeSession(on: now)
            let streak = try await sessions.streak(asOf: now)
            let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now
            let tomorrowCount = try await reviews.dueCards(on: tomorrow).count
            state = .loaded(Content(record: record, streak: streak, tomorrowReviewCount: tomorrowCount))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func backToToday() {
        router.popToRoot(.review)
        router.select(.today, resetStack: true)
    }

    func writeJournalEntry() {
        router.popToRoot(.review)
        router.open(.journalNew, in: .journal)
    }
}
