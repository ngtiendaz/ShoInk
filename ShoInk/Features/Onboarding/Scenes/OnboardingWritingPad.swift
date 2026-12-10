import SwiftUI

/// Ô viết minh hoạ của cảnh 3 (dùng trong `OnboardingWritingScene`) · Viết đúng thứ tự nét — trên ô 田字格, đầu ngón tay đi theo từng nét của chữ 木, mực hiện theo
/// đầu ngón, số thứ tự nét hiện ở điểm bắt đầu. Lặp liên tục khi màn đang hiện (vòng ~5 s, mờ dần rồi vẽ lại).
/// Tính theo thời gian (`TimelineView`) để ngón tay bám đúng đường cong. Reduce Motion: chữ đủ nét, có số.
struct OnboardingWritingPad: View {
    let isActive: Bool
    let padSize: CGFloat

    init(isActive: Bool, padSize: CGFloat = Metrics.padSize) {
        self.isActive = isActive
        self.padSize = padSize
    }

    @State private var startDate = Date.now
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 木 — 4 nét (KanjiVG, hệ 109).
    private static let strokes = [
        "M16,38 L93,38", "M54,12 L54,98", "M53,40 C44,58 30,74 14,84", "M56,40 C66,58 80,72 95,82",
    ].map(StrokePath.init)

    private static var cycle: Double {
        Double(strokes.count) * (Metrics.strokeDuration + Metrics.strokePause) + Metrics.hold
    }

    var body: some View {
        TimelineView(.animation(paused: !isActive || reduceMotion)) { context in
            let time =
                reduceMotion || !isActive
                ? Self.cycle - Metrics.fadeOut - 0.01
                : context.date.timeIntervalSince(startDate).truncatingRemainder(dividingBy: Self.cycle)
            pad(at: time)
        }
        .frame(width: padSize, height: padSize)
        .onChange(of: isActive, initial: true) { _, active in
            if active { startDate = .now }
        }
    }

    private func pad(at time: Double) -> some View {
        GeometryReader { geometry in
            let inset = geometry.size.width * Metrics.insetRatio
            let rect = CGRect(origin: .zero, size: geometry.size).insetBy(dx: inset, dy: inset)
            let inkWidth = geometry.size.width * Metrics.inkWidth
            ZStack {
                RoundedRectangle(cornerRadius: Radius.pad)
                    .fill(Color.sho.bgSurface)
                    .shoShadow(.raised)
                WritingGuides()
                    .stroke(Color.sho.borderSubtle, style: StrokeStyle(lineWidth: 1, dash: Metrics.guideDash))
                    .padding(inset)
                ZStack {
                    ForEach(Self.strokes.indices, id: \.self) { index in
                        let progress = progress(of: index, at: time)
                        StrokeShape(Self.strokes[index])
                            .trim(from: 0, to: progress)
                            .stroke(Color.sho.textPrimary, style: .shoInk(width: inkWidth))
                            .padding(inset)
                        if progress > 0, let start = Self.strokes[index].startPoint {
                            strokeNumber(index + 1)
                                .position(start.applying(StrokePath.transform(to: rect)))
                                .offset(x: -Metrics.numberOffset, y: -Metrics.numberOffset)
                        }
                    }
                }
                .opacity(inkOpacity(at: time))
                if let tip = fingerTip(at: time, in: rect) {
                    finger.position(tip)
                }
            }
        }
    }

    private func strokeNumber(_ number: Int) -> some View {
        Text(verbatim: "\(number)")
            .shoTextStyle(.uiCaptionBold)
            .foregroundStyle(Color.sho.textAccent)
    }

    /// Đầu ngón tay: chấm Ai đặc + quầng mờ.
    private var finger: some View {
        ZStack {
            Circle()
                .fill(Color.sho.bgBrand.opacity(Metrics.haloOpacity))
                .frame(width: Metrics.haloSize, height: Metrics.haloSize)
            Circle()
                .fill(Color.sho.bgBrand)
                .frame(width: Metrics.fingerSize, height: Metrics.fingerSize)
                .overlay(Circle().strokeBorder(Color.sho.bgSurface, lineWidth: Metrics.fingerRing))
        }
    }

    // MARK: Thời gian → trạng thái

    private func progress(of index: Int, at time: Double) -> CGFloat {
        let start = Double(index) * (Metrics.strokeDuration + Metrics.strokePause)
        let raw = (time - start) / Metrics.strokeDuration
        let clamped = min(max(raw, 0), 1)
        // easeInOut cho nét có đà như bút thật.
        return CGFloat(clamped * clamped * (3 - 2 * clamped))
    }

    private func inkOpacity(at time: Double) -> Double {
        let fadeStart = Self.cycle - Metrics.fadeOut
        guard time > fadeStart else { return 1 }
        return max(0, (Self.cycle - time) / Metrics.fadeOut)
    }

    private func fingerTip(at time: Double, in rect: CGRect) -> CGPoint? {
        guard isActive, !reduceMotion else { return nil }
        for index in Self.strokes.indices {
            let progress = progress(of: index, at: time)
            guard progress > 0, progress < 1 else { continue }
            let points = Self.strokes[index].sampledPoints(count: Metrics.samples, in: rect)
            guard points.count > 1 else { return nil }
            let position = Double(progress) * Double(points.count - 1)
            let lower = Int(position)
            let upper = min(lower + 1, points.count - 1)
            let fraction = CGFloat(position - Double(lower))
            let a = points[lower]
            let b = points[upper]
            return CGPoint(x: a.x + (b.x - a.x) * fraction, y: a.y + (b.y - a.y) * fraction)
        }
        return nil
    }

    enum Metrics {
        static let padSize: CGFloat = 260
        /// Lề trong ô viết theo tỉ lệ cạnh (22 / 260).
        static let insetRatio: CGFloat = 22.0 / 260.0
        static let inkWidth: CGFloat = 0.055
        static let guideDash: [CGFloat] = [5, 5]
        static let strokeDuration: Double = 0.75
        static let strokePause: Double = 0.25
        static let hold: Double = 1.6
        static let fadeOut: Double = 0.4
        static let samples = 48
        static let numberOffset: CGFloat = 10
        static let haloSize: CGFloat = 40
        static let haloOpacity: Double = 0.16
        static let fingerSize: CGFloat = 16
        static let fingerRing: CGFloat = 2
    }
}

#Preview {
    OnboardingStage { OnboardingWritingPad(isActive: true) }
        .shoScreenBackground()
}
