import Foundation

/// Phiên học hằng ngày, lịch sử, streak, con dấu (Phase 2: SwiftData + CloudKit).
protocol SessionRepository: Sendable {
    /// Phiên của ngày `date` (tạo mới với từ/câu của ngày nếu chưa có). 3 bước New word · Write · Copy;
    /// ôn tập không thuộc phiên (chỉ cộng số từ đã ôn qua `recordActivity`).
    func session(on date: Date) async throws -> DailySession
    @discardableResult
    func updateStep(_ kind: DailySession.StepKind, status: DailySession.StepStatus, progress: Int?, on date: Date)
        async throws -> DailySession
    /// Cộng dồn số liệu luyện tập vào phiên hôm nay.
    @discardableResult
    func recordActivity(charactersWritten: Int, wordsReviewed: Int, strokeAccuracy: Double?, on date: Date)
        async throws -> DailySession
    /// Bản ghi lịch sử của ngày `date` (chỉ đọc). Bản ghi được cập nhật **mỗi khi** `updateStep` /
    /// `recordActivity` chạy (SCREEN_FLOWS §7 #1): ngày làm dở có bản ghi `sealEarned == false`, đủ 3 bước →
    /// con dấu (đủ 3 bước) + streak ngay, không cần mở màn Session complete.
    func summary(on date: Date) async throws -> SessionSummary
    /// Lịch sử, mới nhất trước.
    func history() async throws -> [SessionSummary]
    /// Số ngày liên tiếp có con dấu tính đến `date` (tính cả hôm nay nếu đã xong).
    func streak(asOf date: Date) async throws -> Int
}
