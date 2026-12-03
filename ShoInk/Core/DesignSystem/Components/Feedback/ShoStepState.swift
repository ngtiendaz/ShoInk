import SwiftUI

/// Trạng thái 1 bước/lần lặp — dùng chung cho `SessionProgress` và `RepetitionDots`.
enum ShoStepState: CaseIterable, Sendable {
    case done
    case current
    case pending

    /// Giá trị đọc cho VoiceOver (chuỗi mặc định — `SessionProgress`/`RepetitionDots` cho phép caller thay).
    var accessibilityValue: Text { Text(accessibilityValueResource) }

    var accessibilityValueResource: LocalizedStringResource {
        switch self {
        case .done: LocalizedStringResource("Done", comment: "Step state: finished")
        case .current: LocalizedStringResource("Current", comment: "Step state: in progress")
        case .pending: LocalizedStringResource("Not started", comment: "Step state: not reached yet")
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

    /// Như `states(current:total:)` nhưng chỉ số 0-based: `count` phần tử, `currentIndex` là phần tử đang làm
    /// (trước = done, sau = pending). `currentIndex >= count` = tất cả done; `currentIndex < 0` = tất cả pending.
    ///
    ///     ShoStepState.states(count: 3, currentIndex: repetitionsDone) // lần lặp 1…3 của một chữ
    static func states(count: Int, currentIndex: Int) -> [ShoStepState] {
        guard count > 0 else { return [] }
        return (0..<count).map { index in
            if index < currentIndex { .done } else if index == currentIndex { .current } else { .pending }
        }
    }
}
