import SwiftUI

/// Mô-típ mặt trời (Figma: Rising sun motif) — hình tròn lấp ló ở góc header/thẻ.
/// - `.onLight`: Sun tint trên nền Washi/Paper.
/// - `.onBrand`: Shu trên nền Ai.
/// Thường dùng qua `.sunMotif(...)`; nhớ `.clipShape` container để mặt trời bị cắt ở mép.
struct SunMotif: View {
    enum Tone: CaseIterable, Sendable {
        case onLight
        case onBrand
    }

    var tone: Tone
    var diameter: CGFloat

    init(_ tone: Tone, diameter: CGFloat) {
        self.tone = tone
        self.diameter = diameter
    }

    private var color: Color {
        switch tone {
        case .onLight: Color.sho.bgSunTint
        case .onBrand: Color.sho.motifSun
        }
    }

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: diameter, height: diameter)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

extension View {
    /// Đặt mặt trời phía sau nội dung, neo theo `alignment`. `insets` âm = tràn ra ngoài mép
    /// (theo leading/trailing nên tự lật khi RTL). Container nên `.clipShape(...)`.
    ///
    /// Ví dụ header Today: `.sunMotif(.onBrand, diameter: 132, alignment: .topTrailing,
    /// insets: EdgeInsets(top: 34, leading: 0, bottom: 0, trailing: -36))`.
    func sunMotif(
        _ tone: SunMotif.Tone,
        diameter: CGFloat,
        alignment: Alignment = .topTrailing,
        insets: EdgeInsets = EdgeInsets()
    ) -> some View {
        background(alignment: alignment) {
            SunMotif(tone, diameter: diameter)
                .padding(insets)
        }
    }
}

#Preview {
    VStack(spacing: Spacing.sm) {
        // Thẻ trên Ai (Me profile, Phrase).
        Color.sho.bgBrand
            .frame(height: 96)
            .sunMotif(.onBrand, diameter: 100, insets: EdgeInsets(top: -30, leading: 0, bottom: 0, trailing: -30))
            .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
        // Thẻ sáng (Review).
        Color.sho.bgSurface
            .frame(height: 96)
            .sunMotif(.onLight, diameter: 110, insets: EdgeInsets(top: -34, leading: 0, bottom: 0, trailing: -34))
            .clipShape(RoundedRectangle(cornerRadius: Radius.pad))
        // Giữa trên (Word).
        Color.sho.bgApp
            .frame(height: 200)
            .sunMotif(.onLight, diameter: 150, alignment: .top, insets: EdgeInsets(top: 24, leading: 0, bottom: 0, trailing: 0))
            .clipped()
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
