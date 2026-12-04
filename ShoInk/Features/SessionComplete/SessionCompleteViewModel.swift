import Foundation
import Observation

/// 7 · Session complete — tóm tắt số liệu hôm nay (chỉ xem: con dấu 完 / lịch sử / streak đã được repository
/// ghi khi xong bước cuối). Trình bày toàn màn hình (`Router.isSessionCompletePresented`).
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
    private let now: () -> Date

    init(
        sessions: any SessionRepository,
        reviews: any ReviewRepository,
        router: Router,
        calendar: Calendar = .current,
        now: @escaping () -> Date = { .now }
    ) {
        self.sessions = sessions
        self.reviews = reviews
        self.router = router
        self.calendar = calendar
        self.now = now
    }

    func load() async {
        if case .loaded = state { return }
        state = .loading
        do {
            let today = now()
            let record = try await sessions.summary(on: today)
            let streak = try await sessions.streak(asOf: today)
            let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) ?? today
            let tomorrowCount = try await reviews.dueCards(on: tomorrow).count
            state = .loaded(Content(record: record, streak: streak, tomorrowReviewCount: tomorrowCount))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func backToDaily() {
        router.dismissSessionComplete()
    }

    func writeJournalEntry() {
        router.dismissSessionComplete(thenOpen: .journalNew, in: .journal)
    }
}
