import Foundation
import Testing

@testable import MyDaru

/// Bản ghi ngày được ghi mỗi khi phiên thay đổi, không cần mở Session complete (SCREEN_FLOWS §7 #1).
/// MockData: hôm nay New word + Write xong, Copy đang làm (phiên 3 bước — Review không thuộc phiên).
struct MockSessionRepositoryTests {
    private let database = MockDatabase()
    private var repository: MockSessionRepository { MockSessionRepository(database: database) }

    private func todayRecord() -> SessionSummary? {
        database.history.first { database.isSameDay($0.date, .now) }
    }

    @Test func stepChangeWritesUnsealedDayRecord() async throws {
        _ = try await repository.updateStep(.copy, status: .inProgress, progress: 5, on: .now)
        let record = try #require(todayRecord())
        #expect(record.sealEarned == false)
    }

    @Test func finishingLastStepEarnsSealAndStreak() async throws {
        let streakBefore = try await repository.streak(asOf: .now)
        _ = try await repository.updateStep(.copy, status: .done, progress: nil, on: .now)
        let record = try #require(todayRecord())
        #expect(record.sealEarned)
        let streakAfter = try await repository.streak(asOf: .now)
        #expect(streakAfter == streakBefore + 1)
    }

    @Test func recordActivityUpdatesDayRecord() async throws {
        // Ôn tập từ Notebook chỉ cộng số liệu, không đổi bước nào của phiên.
        let stepsBefore = database.todaySession.steps
        _ = try await repository.recordActivity(charactersWritten: 5, wordsReviewed: 2, strokeAccuracy: nil, on: .now)
        #expect(database.todaySession.steps == stepsBefore)
        let record = try #require(todayRecord())
        #expect(record.sealEarned == false)
        #expect(record.charactersWritten == database.todaySession.charactersWritten)
        #expect(record.wordsReviewed == database.todaySession.wordsReviewed)
    }

    @Test func summaryDoesNotWriteHistory() async throws {
        let before = database.history
        let summary = try await repository.summary(on: .now)
        #expect(database.history == before)
        #expect(summary.sealEarned == database.todaySession.isComplete)
    }
}
