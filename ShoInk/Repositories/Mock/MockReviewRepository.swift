import Foundation

/// Lịch ôn giả lập (Again 1 phút · Hard 10 phút · Good/Easy theo ngày). SRS thật: `Logic/SRSScheduler` (C5).
final class MockReviewRepository: ReviewRepository {
    private let database: MockDatabase

    init(database: MockDatabase) {
        self.database = database
    }

    func allCards() async throws -> [ReviewCard] {
        database.reviewCards.sorted { $0.dueAt < $1.dueAt }
    }

    func dueCards(on date: Date) async throws -> [ReviewCard] {
        database.reviewCards
            .filter { $0.isDue(on: date, calendar: database.calendar) }
            .sorted { $0.dueAt < $1.dueAt }
    }

    func nextIntervals(for cardId: ReviewCard.ID) async throws -> [ReviewRating: TimeInterval] {
        let card = try find(cardId)
        return Dictionary(uniqueKeysWithValues: ReviewRating.allCases.map { ($0, interval(for: $0, card: card)) })
    }

    func rate(cardId: ReviewCard.ID, rating: ReviewRating, strokeAccuracy: Double?, at date: Date) async throws
        -> ReviewCard
    {
        guard let index = database.reviewCards.firstIndex(where: { $0.id == cardId }) else {
            throw AppError.notFound
        }
        var card = database.reviewCards[index]
        let interval = interval(for: rating, card: card)
        card.dueAt = date.addingTimeInterval(interval)
        card.intervalDays = max(0, Int(interval / 86_400))
        card.repetitions = rating == .again ? 0 : card.repetitions + 1
        if rating == .again { card.lapses += 1 }
        card.lastRating = rating
        card.lastReviewedAt = date
        card.lastStrokeAccuracy = strokeAccuracy
        database.reviewCards[index] = card
        return card
    }

    func addWords(_ wordIds: [Word.ID], source: ReviewCard.Source) async throws -> [ReviewCard] {
        let existing = Set(database.reviewCards.map(\.wordId))
        let now = Date.now
        let newCards = wordIds.filter { !existing.contains($0) && database.words[$0] != nil }.map { wordId in
            ReviewCard(
                id: "rc-\(wordId)-\(UUID().uuidString.prefix(8))", wordId: wordId, source: source, addedAt: now,
                repetitions: 0, easeFactor: 2.5, intervalDays: 0, dueAt: database.calendar.startOfDay(for: now),
                lastReviewedAt: nil, lastRating: nil, lastStrokeAccuracy: nil)
        }
        database.reviewCards.append(contentsOf: newCards)
        return newCards
    }

    func removeWord(_ wordId: Word.ID) async throws {
        database.reviewCards.removeAll { $0.wordId == wordId }
    }

    func containsWord(_ wordId: Word.ID) async throws -> Bool {
        database.reviewCards.contains { $0.wordId == wordId }
    }

    private func find(_ cardId: ReviewCard.ID) throws -> ReviewCard {
        guard let card = database.reviewCards.first(where: { $0.id == cardId }) else { throw AppError.notFound }
        return card
    }

    private func interval(for rating: ReviewRating, card: ReviewCard) -> TimeInterval {
        let day: TimeInterval = 86_400
        switch rating {
        case .again: return 60
        case .hard: return 600
        case .good: return Double(max(2, card.intervalDays * 2)) * day
        case .easy: return Double(max(5, card.intervalDays * 4)) * day
        }
    }
}
