import SwiftUI

/// Figma: **Avatar Button** — nút tròn 40 nền Paper, viền Line, icon người, bóng Raised; vùng chạm 44.
/// Góc trên phải mọi màn gốc của tab → mở Me (pivot 2026-12-09: Me không còn là tab).
struct AvatarButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ShoIconView(.tabMe, size: ShoSize.iconMedium)
                .foregroundStyle(Color.sho.iconPrimary)
                .frame(width: Metrics.diameter, height: Metrics.diameter)
                .background(Circle().fill(Color.sho.bgSurface))
                .overlay(Circle().strokeBorder(Color.sho.borderDefault, lineWidth: ShoBorder.hairline))
                .shoShadow(.raised)
                .frame(minWidth: ShoSize.touchMin, minHeight: ShoSize.touchMin)
                .contentShape(Circle())
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityLabel(Text("Me", comment: "Avatar button that opens profile and settings"))
    }

    private enum Metrics {
        static let diameter: CGFloat = 40
    }
}

#Preview {
    AvatarButton {}
        .padding()
        .background(Color.sho.bgApp)
}
