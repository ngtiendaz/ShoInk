import Foundation

/// Bài Daily Reading (Phase 3: BE `/v1/readings` + cache — `BACKEND_PLAN.md`).
protocol ReadingRepository: Sendable {
    /// Các bài nên đọc trong ngày `date`, mới nhất trước.
    func dailyReadings(on date: Date) async throws -> [DailyReading]
}
