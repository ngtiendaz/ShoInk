import SwiftUI

/// Trạng thái 1 bước/lần lặp — dùng chung cho `SessionProgress` và `RepetitionDots`.
enum ShoStepState: CaseIterable, Sendable {
    case done
    case current
    case pending

    /// Giá trị đọc cho VoiceOver.
    var accessibilityValue: Text {
        switch self {
        case .done: Text("Done", comment: "Step state: finished")
        case .current: Text("Current", comment: "Step state: in progress")
        case .pending: Text("Not started", comment: "Step state: not reached yet")
        }
    }

    /// Dựng mảng trạng thái từ vị trí hiện tại (1-based): trước = done, đúng = current, sau = pending.
    /// `current > total` = tất cả done.
    static func states(current: Int, total: Int) -> [ShoStepState] {
        guard total > 0 else { return [] }
        return (1...total).map { index in
            if index < current { .done } else if index == current { .current } else { .pending }
        }
    }
}
