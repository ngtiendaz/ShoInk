import Foundation
import Observation

/// 8 · Journal — danh sách bài nhật ký, chia "tuần này" và "trước đó".
@Observable
@MainActor
final class JournalViewModel {
    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    struct Content {
        let thisWeek: [JournalEntry]
        let earlier: [JournalEntry]

        var totalCount: Int { thisWeek.count + earlier.count }
        var isEmpty: Bool { totalCount == 0 }
    }

    private(set) var state: ViewState = .loading

    private let journal: any JournalRepository
    private let router: Router
    private let calendar: Calendar
    private let now: () -> Date

    init(
        journal: any JournalRepository,
        router: Router,
        calendar: Calendar = .current,
        now: @escaping () -> Date = { .now }
    ) {
        self.journal = journal
        self.router = router
        self.calendar = calendar
        self.now = now
    }

    /// Gọi mỗi lần màn xuất hiện (bài mới quay về từ luồng dịch). Không hiện lại loading nếu đã có dữ liệu.
    func load() async {
        if case .failed = state { state = .loading }
        do {
            let entries = try await journal.entries()
            let today = now()
            let thisWeek = entries.filter { calendar.isDate($0.date, equalTo: today, toGranularity: .weekOfYear) }
            let earlier = entries.filter { !calendar.isDate($0.date, equalTo: today, toGranularity: .weekOfYear) }
            state = .loaded(Content(thisWeek: thisWeek, earlier: earlier))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func writeEntry() {
        router.push(.journalNew)
    }

    func open(_ entry: JournalEntry) {
        router.push(.journalEntry(id: entry.id))
    }
}
