import SwiftUI

/// Màn gốc của tab có thể ẩn tab bar (vd. Review đang trong phiên ôn).
/// Màn được push luôn ẩn tab bar.
struct HidesTabBarKey: PreferenceKey {
    static let defaultValue = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

extension View {
    func hidesTabBar(_ hidden: Bool = true) -> some View {
        preference(key: HidesTabBarKey.self, value: hidden)
    }
}
