import SwiftUI

/// Figma: **Chip** — Level · Status · Success · Prompt · Prompt Selected · Tag. Bo capsule.
/// - Level: cấp JLPT / loại từ ("N2", "noun · N2") — nền Ai tint, chữ Ai đậm.
/// - Status: trạng thái trên ô viết ("Stroke 3 / 4") — nền Ai, chữ Washi, cao 28.
/// - Success: kết quả đúng ("✓ Nice") — nền Shu tint, chữ Shu deep, cao 28.
/// - Prompt / Prompt Selected: gợi ý bấm được (JournalNew "Need an idea?") — cao 34, vùng chạm 44.
/// - Tag: nhãn phụ nhỏ (Notebook "today", "yesterday").
///
/// Truyền `action` để chip thành nút (thường dùng cho Prompt). `textStyle` thay chữ mặc định của variant.
struct ShoChip: View {
    enum Variant: CaseIterable {
        case level, status, success, prompt, promptSelected, tag
    }

    private let label: Text
    private let variant: Variant
    private let icon: ShoIcon?
    /// Thay text style mặc định của variant (vd. Journal "4 new words" dùng `.uiTab` trên chip Level).
    private let textStyle: ShoTextStyle?
    private let action: (() -> Void)?

    /// Nhãn UI (qua String Catalog).
    init(_ title: LocalizedStringKey, variant: Variant, icon: ShoIcon? = nil, textStyle: ShoTextStyle? = nil,
        action: (() -> Void)? = nil) {
        self.label = Text(title)
        self.variant = variant
        self.icon = icon
        self.textStyle = textStyle
        self.action = action
    }

    /// Nhãn dựng sẵn (vd. `Text(resource)` từ ViewModel, hoặc `Text(verbatim:)`).
    init(_ label: Text, variant: Variant, icon: ShoIcon? = nil, textStyle: ShoTextStyle? = nil,
        action: (() -> Void)? = nil) {
        self.label = label
        self.variant = variant
        self.icon = icon
        self.textStyle = textStyle
        self.action = action
    }

    /// Nhãn là dữ liệu đã định dạng sẵn (vd. "N2", chữ Nhật) — không dịch.
    init(verbatim title: String, variant: Variant, icon: ShoIcon? = nil, textStyle: ShoTextStyle? = nil,
        action: (() -> Void)? = nil) {
        self.label = Text(verbatim: title)
        self.variant = variant
        self.icon = icon
        self.textStyle = textStyle
        self.action = action
    }

    var body: some View {
        if let action {
            Button(action: action) {
                chip
                    .frame(minHeight: ShoSize.touchMin)
                    .contentShape(Rectangle())
            }
            .buttonStyle(ShoPressableButtonStyle())
            .accessibilityAddTraits(variant == .promptSelected ? .isSelected : [])
        } else {
            chip
                .accessibilityElement(children: .combine)
        }
    }

    private var chip: some View {
        HStack(spacing: Spacing.xxs) {
            if let icon {
                ShoIconView(icon, size: variant.iconSize)
            }
            label
                .shoTextStyle(textStyle ?? variant.textStyle)
                .multilineTextAlignment(.leading)
        }
        .foregroundStyle(variant.foreground)
        .padding(.horizontal, variant.horizontalPadding)
        .padding(.vertical, variant.verticalPadding)
        .frame(minHeight: variant.minHeight)
        .background(Capsule().fill(variant.background))
        .overlay {
            if let border = variant.border {
                Capsule().strokeBorder(border, lineWidth: Metrics.borderWidth)
            }
        }
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Status / Success.
    static let statusHeight: CGFloat = 28
    /// Prompt.
    static let promptHeight: CGFloat = 34
    /// Padding ngang của chip nhỏ Level (10) và Prompt (14) — không có token khớp.
    static let levelHorizontalPadding: CGFloat = 10
    static let promptHorizontalPadding: CGFloat = 14
    static let tagVerticalPadding: CGFloat = 3
}

extension ShoChip.Variant {
    fileprivate var textStyle: ShoTextStyle {
        switch self {
        case .level: .uiLabelBold
        case .status, .success: .uiCaption
        case .prompt, .promptSelected: .uiCallout
        case .tag: .uiTab
        }
    }

    fileprivate var iconSize: CGFloat { ShoSize.iconSmall }

    fileprivate var foreground: Color {
        switch self {
        case .level: Color.sho.textBrand
        case .status, .promptSelected: Color.sho.textOnBrand
        case .success: Color.sho.textAccentDeep
        case .prompt: Color.sho.textPrimary
        case .tag: Color.sho.textSecondary
        }
    }

    fileprivate var background: Color {
        switch self {
        case .level: Color.sho.bgBrandTint
        case .status, .promptSelected: Color.sho.bgBrand
        case .success: Color.sho.bgAccentTint
        case .prompt: Color.sho.bgSurface
        case .tag: Color.sho.bgTrack
        }
    }

    fileprivate var border: Color? {
        switch self {
        case .prompt: Color.sho.borderSubtle
        case .promptSelected: Color.sho.borderBrand
        case .level, .status, .success, .tag: nil
        }
    }

    fileprivate var horizontalPadding: CGFloat {
        switch self {
        case .level: Metrics.levelHorizontalPadding
        case .status, .success: Spacing.sm
        case .prompt, .promptSelected: Metrics.promptHorizontalPadding
        case .tag: Spacing.xs
        }
    }

    fileprivate var verticalPadding: CGFloat {
        switch self {
        case .level: Spacing.xxs
        case .tag: Metrics.tagVerticalPadding
        case .status, .success, .prompt, .promptSelected: Spacing.xxs
        }
    }

    fileprivate var minHeight: CGFloat? {
        switch self {
        case .status, .success: Metrics.statusHeight
        case .prompt, .promptSelected: Metrics.promptHeight
        case .level, .tag: nil
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: Spacing.md) {
        HStack(spacing: Spacing.xs) {
            ShoChip(verbatim: "N2", variant: .level)
            ShoChip("noun · N2", variant: .level)
            ShoChip("Stroke 3 / 4", variant: .status)
            ShoChip("Nice", variant: .success, icon: .check)
        }
        HStack(spacing: Spacing.xs) {
            ShoChip("What did you notice today?", variant: .promptSelected) {}
            ShoChip("Tomorrow's plan", variant: .prompt) {}
        }
        HStack(spacing: Spacing.xs) {
            ShoChip("today", variant: .tag)
            ShoChip("yesterday", variant: .tag)
        }
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
