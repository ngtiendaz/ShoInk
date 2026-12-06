import Foundation
import Testing

@testable import ShoInk

struct StreakWeekTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func day(_ d: Int, hour: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: d, hour: hour))!
    }

    private func summary(_ d: Int, sealed: Bool) -> SessionSummary {
        SessionSummary(
            date: day(d), wordId: "w", phraseId: "p", minutes: 15, charactersWritten: 3, wordsReviewed: 0,
            strokeAccuracy: 0.9, sealEarned: sealed)
    }

    @Test func sevenDaysEndingToday() {
        let days = StreakWeek.days(endingAt: day(6, hour: 15), history: [], calendar: calendar)
        #expect(days.count == 7)
        #expect(days.first?.date == calendar.date(byAdding: .day, value: -6, to: day(6)))
        #expect(days.last?.date == day(6))
        #expect(days.last?.isToday == true)
        #expect(days.dropLast().allSatisfy { !$0.isToday })
    }

    @Test func marksOnlySealedDays() {
        let history = [summary(6, sealed: true), summary(5, sealed: false), summary(3, sealed: true), summary(1, sealed: true)]
        let days = StreakWeek.days(endingAt: day(6, hour: 9), history: history, calendar: calendar)
        let sealedDates = days.filter(\.isSealed).map(\.date)
        #expect(sealedDates == [day(1), day(3), day(6)])
    }
}
