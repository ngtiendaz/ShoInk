import SwiftUI

/// Một lựa chọn trong `ShoSegmentedControl` (Figma: Segment).
/// Nhãn UI dùng `LocalizedStringKey`; nhãn không dịch (N5…N1) dùng `verbatim:`.
struct ShoSegment<Value: Hashable>: Identifiable {
    let value: Value
    let title: Text

    var id: Value { value }

    init(_ value: Value, title: LocalizedStringKey) {
        self.value = value
        self.title = Text(title)
    }

    init(_ value: Value, verbatim title: String) {
        self.value = value
        self.title = Text(verbatim: title)
    }
}
