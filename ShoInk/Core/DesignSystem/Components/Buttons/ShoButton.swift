import SwiftUI

/// Figma: **Button** (Primary / Accent / Secondary × Large 56 / Medium 40 / Small 36)
/// và **Button On Brand** (On Brand / Outline On Brand — dùng trên nền Ai: Login, Done).
/// Bo capsule; icon tuỳ chọn ở đầu/cuối; `fullWidth` cho nút đáy màn hình.
///
/// Cỡ (chiều cao · chữ · bóng):
/// - `.extraLarge` 58 · 16 · có bóng — CTA chính có icon ("Start writing", "Translate to Japanese").
/// - `.large` 56 · 16 · có bóng — nút đáy màn hình.
/// - `.largeCompact` 52 · 15 · có bóng (nếu style có) — nút phụ cạnh nút Large ("Write in your journal").
/// - `.medium` 40 · 14 · không bóng — nút trong thẻ ("Learn & write").
/// - `.small` 36 · 12 · không bóng ("Copy it out").
/// - `.extraSmall` 32 · 12 · không bóng ("Review now").
///
/// `textStyle` thay chữ mặc định của cỡ (vd. `.uiButtonBold` cho "Back to Daily").
/// `isLoading`: hiện vòng xoay thay nhãn (giữ nguyên kích thước), bỏ qua chạm.
///
///     ShoButton("Start writing", style: .primary, size: .extraLarge, leadingIcon: .edit, fullWidth: true) { ... }
struct ShoButton: View {
    enum Style: CaseIterable {
        /// Nền Sumi, chữ Washi, bóng Button Primary.
        case primary
        /// Nền Shu, chữ Paper, bóng Button Accent.
        case accent
        /// Nền Paper, viền Sumi 1pt.
        case secondary
        /// Trên nền Ai: nền Washi, chữ Ai ("Back to Daily").
        case onBrand
        /// Trên nền Ai: viền Washi 40%, chữ Washi ("Write in your journal").
        case outlineOnBrand
    }

    enum Size: CaseIterable {
        case extraLarge, large, largeCompact, medium, small, extraSmall
    }

    private let title: Text
    private let style: Style
    private let size: Size
    private let textStyle: ShoTextStyle?
    private let leadingIcon: ShoIcon?
    private let trailingIcon: ShoIcon?
    private let fullWidth: Bool
    private let isLoading: Bool
    private let action: () -> Void

    init(
        _ title: LocalizedStringKey,
        style: Style = .primary,
        size: Size = .large,
        textStyle: ShoTextStyle? = nil,
        leadingIcon: ShoIcon? = nil,
        trailingIcon: ShoIcon? = nil,
        fullWidth: Bool = false,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.init(
            title: Text(title), style: style, size: size, textStyle: textStyle, leadingIcon: leadingIcon,
            trailingIcon: trailingIcon, fullWidth: fullWidth, isLoading: isLoading, action: action)
    }

    /// Tiêu đề dựng sẵn, vd. `Text(resource)` khi chuỗi đến từ Models ("Continue: Write" theo bước kế của
    /// phiên). Nhận `Text` thay vì `LocalizedStringResource` để chuỗi literal không bị mơ hồ giữa hai init.
    init(
        _ title: Text,
        style: Style = .primary,
        size: Size = .large,
        textStyle: ShoTextStyle? = nil,
        leadingIcon: ShoIcon? = nil,
        trailingIcon: ShoIcon? = nil,
        fullWidth: Bool = false,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.init(
            title: title, style: style, size: size, textStyle: textStyle, leadingIcon: leadingIcon,
            trailingIcon: trailingIcon, fullWidth: fullWidth, isLoading: isLoading, action: action)
    }

    private init(
        title: Text, style: Style, size: Size, textStyle: ShoTextStyle?, leadingIcon: ShoIcon?,
        trailingIcon: ShoIcon?, fullWidth: Bool, isLoading: Bool, action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.size = size
        self.textStyle = textStyle
        self.leadingIcon = leadingIcon
        self.trailingIcon = trailingIcon
        self.fullWidth = fullWidth
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button {
            guard !isLoading else { return }
            action()
        } label: {
            HStack(spacing: Spacing.xs) {
                if let leadingIcon {
                    ShoIconView(leadingIcon, size: size.iconSize)
                }
                title
                if let trailingIcon {
                    ShoIconView(trailingIcon, size: size.iconSize)
                }
            }
        }
        .buttonStyle(ShoButtonStyle(
            style: style, size: size, fullWidth: fullWidth, textStyle: textStyle, isLoading: isLoading))
    }
}

#Preview("Light background") {
    ScrollView {
        VStack(alignment: .leading, spacing: Spacing.md) {
            ForEach([ShoButton.Style.primary, .accent, .secondary], id: \.self) { style in
                ForEach(ShoButton.Size.allCases, id: \.self) { size in
                    ShoButton("Learn & write", style: style, size: size, trailingIcon: .next) {}
                }
            }
            ShoButton("Start writing", style: .primary, size: .extraLarge, leadingIcon: .edit, fullWidth: true) {}
            ShoButton("Translate to Japanese", style: .accent, size: .extraLarge, textStyle: .uiButtonBold,
                      fullWidth: true) {}
            ShoButton("Translating", style: .accent, size: .extraLarge, fullWidth: true, isLoading: true) {}
            ShoButton("Add 3 to review", style: .secondary, fullWidth: true) {}
            ShoButton("Disabled", style: .primary, fullWidth: true) {}
                .disabled(true)
        }
        .padding(Spacing.screen)
    }
    .background(Color.sho.bgApp)
}

#Preview("On brand") {
    VStack(spacing: Spacing.sm) {
        ShoButton("Back to Daily", style: .onBrand, textStyle: .uiButtonBold, fullWidth: true) {}
        ShoButton("Write in your journal", style: .outlineOnBrand, size: .largeCompact, leadingIcon: .edit,
                  fullWidth: true) {}
        ShoButton("Copy it out", style: .outlineOnBrand, size: .small, trailingIcon: .next) {}
        ShoButton("Disabled", style: .onBrand, fullWidth: true) {}
            .disabled(true)
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgBrand)
}
