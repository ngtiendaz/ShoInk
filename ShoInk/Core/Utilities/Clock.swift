import Foundation

/// Nguồn "bây giờ" tiêm được vào ViewModel — để test/preview cố định ngày giờ.
///
/// Quy ước: ViewModel nhận `now: @escaping () -> Date = { .now }` qua init (đã dùng ở Today, Word,
/// Writing, Phrase, Journal) và luôn gọi `now()` thay vì `Date.now`. Factory truyền `container.clock.now`.
/// Repository vẫn nhận ngày qua tham số (`session(on:)`, `dueCards(on:)`…), không tự đọc đồng hồ.
nonisolated struct AppClock: Sendable {
    let now: @Sendable () -> Date

    init(now: @escaping @Sendable () -> Date) {
        self.now = now
    }

    /// Đồng hồ hệ thống.
    static let system = AppClock { .now }

    /// Đồng hồ đứng yên tại `date` (test, preview, ảnh chụp màn hình).
    static func fixed(_ date: Date) -> AppClock {
        AppClock { date }
    }
}
