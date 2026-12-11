import Foundation

/// Mức nhớ người dùng tự đánh giá sau khi viết lại từ.
enum ReviewRating: String, CaseIterable, Hashable, Sendable {
    case again, hard, good, easy
}

/// Thẻ ôn SRS cho một từ.
struct ReviewCard: Identifiable, Hashable, Sendable {
    enum Source: String, Hashable, Sendable {
        case dailyWord, journal
    }

    let id: String
    let wordId: Word.ID
    let source: Source
    let addedAt: Date
    var repetitions: Int
    var easeFactor: Double
    var intervalDays: Int
    var dueAt: Date
    var lastReviewedAt: Date?
    var lastRating: ReviewRating?
    /// 0…1
    var lastStrokeAccuracy: Double?
    /// Số lần quên (bấm Again). Từ chưa thuộc có `lapses ≥ WordMasteryRules.trickyLapses` → nhóm "Tricky" ở Notebook.
    var lapses: Int = 0

    /// Khoảng ôn từ ngưỡng này trở lên → coi là "đã thuộc" (Notebook › Known), dưới ngưỡng → "đang học".
    static let knownIntervalDays = 21

    /// Đã thuộc: khoảng ôn ≥ `knownIntervalDays` ngày.
    var isKnown: Bool { intervalDays >= Self.knownIntervalDays }

    func isDue(on date: Date, calendar: Calendar = .current) -> Bool {
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: date)) else {
            return dueAt <= date
        }
        return dueAt < endOfDay
    }
}
