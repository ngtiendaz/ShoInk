import Foundation

/// Luật chấm nét TẠM của Phase 1 (Writing, Phrase, Review) — thay bằng `StrokeMatcher` thật ở C4.
///
/// - Một ký tự "xong" khi đã vẽ đủ số nét (không xét hình dạng/hướng).
/// - Độ chính xác giả cố định `accuracy` cho mọi ký tự đã xong.
nonisolated enum StrokeCheckPlaceholder {
    /// Độ chính xác giả (0…1) ghi vào phiên/thẻ ôn khi ký tự xong.
    static let accuracy: Double = 0.9

    /// `true` khi đã vẽ đủ nét. `expectedStrokes ≤ 0` (thiếu dữ liệu nét) → cần ít nhất 1 nét.
    static func isComplete(drawnStrokes: Int, expectedStrokes: Int) -> Bool {
        drawnStrokes >= max(expectedStrokes, 1)
    }

    /// Độ chính xác giả của một ký tự: `accuracy` khi xong, `nil` khi chưa.
    static func accuracy(drawnStrokes: Int, expectedStrokes: Int) -> Double? {
        isComplete(drawnStrokes: drawnStrokes, expectedStrokes: expectedStrokes) ? accuracy : nil
    }
}
