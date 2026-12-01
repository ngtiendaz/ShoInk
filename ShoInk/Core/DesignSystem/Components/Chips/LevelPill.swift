import SwiftUI

/// Figma: **Level Pill** — nút chọn cấp JLPT (N5…N1), cao 44, bo capsule, giãn đều theo hàng.
/// - `.onBrand` (Login, nền Ai): chưa chọn = viền Washi 35%, chữ Washi; đã chọn = nền Washi, chữ Ai.
/// - `.onLight` (nền Washi/Paper): chưa chọn = viền Line strong, chữ Sumi; đã chọn = nền Ai, chữ Washi.
///
///     HStack(spacing: Spacing.xs) {
///         ForEach(levels) { level in
///             LevelPill(level.title, isSelected: level == selected, appearance: .onBrand) { selected = level }
///         }
///     }
struct LevelPill: View {
    enum Appearance: CaseIterable {
        case onBrand, onLight
    }

    private let title: String
    private let isSelected: Bool
    private let appearance: Appearance
    private let action: () -> Void

    /// - Parameter title: tên cấp ("N5") — dữ liệu, không dịch.
    init(_ title: String, isSelected: Bool, appearance: Appearance = .onLight, action: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.appearance = appearance
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(verbatim: title)
                .shoTextStyle(isSelected ? .uiBodyStrong : .uiBody)
                .foregroundStyle(foreground)
                .lineLimit(1)
                .padding(.horizontal, Spacing.xs)
                .frame(maxWidth: .infinity, minHeight: ShoSize.touchMin)
                .background(Capsule().fill(background))
                .overlay(Capsule().strokeBorder(border, lineWidth: Metrics.borderWidth))
                .contentShape(Capsule())
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var foreground: Color {
        switch (appearance, isSelected) {
        case (.onBrand, true): Color.sho.textBrand
        case (.onBrand, false): Color.sho.textOnBrand
        case (.onLight, true): Color.sho.textOnBrand
        case (.onLight, false): Color.sho.textPrimary
        }
    }

    private var background: Color {
        switch (appearance, isSelected) {
        case (.onBrand, true): Color.sho.bgApp
        case (.onLight, true): Color.sho.bgBrand
        case (.onBrand, false): Color.clear
        case (.onLight, false): Color.sho.bgSurface
        }
    }

    private var border: Color {
        switch (appearance, isSelected) {
        case (.onBrand, true): Color.sho.borderOnBrand
        case (.onBrand, false): Color.sho.borderOnBrand.opacity(Metrics.onBrandIdleBorderOpacity)
        case (.onLight, true): Color.sho.borderBrand
        case (.onLight, false): Color.sho.borderSubtle
        }
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Login: viền pill chưa chọn = Washi 35%.
    static let onBrandIdleBorderOpacity: Double = 0.35
}

#Preview {
    @Previewable @State var selected = "N4"
    let levels = ["N5", "N4", "N3", "N2", "N1"]

    VStack(spacing: Spacing.xxl) {
        HStack(spacing: Spacing.xs) {
            ForEach(levels, id: \.self) { level in
                LevelPill(level, isSelected: level == selected, appearance: .onBrand) { selected = level }
            }
        }
        .padding(Spacing.xxl)
        .background(Color.sho.bgBrand)

        HStack(spacing: Spacing.xs) {
            ForEach(levels, id: \.self) { level in
                LevelPill(level, isSelected: level == selected, appearance: .onLight) { selected = level }
            }
        }
        .padding(.horizontal, Spacing.screen)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
