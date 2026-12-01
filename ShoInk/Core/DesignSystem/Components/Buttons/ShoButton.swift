import SwiftUI

/// Figma: **Button** (Primary / Accent / Secondary × Large 56 / Medium 40 / Small 36)
/// và **Button On Brand** (On Brand / Outline On Brand — dùng trên nền Ai: Login, Done).
/// Bo capsule; icon tuỳ chọn ở đầu/cuối; `fullWidth` cho nút đáy màn hình.
///
///     ShoButton("Start writing", style: .primary, trailingIcon: .next, fullWidth: true) { ... }
struct ShoButton: View {
    enum Style: CaseIterable {
        /// Nền Sumi, chữ Washi, bóng Button Primary.
        case primary
        /// Nền Shu, chữ Paper, bóng Button Accent.
        case accent
        /// Nền Paper, viền Sumi 1pt.
        case secondary
        /// Trên nền Ai: nền Washi, chữ Ai ("Back to Today").
        case onBrand
        /// Trên nền Ai: viền Washi 40%, chữ Washi ("Write in your journal").
        case outlineOnBrand
    }

    enum Size: CaseIterable {
        case large, medium, small
    }

    private let title: LocalizedStringKey
    private let style: Style
    private let size: Size
    private let leadingIcon: ShoIcon?
    private let trailingIcon: ShoIcon?
    private let fullWidth: Bool
    private let action: () -> Void

    init(
        _ title: LocalizedStringKey,
        style: Style = .primary,
        size: Size = .large,
        leadingIcon: ShoIcon? = nil,
        trailingIcon: ShoIcon? = nil,
        fullWidth: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.size = size
        self.leadingIcon = leadingIcon
        self.trailingIcon = trailingIcon
        self.fullWidth = fullWidth
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                if let leadingIcon {
                    ShoIconView(leadingIcon, size: size.iconSize)
                }
                Text(title)
                if let trailingIcon {
                    ShoIconView(trailingIcon, size: size.iconSize)
                }
            }
        }
        .buttonStyle(ShoButtonStyle(style: style, size: size, fullWidth: fullWidth))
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
            ShoButton("Start writing", style: .primary, leadingIcon: .edit, fullWidth: true) {}
            ShoButton("Translate to Japanese", style: .accent, fullWidth: true) {}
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
        ShoButton("Back to Today", style: .onBrand, fullWidth: true) {}
        ShoButton("Write in your journal", style: .outlineOnBrand, leadingIcon: .edit, fullWidth: true) {}
        ShoButton("Copy it out", style: .outlineOnBrand, size: .small, trailingIcon: .next) {}
        ShoButton("Disabled", style: .onBrand, fullWidth: true) {}
            .disabled(true)
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgBrand)
}
