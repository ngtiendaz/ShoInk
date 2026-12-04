import Foundation
import Testing

@testable import ShoInk

struct SealCalendarTests {
    /// Lịch Gregorian, tuần bắt đầu Chủ nhật, múi giờ cố định để test ổn định.
    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        calendar.firstWeekday = 1
        calendar.locale = Locale(identifier: "en_US")
        return calendar
    }

    private static func day(_ day: Int, month: Int = 12, year: Int = 2026) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private static func record(_ day: Int, sealed: Bool) -> SessionSummary {
        SessionSummary(
            date: Self.day(day), wordId: "w", phraseId: "p", minutes: 10, charactersWritten: 4, wordsReviewed: 3,
            strokeAccuracy: 0.9, sealEarned: sealed)
    }

    @Test func leadingBlanksMatchFirstWeekday() {
        // 1/12/2026 là thứ Ba → 2 ô trống (CN, T2) khi tuần bắt đầu Chủ nhật.
        let month = SealCalendar(containing: Self.day(4), history: [], calendar: Self.calendar)
        #expect(month.days.prefix(while: { $0.number == nil }).count == 2)
        #expect(month.days.compactMap(\.number) == Array(1...31))
        #expect(month.weekdaySymbols.first == "S")
    }

    @Test func statusesAndCounts() {
        let history = [Self.record(1, sealed: true), Self.record(2, sealed: false), Self.record(3, sealed: true)]
        let month = SealCalendar(containing: Self.day(4), history: history, calendar: Self.calendar)
        let byNumber = Dictionary(uniqueKeysWithValues: month.days.compactMap { day in day.number.map { ($0, day.status) } })
        #expect(byNumber[1] == .sealed)
        #expect(byNumber[2] == .started)
        #expect(byNumber[3] == .sealed)
        #expect(byNumber[4] == .today)
        #expect(byNumber[5] == .future)
        #expect(month.sealedDays == 2)
        #expect(month.elapsedDays == 4)
    }

    @Test func todaySealedShowsSeal() {
        let month = SealCalendar(containing: Self.day(4), history: [Self.record(4, sealed: true)], calendar: Self.calendar)
        #expect(month.days.first { $0.number == 4 }?.status == .sealed)
        #expect(month.sealedDays == 1)
    }

    @Test func pastDayWithoutRecordIsMissed() {
        let month = SealCalendar(containing: Self.day(4), history: [], calendar: Self.calendar)
        #expect(month.days.first { $0.number == 1 }?.status == .missed)
        #expect(month.sealedDays == 0)
    }

    @Test func otherMonthsAreIgnored() {
        let november = SessionSummary(
            date: Self.day(30, month: 11), wordId: "w", phraseId: "p", minutes: 10, charactersWritten: 4,
            wordsReviewed: 3, strokeAccuracy: 0.9, sealEarned: true)
        let month = SealCalendar(containing: Self.day(4), history: [november], calendar: Self.calendar)
        #expect(month.sealedDays == 0)
    }
}
