import Foundation

/// Lịch con dấu của một tháng (Today › "Daily seals"): mỗi ngày là con dấu / đã học dở / bỏ lỡ / hôm nay / tương lai.
/// Thuần, không phụ thuộc UI — dùng `Calendar` truyền vào để test được.
struct SealCalendar: Hashable, Sendable {
    enum DayStatus: Hashable, Sendable {
        /// Phiên đủ 4 bước → con dấu.
        case sealed
        /// Có học nhưng chưa đủ 4 bước.
        case started
        case missed
        case today
        case future
    }

    struct Day: Identifiable, Hashable, Sendable {
        /// Ngày trong tháng (1…31); ô trống đầu tháng có id âm.
        let id: Int
        /// `nil` = ô trống đầu tháng (trước ngày 1).
        let number: Int?
        let status: DayStatus
        /// Ngày thật (đầu ngày); `nil` với ô trống.
        let date: Date?
    }

    let monthStart: Date
    let days: [Day]
    /// Số ngày có con dấu tính tới hôm nay.
    let sealedDays: Int
    /// Số ngày đã qua trong tháng, tính cả hôm nay.
    let elapsedDays: Int
    /// Chữ viết tắt thứ trong tuần theo locale, bắt đầu từ `calendar.firstWeekday`.
    let weekdaySymbols: [String]

    /// Dựng lịch của tháng chứa `now` từ lịch sử phiên (mỗi ngày tối đa một bản ghi).
    init(containing now: Date, history: [SessionSummary], calendar: Calendar) {
        let today = calendar.startOfDay(for: now)
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = max(0, min(calendar.firstWeekday - 1, symbols.count - 1))
        weekdaySymbols = Array(symbols[first...] + symbols[..<first])

        guard let monthStart = calendar.dateInterval(of: .month, for: now)?.start,
            let dayRange = calendar.range(of: .day, in: .month, for: now)
        else {
            self.monthStart = today
            days = []
            sealedDays = 0
            elapsedDays = 0
            return
        }
        self.monthStart = monthStart

        var recordsByDay: [Date: SessionSummary] = [:]
        for record in history {
            recordsByDay[calendar.startOfDay(for: record.date)] = record
        }

        let leadingBlanks = (calendar.component(.weekday, from: monthStart) - calendar.firstWeekday + 7) % 7
        var days = (0..<leadingBlanks).map { Day(id: -($0 + 1), number: nil, status: .future, date: nil) }
        var sealed = 0
        var elapsed = 0

        for number in dayRange {
            guard let date = calendar.date(byAdding: .day, value: number - 1, to: monthStart) else { continue }
            let record = recordsByDay[date]
            let status: DayStatus
            if date > today {
                status = .future
            } else {
                elapsed += 1
                if record?.sealEarned == true {
                    status = .sealed
                    sealed += 1
                } else if date == today {
                    status = .today
                } else if record != nil {
                    status = .started
                } else {
                    status = .missed
                }
            }
            days.append(Day(id: number, number: number, status: status, date: date))
        }
        self.days = days
        sealedDays = sealed
        elapsedDays = elapsed
    }
}
