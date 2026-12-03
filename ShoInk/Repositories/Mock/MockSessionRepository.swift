import Foundation

final class MockSessionRepository: SessionRepository {
    private let database: MockDatabase

    init(database: MockDatabase) {
        self.database = database
    }

    func session(on date: Date) async throws -> DailySession {
        markReviewDoneIfNothingDue(on: date)
        return database.todaySession
    }

    func updateStep(_ kind: DailySession.StepKind, status: DailySession.StepStatus, progress: Int?, on date: Date)
        async throws -> DailySession
    {
        guard let index = database.todaySession.steps.firstIndex(where: { $0.kind == kind }) else {
            throw AppError.notFound
        }
        var step = database.todaySession.steps[index]
        // Không lùi trạng thái của bước đã xong.
        if step.status != .done { step.status = status }
        if let progress { step.progress = progress }
        database.todaySession.steps[index] = step
        markReviewDoneIfNothingDue(on: date)
        return database.todaySession
    }

    func recordActivity(charactersWritten: Int, wordsReviewed: Int, strokeAccuracy: Double?, on date: Date)
        async throws -> DailySession
    {
        var session = database.todaySession
        session.charactersWritten += charactersWritten
        session.wordsReviewed += wordsReviewed
        if let strokeAccuracy {
            session.strokeAccuracy = session.strokeAccuracy.map { ($0 + strokeAccuracy) / 2 } ?? strokeAccuracy
        }
        database.todaySession = session
        markReviewDoneIfNothingDue(on: date)
        return database.todaySession
    }

    func completeSession(on date: Date) async throws -> SessionSummary {
        markReviewDoneIfNothingDue(on: date)
        let session = database.todaySession
        let record = SessionSummary(
            date: database.calendar.startOfDay(for: session.date), wordId: session.wordId,
            phraseId: session.phraseId, minutes: max(session.minutesSoFar, 1),
            charactersWritten: session.charactersWritten, wordsReviewed: session.wordsReviewed,
            strokeAccuracy: session.strokeAccuracy ?? 0, sealEarned: session.isComplete)
        database.history.removeAll { database.isSameDay($0.date, record.date) }
        database.history.insert(record, at: 0)
        return record
    }

    func history() async throws -> [SessionSummary] {
        database.history
    }

    func streak(asOf date: Date) async throws -> Int {
        let calendar = database.calendar
        let sealed = Set(database.history.filter(\.sealEarned).map { calendar.startOfDay(for: $0.date) })
        var day = calendar.startOfDay(for: date)
        if !sealed.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        var count = 0
        while sealed.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    /// Luật: hôm nay không còn thẻ nào đến hạn → bước Ôn tập tính là xong (phiên vẫn hoàn thành được).
    /// Đọc thẻ từ `MockDatabase` dùng chung (repository không gọi `ReviewRepository`).
    private func markReviewDoneIfNothingDue(on date: Date) {
        let hasDueCards = database.reviewCards.contains { $0.isDue(on: date, calendar: database.calendar) }
        guard !hasDueCards,
            let index = database.todaySession.steps.firstIndex(where: { $0.kind == .review }),
            database.todaySession.steps[index].status != .done
        else { return }
        database.todaySession.steps[index].status = .done
    }
}
