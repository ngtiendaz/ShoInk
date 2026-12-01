import SwiftUI

/// Gia huy tròn 家紋 (Figma: Kamon Emblem) — viền Kin, chữ Shippori Mincho ExtraBold màu Washi ở giữa.
/// Dùng trên nền Ai: avatar ở Me (`.small`), logo Sign in (`.large`, `filled`).
/// Trang trí → ẩn khỏi VoiceOver.
struct KamonEmblem: View {
    enum Size: CaseIterable, Sendable {
        /// 52 — 1 vòng 1.5 (avatar Me).
        case small
        /// 120 — 2 vòng (header Design System).
        case medium
        /// 196 — 2 vòng (Sign in).
        case large
    }

    var glyph: String
    var size: Size
    /// Tô nền Ai bên trong (Sign in đặt emblem đè lên mặt trời).
    var filled: Bool

    init(_ glyph: String, size: Size = .small, filled: Bool = false) {
        self.glyph = glyph
        self.size = size
        self.filled = filled
    }

    private var spec: Metrics.Spec {
        switch size {
        case .small: Metrics.small
        case .medium: Metrics.medium
        case .large: Metrics.large
        }
    }

    var body: some View {
        let spec = spec
        ZStack {
            if filled {
                Circle().fill(Color.sho.bgBrand)
            }
            Circle()
                .strokeBorder(Color.sho.borderGold, lineWidth: spec.outerLine)
            if let innerInset = spec.innerInset {
                Circle()
                    .strokeBorder(Color.sho.borderGold, lineWidth: Metrics.innerLine)
                    .padding(innerInset)
            }
            Text(verbatim: glyph)
                .font(.sho.mincho(size: spec.glyphSize))
                .foregroundStyle(Color.sho.textOnBrand)
        }
        .frame(width: spec.diameter, height: spec.diameter)
        .accessibilityHidden(true)
    }

    private enum Metrics {
        struct Spec {
            let diameter: CGFloat
            let outerLine: CGFloat
            /// Khoảng cách vòng trong tới mép ngoài; `nil` = không có vòng trong.
            let innerInset: CGFloat?
            let glyphSize: CGFloat
        }

        // Kích thước lấy từ Me.dc.html / DesignSystem.dc.html / Login.dc.html.
        static let small = Spec(diameter: 52, outerLine: 1.5, innerInset: nil, glyphSize: 24)
        static let medium = Spec(diameter: 120, outerLine: 2, innerInset: 7, glyphSize: 64)
        static let large = Spec(diameter: 196, outerLine: 2, innerInset: 10, glyphSize: 112)
        static let innerLine: CGFloat = 1
    }
}

#Preview {
    HStack(spacing: Spacing.xxl) {
        KamonEmblem("書", size: .small)
        KamonEmblem("書", size: .medium)
        KamonEmblem("書", size: .large, filled: true)
    }
    .padding(Spacing.xxl)
    .shoScreenBackground(.dark)
}
