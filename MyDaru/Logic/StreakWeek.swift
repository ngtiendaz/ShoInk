import Foundation

/// 7 ngày gần nhất (kết thúc ở hôm nay) cho màn ăn mừng streak: ngày nào có con dấu.
/// Thuần, dùng `Calendar` truyền vào để test được (`StreakWeekTests`).
enum StreakWeek {
    struct Day: Identifiable, Hashable, Sendable {
        var id: Date { date }
        /// Đầu ngày.
        let date: Date
        let isSealed: Bool
        let isToday: Bool
        /// Ngày sau hôm nay (chỉ có ở `calendarWeek`).
        var isFuture = false
    }

    static let length = 7

    static func days(endingAt now: Date, history: [SessionSummary], calendar: Calendar) -> [Day] {
        let today = calendar.startOfDay(for: now)
        let sealed = Set(history.filter(\.sealEarned).map { calendar.startOfDay(for: $0.date) })
        return (0..<length).reversed().compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return Day(date: date, isSealed: sealed.contains(date), isToday: offset == 0)
        }
    }

    /// Tuần lịch chứa `now`, luôn bắt đầu **Chủ nhật** (S M T W T F S — Daily, chốt 2026-12-10), không theo
    /// `firstWeekday` của locale. Ngày sau hôm nay `isFuture`, không bao giờ có con dấu.
    static func calendarWeek(containing now: Date, history: [SessionSummary], calendar: Calendar) -> [Day] {
        let today = calendar.startOfDay(for: now)
        let sealed = Set(history.filter(\.sealEarned).map { calendar.startOfDay(for: $0.date) })
        let weekday = calendar.component(.weekday, from: today)  // 1 = Chủ nhật
        guard let sunday = calendar.date(byAdding: .day, value: 1 - weekday, to: today) else { return [] }
        return (0..<length).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: sunday) else { return nil }
            return Day(
                date: date, isSealed: date <= today && sealed.contains(date), isToday: date == today,
                isFuture: date > today)
        }
    }
}
