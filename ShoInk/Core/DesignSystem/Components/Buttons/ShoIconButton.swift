import SwiftUI

/// Figma: **Icon Button** — Surface 44 (top bar), Ghost 48 (tool pill), Accent 64 (Next),
/// Brand 34 (nhỏ, nền Ai). Bắt buộc có nhãn VoiceOver. Vùng chạm luôn ≥ 44.
///
///     ShoIconButton(.back, accessibilityLabel: "Back") { dismiss() }
///     ShoIconButton(.next, variant: .accent, accessibilityLabel: "Next") { ... }
struct ShoIconButton: View {
    enum Variant: CaseIterable {
        case surface, ghost, accent, brand
    }

    private let icon: ShoIcon
    private let variant: Variant
    private let accessibilityLabel: LocalizedStringKey
    private let filled: Bool
    private let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    /// - Parameter filled: dùng bản SF Symbol đặc (vd. bookmark đã lưu).
    init(
        _ icon: ShoIcon,
        variant: Variant = .surface,
        accessibilityLabel: LocalizedStringKey,
        filled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.variant = variant
        self.accessibilityLabel = accessibilityLabel
        self.filled = filled
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ShoIconView(icon, size: variant.iconSize, filled: filled)
                .foregroundStyle(variant.foreground)
                .frame(width: variant.diameter, height: variant.diameter)
                .background(Circle().fill(variant.background))
                .overlay {
                    if variant == .surface {
                        Circle().strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth)
                    }
                }
                .shoShadow(optional: isEnabled ? variant.shadow : nil)
                .frame(minWidth: ShoSize.touchMin, minHeight: ShoSize.touchMin)
                .contentShape(Rectangle())
                .opacity(isEnabled ? 1 : ShoOpacity.disabled)
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityLabel(Text(accessibilityLabel))
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Ghost (trong Tool Pill của Write/Phrase).
    static let ghostDiameter: CGFloat = 48
    /// Brand — nút tròn nhỏ nền Ai.
    static let brandDiameter: CGFloat = 34
}

extension ShoIconButton.Variant {
    fileprivate var diameter: CGFloat {
        switch self {
        case .surface: ShoSize.touchMin
        case .ghost: Metrics.ghostDiameter
        case .accent: ShoSize.buttonXL
        case .brand: Metrics.brandDiameter
        }
    }

    fileprivate var iconSize: CGFloat {
        switch self {
        case .surface: ShoSize.iconMedium
        case .ghost, .accent: ShoSize.iconLarge
        case .brand: ShoSize.iconSmall
        }
    }

    fileprivate var background: Color {
        switch self {
        case .surface: Color.sho.bgSurface
        case .ghost: Color.clear
        case .accent: Color.sho.bgAccent
        case .brand: Color.sho.bgBrand
        }
    }

    fileprivate var foreground: Color {
        switch self {
        case .surface, .ghost: Color.sho.iconPrimary
        case .accent: Color.sho.textOnAccent
        case .brand: Color.sho.iconOnBrand
        }
    }

    fileprivate var shadow: ShoShadow? {
        switch self {
        case .accent: .buttonAccent
        case .surface, .ghost, .brand: nil
        }
    }
}

#Preview {
    VStack(spacing: Spacing.xxl) {
        HStack(spacing: Spacing.md) {
            ShoIconButton(.back, variant: .surface, accessibilityLabel: "Back") {}
            ShoIconButton(.save, variant: .surface, accessibilityLabel: "Save", filled: true) {}
            ShoIconButton(.undo, variant: .ghost, accessibilityLabel: "Undo stroke") {}
            ShoIconButton(.next, variant: .accent, accessibilityLabel: "Next") {}
            ShoIconButton(.listen, variant: .brand, accessibilityLabel: "Listen") {}
        }
        HStack(spacing: Spacing.md) {
            ForEach(ShoIconButton.Variant.allCases, id: \.self) { variant in
                ShoIconButton(.close, variant: variant, accessibilityLabel: "Close") {}
                    .disabled(true)
            }
        }
    }
    .padding(Spacing.xxl)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
