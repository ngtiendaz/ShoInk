import SwiftUI

/// Hoạ tiết shippo 七宝 (Figma: Shippo pattern) — tile 32×32, 5 vòng tròn r=16 (4 góc + tâm), nét 0.8.
/// Chỉ vẽ hoạ tiết (nền trong suốt); đặt trên `Color.sho.bgApp` (light) hoặc `Color.sho.bgBrand` (dark).
/// Trang trí → ẩn khỏi VoiceOver.
struct ShippoBackground: View {
    enum Tone: CaseIterable, Sendable {
        /// Ai 7% trên nền Washi.
        case light
        /// Washi 7% trên nền Ai.
        case dark
    }

    var tone: Tone = .light

    init(_ tone: Tone = .light) {
        self.tone = tone
    }

    private var strokeColor: Color {
        switch tone {
        case .light: Color.sho.motifPatternLight.opacity(ShoOpacity.pattern)
        case .dark: Color.sho.motifPatternDark.opacity(ShoOpacity.pattern)
        }
    }

    var body: some View {
        Canvas(rendersAsynchronously: true) { context, size in
            context.stroke(
                Self.pattern(in: CGRect(origin: .zero, size: size)),
                with: .color(strokeColor),
                lineWidth: Metrics.lineWidth
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Mỗi tâm vòng tròn chỉ vẽ 1 lần: lưới góc (32i, 32j) + lưới tâm (32i+16, 32j+16).
    private static func pattern(in rect: CGRect) -> Path {
        let tile = Metrics.tile
        let radius = Metrics.radius
        let columns = Int((rect.width / tile).rounded(.up))
        let rows = Int((rect.height / tile).rounded(.up))
        var path = Path()
        for row in 0...rows {
            for column in 0...columns {
                let corner = CGPoint(x: CGFloat(column) * tile, y: CGFloat(row) * tile)
                path.addEllipse(in: CGRect(x: corner.x - radius, y: corner.y - radius, width: radius * 2, height: radius * 2))
                guard row < rows, column < columns else { continue }
                let center = CGPoint(x: corner.x + tile / 2, y: corner.y + tile / 2)
                path.addEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
            }
        }
        return path
    }

    private enum Metrics {
        /// Kích thước 1 ô lặp (Figma: tile 32).
        static let tile: CGFloat = 32
        /// Bán kính vòng tròn = nửa ô.
        static let radius: CGFloat = 16
        static let lineWidth: CGFloat = 0.8
    }
}

#Preview {
    VStack(spacing: 0) {
        ZStack {
            Color.sho.bgApp
            ShippoBackground(.light)
        }
        ZStack {
            Color.sho.bgBrand
            ShippoBackground(.dark)
        }
    }
    .ignoresSafeArea()
}
