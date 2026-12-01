import SwiftUI

/// Phản hồi khi nhấn dùng chung cho mọi thứ bấm được trong design system
/// (icon button, chip, row, tab): mờ đi `ShoOpacity.pressed` + thu nhỏ nhẹ.
/// Trạng thái disabled do component tự xử lý (đọc `isEnabled`).
struct ShoPressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? ShoOpacity.pressed : 1)
            .scaleEffect(configuration.isPressed ? Metrics.pressedScale : 1)
            .animation(.easeOut(duration: Metrics.pressDuration), value: configuration.isPressed)
    }
}

private enum Metrics {
    /// Thu nhỏ khi nhấn (cảm giác "ấn xuống").
    static let pressedScale: CGFloat = 0.97
    static let pressDuration: Double = 0.12
}

#Preview {
    VStack(spacing: Spacing.md) {
        Button {} label: {
            Text(verbatim: "Press me")
                .shoTextStyle(.uiBodyStrong)
                .foregroundStyle(Color.sho.textPrimary)
                .padding(Spacing.md)
                .background(Capsule().fill(Color.sho.bgSurface))
        }
        .buttonStyle(ShoPressableButtonStyle())
    }
    .padding(Spacing.xxl)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
