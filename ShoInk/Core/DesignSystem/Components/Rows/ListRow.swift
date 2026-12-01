import SwiftUI

/// Figma: **List Row** — hàng độc lập dạng thẻ nhỏ: ô icon Shu tint (36, bo 12) + tiêu đề + giá trị phụ
/// bên phải + chevron tuỳ chọn. Ví dụ Today: "Review · 12 words due". Có `action` thì bấm được.
///
///     ListRow("Review", icon: .tabReview, value: "\(count) words due") { openReview() }
struct ListRow: View {
    private let title: LocalizedStringKey
    private let icon: ShoIcon?
    private let value: LocalizedStringKey?
    private let showsChevron: Bool
    private let action: (() -> Void)?

    init(
        _ title: LocalizedStringKey,
        icon: ShoIcon? = nil,
        value: LocalizedStringKey? = nil,
        showsChevron: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.icon = icon
        self.value = value
        self.showsChevron = showsChevron
        self.action = action
    }

    var body: some View {
        if let action {
            Button(action: action) { row }
                .buttonStyle(ShoPressableButtonStyle())
        } else {
            row.accessibilityElement(children: .combine)
        }
    }

    private var row: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
        return HStack(spacing: Spacing.sm) {
            if let icon {
                ShoIconView(icon, size: ShoSize.iconMedium)
                    .foregroundStyle(Color.sho.iconAccent)
                    .frame(width: Metrics.iconTile, height: Metrics.iconTile)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.sm, style: .continuous)
                            .fill(Color.sho.bgAccentTint))
            }
            Text(title)
                .shoTextStyle(.uiBodyStrong)
                .foregroundStyle(Color.sho.textPrimary)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let value {
                Text(value)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textSecondary)
                    .multilineTextAlignment(.trailing)
            }
            if showsChevron {
                ShoIconView(.forward, size: ShoSize.iconSmall)
                    .foregroundStyle(Color.sho.iconSecondary)
            }
        }
        .padding(.vertical, Spacing.sm)
        .padding(.leading, icon == nil ? Spacing.md : Spacing.sm)
        .padding(.trailing, Spacing.md)
        .frame(minHeight: ShoSize.touchMin)
        .background(shape.fill(Color.sho.bgSurface))
        .overlay(shape.strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth))
        .contentShape(shape)
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Ô icon vuông bo góc trước tiêu đề.
    static let iconTile: CGFloat = 36
}

#Preview {
    VStack(spacing: Spacing.sm) {
        ListRow("Review", icon: .tabReview, value: "12 words due") {}
        ListRow("Journal", icon: .tabJournal, value: "9 entries", showsChevron: true) {}
        ListRow("No icon, static row", value: "Value")
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
