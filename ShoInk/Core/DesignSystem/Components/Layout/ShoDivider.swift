import SwiftUI

/// Đường chia 1pt (hairline) — giữa các dòng trong thẻ (Settings rows, Word of the day, Review).
/// - `.standard`: màu Divider `#EDE7DB` trên Paper/Washi.
/// - `.strong`: màu Line `#E8E1D3` (viền thẻ) khi cần rõ hơn.
/// - `.onBrand`: Washi 14% trên nền Ai.
///
///     ShoDivider()
///     ShoDivider(leadingInset: Spacing.xxxl + Spacing.sm)   // thụt theo icon của dòng
///     ShoDivider(axis: .vertical).frame(height: 24)
struct ShoDivider: View {
    enum Tone: CaseIterable, Sendable {
        case standard, strong, onBrand
    }

    private let axis: Axis
    private let tone: Tone
    private let leadingInset: CGFloat

    init(axis: Axis = .horizontal, tone: Tone = .standard, leadingInset: CGFloat = 0) {
        self.axis = axis
        self.tone = tone
        self.leadingInset = leadingInset
    }

    private var color: Color {
        switch tone {
        case .standard: Color.sho.borderDivider
        case .strong: Color.sho.borderDefault
        case .onBrand: Color.sho.borderOnBrand.opacity(Metrics.onBrandOpacity)
        }
    }

    var body: some View {
        Group {
            switch axis {
            case .horizontal:
                Rectangle()
                    .fill(color)
                    .frame(maxWidth: .infinity)
                    .frame(height: ShoBorder.hairline)
                    .padding(.leading, leadingInset)
            case .vertical:
                Rectangle()
                    .fill(color)
                    .frame(maxHeight: .infinity)
                    .frame(width: ShoBorder.hairline)
                    .padding(.top, leadingInset)
            }
        }
        .accessibilityHidden(true)
    }

    private enum Metrics {
        /// Washi 14% trên Ai (giống viền Stat Card `.onBrand`).
        static let onBrandOpacity: Double = 0.14
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        ShoDivider()
        ShoDivider(tone: .strong, leadingInset: Spacing.xxxl)
        HStack(spacing: Spacing.md) {
            Text(verbatim: "A")
            ShoDivider(axis: .vertical).frame(height: Spacing.xxl)
            Text(verbatim: "B")
        }
        ShoDivider(tone: .onBrand)
            .padding(Spacing.md)
            .background(Color.sho.bgBrand)
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
