import Foundation

/// TẠM (2026-12-10): 3 bài Daily Reading cố định để dựng giao diện Daily, chưa có trong `MockData.json`
/// và chưa có màn đọc. Thay bằng repository thật khi có BE.
final class MockReadingRepository: ReadingRepository {
    func dailyReadings(on date: Date) async throws -> [DailyReading] {
        Self.samples
    }

    private static let samples: [DailyReading] = [
        DailyReading(
            id: "r-breakfast", title: "朝ごはん", glyph: "朝", level: .n5,
            subtitle: Localized(["en": "My breakfast"]), sentenceCount: 6),
        DailyReading(
            id: "r-station", title: "駅まで", glyph: "駅", level: .n5,
            subtitle: Localized(["en": "To the station"]), sentenceCount: 5),
        DailyReading(
            id: "r-weekend", title: "週末の公園", glyph: "公", level: .n4,
            subtitle: Localized(["en": "A weekend in the park"]), sentenceCount: 8),
    ]
}
