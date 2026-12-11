import SwiftUI

extension View {
    /// `.shoShadow(_:)` khi có giá trị; `nil` = không đổ bóng (vd. nút disabled, nút Secondary).
    @ViewBuilder
    func shoShadow(optional shadow: ShoShadow?) -> some View {
        if let shadow {
            self.shoShadow(shadow)
        } else {
            self
        }
    }
}
