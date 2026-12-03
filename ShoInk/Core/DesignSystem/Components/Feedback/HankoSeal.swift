import SwiftUI

/// Con dấu hanko 判子 (Figma: Hanko Seal) — viền vuông bo ~22%, xoay −8°, chữ Shippori Mincho ExtraBold.
/// - Variant: `.shu` (Shu trên nền sáng) · `.onBrand` (Shu light trên Ai) · `.onSun` (Washi trên mặt trời Shu).
/// - Size: `.extraSmall` 26 · `.small` 30 · `.medium` 40 · `.large` 112 (viền 3).
/// Mặc định là trang trí (ẩn VoiceOver); truyền `accessibilityLabel` khi con dấu mang nghĩa (vd. "Copied by hand").
struct HankoSeal: View {
    enum Variant: CaseIterable, Sendable {
        case shu
        case onBrand
        case onSun
    }

    enum Size: CaseIterable, Sendable {
        case extraSmall
        case small
        case medium
        case large
    }

    var glyph: String
    var variant: Variant
    var size: Size
    var animatesIn: Bool
    var accessibilityLabel: LocalizedStringKey?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isStamped: Bool

    /// - Parameter animatesIn: hiệu ứng "đóng dấu" khi xuất hiện (phóng to → ấn xuống). Reduce Motion: chỉ mờ dần.
    init(
        _ glyph: String,
        variant: Variant = .shu,
        size: Size = .medium,
        animatesIn: Bool = false,
        accessibilityLabel: LocalizedStringKey? = nil
    ) {
        self.glyph = glyph
        self.variant = variant
        self.size = size
        self.animatesIn = animatesIn
        self.accessibilityLabel = accessibilityLabel
        _isStamped = State(initialValue: !animatesIn)
    }

    private var color: Color {
        switch variant {
        case .shu: Color.sho.textAccent
        case .onBrand: Color.sho.motifSunOnBrand
        case .onSun: Color.sho.textOnBrand
        }
    }

    private var spec: Metrics.Spec {
        switch size {
        case .extraSmall: Metrics.extraSmall
        case .small: Metrics.small
        case .medium: Metrics.medium
        case .large: Metrics.large
        }
    }

    var body: some View {
        let spec = spec
        let shape = RoundedRectangle(cornerRadius: spec.side * Metrics.cornerRatio, style: .continuous)
        Text(verbatim: glyph)
            .font(.sho.mincho(size: spec.glyphSize))
            .foregroundStyle(color)
            .frame(width: spec.side, height: spec.side)
            .overlay { shape.strokeBorder(color, lineWidth: spec.border) }
            .rotationEffect(Metrics.rotation)
            .scaleEffect(isStamped || reduceMotion ? 1 : Metrics.stampStartScale)
            .opacity(isStamped ? 1 : 0)
            .onAppear {
                guard !isStamped else { return }
                withAnimation(reduceMotion ? .easeIn(duration: Metrics.fadeDuration) : Metrics.stampAnimation) {
                    isStamped = true
                }
            }
            .modifier(SealAccessibility(label: accessibilityLabel))
    }

    private enum Metrics {
        struct Spec {
            let side: CGFloat
            let border: CGFloat
            let glyphSize: CGFloat
        }

        // DesignSystem.dc.html (40/18), Phrase.dc.html (30/13), Done.dc.html (112/72, viền 3),
        // Journal.dc.html thẻ nhật ký (26/12).
        static let extraSmall = Spec(side: 26, border: 1.5, glyphSize: 12)
        static let small = Spec(side: 30, border: 1.5, glyphSize: 13)
        static let medium = Spec(side: 40, border: 1.5, glyphSize: 18)
        static let large = Spec(side: 112, border: 3, glyphSize: 72)
        /// Bo góc ~22% cạnh.
        static let cornerRatio: CGFloat = 0.22
        static let rotation = Angle.degrees(-8)
        static let stampStartScale: CGFloat = 1.6
        static let stampAnimation = Animation.spring(response: 0.35, dampingFraction: 0.55)
        static let fadeDuration: Double = 0.25
    }
}

private struct SealAccessibility: ViewModifier {
    let label: LocalizedStringKey?

    func body(content: Content) -> some View {
        if let label {
            content
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(label))
        } else {
            content.accessibilityHidden(true)
        }
    }
}

#Preview {
    VStack(spacing: Spacing.xxl) {
        HStack(spacing: Spacing.xl) {
            ForEach(HankoSeal.Size.allCases, id: \.self) { size in
                HankoSeal("完", variant: .shu, size: size)
            }
        }
        .padding(Spacing.md)
        .background(Color.sho.bgSurface, in: RoundedRectangle(cornerRadius: Radius.lg))

        HStack(spacing: Spacing.xl) {
            ForEach(HankoSeal.Size.allCases, id: \.self) { size in
                HankoSeal("句", variant: .onBrand, size: size)
            }
        }
        .padding(Spacing.md)
        .background(Color.sho.bgBrand, in: RoundedRectangle(cornerRadius: Radius.lg))

        ZStack {
            SunMotif(.onBrand, diameter: 220)
            HankoSeal("完", variant: .onSun, size: .large, animatesIn: true)
        }
        HankoSeal("書", size: .small, accessibilityLabel: "Copied by hand")
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
