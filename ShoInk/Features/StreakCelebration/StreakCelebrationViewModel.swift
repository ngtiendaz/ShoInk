import Foundation
import Observation

/// Màn ăn mừng streak — hiện trong fullScreenCover **trước** Session complete, chỉ khi phiên hôm nay vừa đủ 3 bước
/// (giữ được chuỗi; `Router.celebratesStreak`). Hôm nay chưa có con dấu → bỏ qua ngay sang Session complete.
@Observable
@MainActor
final class StreakCelebrationViewModel {
    struct Content: Hashable {
        let streak: Int
        /// 7 ngày gần nhất, ngày cuối là hôm nay.
        let week: [WeekDay]
    }

    struct WeekDay: Identifiable, Hashable {
        var id: Date { date }
        let date: Date
        /// Chữ viết tắt thứ theo locale ("M", "T"…).
        let symbol: String
        let isSealed: Bool
        let isToday: Bool
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    private(set) var state: ViewState = .loading

    private let sessions: any SessionRepository
    private let router: Router
    private let calendar: Calendar
    private let now: () -> Date

    init(
        sessions: any SessionRepository, router: Router, calendar: Calendar = .current,
        now: @escaping () -> Date = { .now }
    ) {
        self.sessions = sessions
        self.router = router
        self.calendar = calendar
        self.now = now
    }

    func load() async {
        if case .loaded = state { return }
        state = .loading
        do {
            let today = now()
            guard try await sessions.summary(on: today).sealEarned else {
                router.finishStreakCelebration()
                return
            }
            let streak = try await sessions.streak(asOf: today)
            let history = try await sessions.history()
            let symbols = calendar.veryShortStandaloneWeekdaySymbols
            let week = StreakWeek.days(endingAt: today, history: history, calendar: calendar).map { day in
                let weekday = calendar.component(.weekday, from: day.date)
                return WeekDay(
                    date: day.date, symbol: symbols[(weekday - 1) % symbols.count], isSealed: day.isSealed,
                    isToday: day.isToday)
            }
            state = .loaded(Content(streak: streak, week: week))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    /// "Continue" → Session complete.
    func continueToSummary() {
        router.finishStreakCelebration()
    }
}
