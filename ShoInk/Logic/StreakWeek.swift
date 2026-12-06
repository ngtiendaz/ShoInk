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
}
