import Foundation

/// Phiên học hằng ngày, lịch sử, streak, con dấu (Phase 2: SwiftData + CloudKit).
protocol SessionRepository: Sendable {
    /// Phiên của ngày `date` (tạo mới với từ/câu của ngày nếu chưa có).
    ///
    /// Luật bước Ôn tập: nếu không có thẻ nào đến hạn trong ngày `date` thì bước `.review` được trả về
    /// với `status == .done` (mọi hàm trả `DailySession` đều áp luật này) — phiên vẫn hoàn thành được.
    func session(on date: Date) async throws -> DailySession
    @discardableResult
    func updateStep(_ kind: DailySession.StepKind, status: DailySession.StepStatus, progress: Int?, on date: Date)
        async throws -> DailySession
    /// Cộng dồn số liệu luyện tập vào phiên hôm nay.
    @discardableResult
    func recordActivity(charactersWritten: Int, wordsReviewed: Int, strokeAccuracy: Double?, on date: Date)
        async throws -> DailySession
    /// Lưu phiên hôm nay vào lịch sử (đủ 4 bước → con dấu).
    @discardableResult
    func completeSession(on date: Date) async throws -> SessionSummary
    /// Lịch sử, mới nhất trước.
    func history() async throws -> [SessionSummary]
    /// Số ngày liên tiếp có con dấu tính đến `date` (tính cả hôm nay nếu đã xong).
    func streak(asOf date: Date) async throws -> Int
}
