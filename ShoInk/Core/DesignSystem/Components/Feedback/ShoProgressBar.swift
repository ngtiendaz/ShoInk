import SwiftUI

/// Thanh tiến độ mảnh (Figma: Progress Bar) — track capsule cao 6, fill theo `value` 0…1.
/// - `.onLight`: track Line strong, fill Ai (Review "4 / 12").
/// - `.onBrand`: track Washi 18%, fill Kin (trên header Ai).
struct ShoProgressBar: View {
    enum Style: CaseIterable, Sendable {
        case onLight
        case onBrand
    }

    var value: Double
    var style: Style
    var label: LocalizedStringResource

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Nhãn mặc định cho VoiceOver khi caller không truyền.
    static let defaultLabel = LocalizedStringResource("Progress", comment: "Progress bar VoiceOver label (default)")

    /// - Parameter label: nhãn VoiceOver (vd. "Review progress").
    init(value: Double, style: Style = .onLight, label: LocalizedStringResource = ShoProgressBar.defaultLabel) {
        self.value = value
        self.style = style
        self.label = label
    }

    private var clamped: Double { min(max(value, 0), 1) }

    private var trackColor: Color {
        switch style {
        case .onLight: Color.sho.bgInactive
        case .onBrand: Color.sho.textOnBrand.opacity(Metrics.onBrandTrackOpacity)
        }
    }

    private var fillColor: Color {
        switch style {
        case .onLight: Color.sho.bgBrand
        case .onBrand: Color.sho.textGold
        }
    }

    var body: some View {
        Capsule()
            .fill(trackColor)
            .frame(height: Metrics.height)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(fillColor)
                        .frame(width: proxy.size.width * clamped)
                }
            }
            .clipShape(Capsule())
            .animation(reduceMotion ? nil : .easeInOut(duration: Metrics.animationDuration), value: clamped)
            .accessibilityElement()
            .accessibilityLabel(Text(label))
            .accessibilityValue(Text(clamped, format: .percent.precision(.fractionLength(0))))
    }

    private enum Metrics {
        /// Figma: Progress Bar cao 6.
        static let height: CGFloat = 6
        /// Track trên nền Ai = Washi 18% (Today header).
        static let onBrandTrackOpacity: Double = 0.18
        static let animationDuration: Double = 0.3
    }
}

#Preview {
    VStack(spacing: Spacing.xxl) {
        ShoProgressBar(value: 0.33)
        ShoProgressBar(value: 0.75)
        ShoProgressBar(value: 0.5, style: .onBrand)
            .padding(Spacing.md)
            .background(Color.sho.bgBrand, in: RoundedRectangle(cornerRadius: Radius.sm))
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
