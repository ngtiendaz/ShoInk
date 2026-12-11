import SwiftUI

/// Một nút trong `ToolPill`.
struct ToolPillItem: Identifiable {
    let id: ShoIcon
    let icon: ShoIcon
    let accessibilityLabel: LocalizedStringKey
    let isEnabled: Bool
    let isActive: Bool
    let action: () -> Void

    /// - Parameters:
    ///   - icon: icon (`.undo`, `.clear`, `.hint`, `.play`…). Mỗi icon chỉ xuất hiện một lần trong pill.
    ///   - accessibilityLabel: nhãn VoiceOver, vd. "Undo stroke", "Clear", "Play stroke animation".
    ///   - isActive: trạng thái bật (vd. đang phát) → icon bản filled, màu Shu.
    init(
        _ icon: ShoIcon,
        accessibilityLabel: LocalizedStringKey,
        isEnabled: Bool = true,
        isActive: Bool = false,
        action: @escaping () -> Void
    ) {
        self.id = icon
        self.icon = icon
        self.accessibilityLabel = accessibilityLabel
        self.isEnabled = isEnabled
        self.isActive = isActive
        self.action = action
    }
}

/// Tool Pill — thanh viên nang chứa các nút icon của ô viết (undo, phát nét / gợi ý, xoá).
/// Cao 64, nền giấy, viền Line, bóng `.tabBar`; các nút chia đều (space-around).
///
/// ```swift
/// ToolPill(items: [
///     ToolPillItem(.undo, accessibilityLabel: "Undo stroke", isEnabled: vm.canUndo) { vm.undo() },
///     ToolPillItem(.play, accessibilityLabel: "Play stroke animation") { vm.play() },
///     ToolPillItem(.clear, accessibilityLabel: "Clear") { vm.clear() },
/// ])
/// ```
struct ToolPill: View {
    let items: [ToolPillItem]

    init(items: [ToolPillItem]) {
        self.items = items
    }

    private enum Metrics {
        /// Vùng chạm mỗi nút 48pt (≥ touchMin 44).
        static let buttonSize: CGFloat = 48
        static let borderWidth: CGFloat = 1
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                Spacer(minLength: 0)
                Button(action: item.action) {
                    ShoIconView(item.icon, size: ShoSize.iconLarge, filled: item.isActive)
                        .foregroundStyle(item.isActive ? Color.sho.iconAccent : Color.sho.iconPrimary)
                        .frame(width: Metrics.buttonSize, height: Metrics.buttonSize)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .disabled(!item.isEnabled)
                .opacity(item.isEnabled ? 1 : ShoOpacity.disabled)
                .accessibilityLabel(Text(item.accessibilityLabel))
                .accessibilityAddTraits(item.isActive ? .isSelected : [])
                Spacer(minLength: 0)
            }
        }
        .frame(height: ShoSize.buttonXL)
        .frame(maxWidth: .infinity)
        .background(Color.sho.bgSurface, in: Capsule())
        .overlay(Capsule().strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth))
        .shoShadow(.tabBar)
    }
}

#Preview {
    VStack(spacing: Spacing.xl) {
        ToolPill(items: [
            ToolPillItem(.undo, accessibilityLabel: "Undo stroke") {},
            ToolPillItem(.play, accessibilityLabel: "Play stroke animation") {},
            ToolPillItem(.clear, accessibilityLabel: "Clear") {},
        ])
        ToolPill(items: [
            ToolPillItem(.undo, accessibilityLabel: "Undo stroke", isEnabled: false) {},
            ToolPillItem(.hint, accessibilityLabel: "Show stroke hint", isActive: true) {},
            ToolPillItem(.clear, accessibilityLabel: "Clear") {},
        ])
    }
    .padding(Spacing.screen)
    .background(Color.sho.bgApp)
}
