import SwiftUI

/// Figma: **Stat Card** — số lớn (Shippori Mincho) + đơn vị tuỳ chọn + nhãn nhỏ.
/// - `.surface`: nền Paper + viền (Notebook "312 characters").
/// - `.brand`: nền Ai, chữ Washi (Notebook ô đầu "128 words").
/// - `.onBrand`: đặt trên nền Ai — nền Washi 8%, viền Washi 14% (Done "14 min · time today").
///
///     StatCard(value: 14.formatted(), unit: "min", label: "time today", style: .onBrand)
struct StatCard: View {
    enum Style: CaseIterable {
        case surface, brand, onBrand
    }

    private let value: String
    private let unit: LocalizedStringKey?
    private let label: LocalizedStringKey
    private let style: Style

    /// - Parameter value: số đã định dạng sẵn bằng `FormatStyle` (vd. `0.91.formatted(.percent)`).
    init(value: String, unit: LocalizedStringKey? = nil, label: LocalizedStringKey, style: Style = .surface) {
        self.value = value
        self.unit = unit
        self.label = label
        self.style = style
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xxs) {
                Text(verbatim: value)
                    .font(.sho.jpPhrase)
                    .foregroundStyle(style.valueColor)
                if let unit {
                    Text(unit)
                        .shoTextStyle(.uiBodyStrong)
                        .foregroundStyle(style.valueColor)
                }
            }
            Text(label)
                .shoTextStyle(.uiCaption)
                .foregroundStyle(style.labelColor)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .background(shape.fill(style.background))
        .overlay {
            if let border = style.border {
                shape.strokeBorder(border, lineWidth: Metrics.borderWidth)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private enum Metrics {
    static let borderWidth: CGFloat = 1
    /// Done: nền thẻ = Washi 8%, viền = Washi 14% trên nền Ai.
    static let onBrandFillOpacity: Double = 0.08
    static let onBrandBorderOpacity: Double = 0.14
}

extension StatCard.Style {
    fileprivate var background: Color {
        switch self {
        case .surface: Color.sho.bgSurface
        case .brand: Color.sho.bgBrand
        case .onBrand: Color.sho.textOnBrand.opacity(Metrics.onBrandFillOpacity)
        }
    }

    fileprivate var border: Color? {
        switch self {
        case .surface: Color.sho.borderDefault
        case .brand: nil
        case .onBrand: Color.sho.borderOnBrand.opacity(Metrics.onBrandBorderOpacity)
        }
    }

    fileprivate var valueColor: Color {
        switch self {
        case .surface: Color.sho.textPrimary
        case .brand, .onBrand: Color.sho.textOnBrand
        }
    }

    fileprivate var labelColor: Color {
        switch self {
        case .surface: Color.sho.textSecondary
        case .brand, .onBrand: Color.sho.textOnBrandSecondary
        }
    }
}

#Preview {
    VStack(spacing: Spacing.xxl) {
        HStack(spacing: Spacing.xs) {
            StatCard(value: "128", label: "words", style: .brand)
            StatCard(value: "312", label: "characters")
            StatCard(value: "23", label: "phrases")
        }
        .padding(.horizontal, Spacing.screen)

        Grid(horizontalSpacing: Spacing.xs, verticalSpacing: Spacing.xs) {
            GridRow {
                StatCard(value: "14", unit: "min", label: "time today", style: .onBrand)
                StatCard(value: "10", label: "characters written", style: .onBrand)
            }
            GridRow {
                StatCard(value: "12", label: "words reviewed", style: .onBrand)
                StatCard(value: "91%", label: "stroke accuracy", style: .onBrand)
            }
        }
        .padding(Spacing.xxl)
        .background(Color.sho.bgBrand)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
