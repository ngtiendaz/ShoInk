import SwiftUI

/// Nền màn hình chuẩn: Washi + shippo sáng (hầu hết màn) hoặc Ai + shippo tối (Sign in, Session complete).
/// Dùng: `.shoScreenBackground()` / `.shoScreenBackground(.dark)`. Tràn cả safe area.
struct ShoScreenBackground: ViewModifier {
    var tone: ShippoBackground.Tone = .light

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    tone == .light ? Color.sho.bgApp : Color.sho.bgBrand
                    ShippoBackground(tone)
                }
                .ignoresSafeArea()
            }
    }
}

extension View {
    /// Nền màn hình: `.light` = Washi + shippo Ai 7%; `.dark` = Ai + shippo Washi 7%.
    func shoScreenBackground(_ tone: ShippoBackground.Tone = .light) -> some View {
        modifier(ShoScreenBackground(tone: tone))
    }
}

#Preview {
    HStack(spacing: 0) {
        Text(verbatim: "Washi")
            .shoTextStyle(.uiHeadline)
            .foregroundStyle(Color.sho.textPrimary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .shoScreenBackground()
        Text(verbatim: "Ai")
            .shoTextStyle(.uiHeadline)
            .foregroundStyle(Color.sho.textOnBrand)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .shoScreenBackground(.dark)
    }
}
