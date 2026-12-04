import SwiftUI

/// Cảnh 1 · Welcome — mặt trời Shu mọc lên, nét bút vẽ chữ 日 theo thứ tự nét, con dấu 書 đóng xuống.
/// Chạy một lần mỗi khi màn hiện ra. Reduce Motion: hiện ngay trạng thái cuối.
struct OnboardingWelcomeScene: View {
    let isActive: Bool

    @State private var sunRisen = false
    @State private var showsGlyph = false
    @State private var isDrawing = false
    @State private var showsSeal = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 日 — "ngày": mỗi ngày một chữ.
    private static let strokes = ["M30,18 L30,92", "M30,18 L80,18 L80,92", "M30,55 L80,55", "M30,90 L80,90"]

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.sho.motifSun)
                .frame(width: Metrics.sunDiameter, height: Metrics.sunDiameter)
                .offset(x: Metrics.sunOffsetX, y: sunRisen ? Metrics.sunRisenY : Metrics.sunStartY)
                .opacity(sunRisen ? 1 : 0)
            StrokeAnimationView(
                strokes: Self.strokes, isPlaying: $isDrawing, strokeDuration: Metrics.strokeDuration,
                pauseBetweenStrokes: Metrics.strokePause, inkColor: Color.sho.textPrimary,
                activeColor: Color.sho.textPrimary
            )
            .frame(width: Metrics.glyphSize, height: Metrics.glyphSize)
            .opacity(showsGlyph ? 1 : 0)
            if showsSeal {
                HankoSeal("書", variant: .shu, size: .medium, animatesIn: true)
                    .offset(x: Metrics.sealOffset.width, y: Metrics.sealOffset.height)
            }
        }
        .task(id: isActive) { await play() }
    }

    private func play() async {
        guard isActive else {
            reset()
            return
        }
        guard !reduceMotion else {
            sunRisen = true
            showsGlyph = true
            showsSeal = true
            return
        }
        reset()
        withAnimation(.easeOut(duration: Metrics.sunDuration)) { sunRisen = true }
        guard await OnboardingTiming.wait(Metrics.drawDelay) else { return }
        // Bật vẽ trước (nét về 0) rồi mới hiện chữ, tránh loé chữ đầy đủ một khung hình.
        isDrawing = true
        guard await OnboardingTiming.wait(Metrics.glyphRevealDelay) else { return }
        showsGlyph = true
        let drawing = Double(Self.strokes.count) * (Metrics.strokeDuration + Metrics.strokePause)
        guard await OnboardingTiming.wait(drawing) else { return }
        showsSeal = true
    }

    private func reset() {
        sunRisen = false
        showsGlyph = false
        isDrawing = false
        showsSeal = false
    }

    private enum Metrics {
        static let sunDiameter: CGFloat = 170
        static let sunOffsetX: CGFloat = 46
        static let sunStartY: CGFloat = 10
        static let sunRisenY: CGFloat = -44
        static let sunDuration: Double = 1.0
        static let glyphSize: CGFloat = 190
        static let drawDelay: Double = 0.5
        static let glyphRevealDelay: Double = 0.05
        static let strokeDuration: Double = 0.5
        static let strokePause: Double = 0.12
        static let sealOffset = CGSize(width: 96, height: 96)
    }
}

#Preview {
    OnboardingStage { OnboardingWelcomeScene(isActive: true) }
        .shoScreenBackground()
}
