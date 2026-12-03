import SwiftUI

/// ButtonStyle của `ShoButton` — dùng trực tiếp khi label cần tuỳ biến
/// (vd. nút "あ Translate to Japanese" có ký tự Nhật ở đầu):
/// `Button(action: translate) { ... }.buttonStyle(ShoButtonStyle(style: .accent, size: .large, fullWidth: true))`.
///
/// - `textStyle`: thay chữ mặc định của cỡ (vd. `.uiButtonBold`). Font đặt trên `Text` trong label vẫn được ưu tiên.
/// - `isLoading`: ẩn nhãn (giữ kích thước) và hiện vòng xoay màu chữ. Khi dùng trực tiếp style này,
///   caller tự bỏ qua action lúc đang tải (`ShoButton` đã tự làm).
struct ShoButtonStyle: ButtonStyle {
    let style: ShoButton.Style
    let size: ShoButton.Size
    var fullWidth = false
    var textStyle: ShoTextStyle?
    var isLoading = false

    init(
        style: ShoButton.Style = .primary,
        size: ShoButton.Size = .large,
        fullWidth: Bool = false,
        textStyle: ShoTextStyle? = nil,
        isLoading: Bool = false
    ) {
        self.style = style
        self.size = size
        self.fullWidth = fullWidth
        self.textStyle = textStyle
        self.isLoading = isLoading
    }

    func makeBody(configuration: Configuration) -> some View {
        ShoButtonStyleBody(
            configuration: configuration, style: style, size: size, fullWidth: fullWidth,
            textStyle: textStyle ?? size.textStyle, isLoading: isLoading)
    }
}

private struct ShoButtonStyleBody: View {
    let configuration: ButtonStyleConfiguration
    let style: ShoButton.Style
    let size: ShoButton.Size
    let fullWidth: Bool
    let textStyle: ShoTextStyle
    let isLoading: Bool

    @Environment(\.isEnabled) private var isEnabled

    private var shadow: ShoShadow? {
        guard size.hasShadow, isEnabled, !configuration.isPressed else { return nil }
        return style.shadow
    }

    var body: some View {
        configuration.label
            .shoTextStyle(textStyle)
            .multilineTextAlignment(.center)
            .foregroundStyle(style.foreground)
            .opacity(isLoading ? 0 : 1)
            .overlay {
                if isLoading {
                    ProgressView()
                        .controlSize(size.hasShadow ? .regular : .small)
                        .tint(style.foreground)
                }
            }
            .padding(.horizontal, size.horizontalPadding)
            .padding(.vertical, Spacing.xs)
            .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: size.height)
            .background(Capsule().fill(style.background))
            .overlay {
                if let border = style.border {
                    Capsule().strokeBorder(border, lineWidth: Metrics.borderWidth)
                }
            }
            .shoShadow(optional: shadow)
            // Vùng chạm tối thiểu 44 cho cỡ Medium/Small.
            .frame(minHeight: ShoSize.touchMin)
            .contentShape(Rectangle())
            .opacity(isEnabled ? (configuration.isPressed ? ShoOpacity.pressed : 1) : ShoOpacity.disabled)
            .scaleEffect(configuration.isPressed ? Metrics.pressedScale : 1)
            .animation(.easeOut(duration: Metrics.pressDuration), value: configuration.isPressed)
            .accessibilityAddTraits(isLoading ? .updatesFrequently : [])
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Viền Outline On Brand: Washi 40% (Done › "Write in your journal").
    static let onBrandOutlineOpacity: Double = 0.4
    static let pressedScale: CGFloat = 0.98
    static let pressDuration: Double = 0.12
}

// MARK: - Style/size specs

extension ShoButton.Style {
    fileprivate var background: Color {
        switch self {
        case .primary: Color.sho.bgInverse
        case .accent: Color.sho.bgAccent
        case .secondary: Color.sho.bgSurface
        case .onBrand: Color.sho.bgApp
        case .outlineOnBrand: Color.clear
        }
    }

    fileprivate var foreground: Color {
        switch self {
        case .primary: Color.sho.textOnBrand
        case .accent: Color.sho.textOnAccent
        case .secondary: Color.sho.textPrimary
        case .onBrand: Color.sho.textBrand
        case .outlineOnBrand: Color.sho.textOnBrand
        }
    }

    fileprivate var border: Color? {
        switch self {
        case .secondary: Color.sho.borderStrong
        case .outlineOnBrand: Color.sho.borderOnBrand.opacity(Metrics.onBrandOutlineOpacity)
        case .primary, .accent, .onBrand: nil
        }
    }

    fileprivate var shadow: ShoShadow? {
        switch self {
        case .primary: .buttonPrimary
        case .accent: .buttonAccent
        case .secondary, .onBrand, .outlineOnBrand: nil
        }
    }
}

extension ShoButton.Size {
    var height: CGFloat {
        switch self {
        case .extraLarge: ShoSize.buttonExtraLarge
        case .large: ShoSize.buttonLarge
        case .largeCompact: ShoSize.buttonLargeCompact
        case .medium: ShoSize.buttonMedium
        case .small: ShoSize.buttonSmall
        case .extraSmall: ShoSize.buttonExtraSmall
        }
    }

    var iconSize: CGFloat {
        switch self {
        case .extraLarge, .large, .largeCompact: ShoSize.iconMedium
        case .medium, .small, .extraSmall: ShoSize.iconSmall
        }
    }

    /// Chỉ nút cỡ lớn (đáy màn hình) đổ bóng; nút trong thẻ (Medium/Small) phẳng theo thiết kế.
    var hasShadow: Bool {
        switch self {
        case .extraLarge, .large, .largeCompact: true
        case .medium, .small, .extraSmall: false
        }
    }

    fileprivate var textStyle: ShoTextStyle {
        switch self {
        case .extraLarge, .large: .uiButton
        case .largeCompact: .uiBody
        case .medium: .uiButtonMedium
        case .small, .extraSmall: .uiButtonSmall
        }
    }

    fileprivate var horizontalPadding: CGFloat {
        switch self {
        case .extraLarge, .large, .largeCompact: Spacing.xxl
        case .medium: Spacing.lg
        case .small: Spacing.md
        case .extraSmall: Spacing.mdMinus
        }
    }
}


#Preview {
    VStack(spacing: Spacing.md) {
        Button {} label: {
            HStack(spacing: Spacing.xs) {
                Text(verbatim: "あ").font(.sho.jpTitle)
                Text(verbatim: "Translate to Japanese")
            }
        }
        .buttonStyle(ShoButtonStyle(style: .accent, size: .large, fullWidth: true))
    }
    .padding(Spacing.xxl)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
