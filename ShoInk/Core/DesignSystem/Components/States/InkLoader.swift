import SwiftUI

/// Figma/Motion: **InkLoader** — vòng ensō 円相 vẽ bằng một nét bút lông (cập nhật 2026-12-04 theo hình mẫu
/// của chủ dự án): nét **từ đậm tới mảnh** — đặt bút đậm, mép xơ ở góc dưới trái, quét theo chiều kim đồng hồ
/// lên trái và qua đỉnh vẫn đặc, sang phải mực cạn dần, nét tách thành nhiều sợi lông bút mảnh (kasure)
/// rồi tắt ở đáy, gần chỗ đặt bút.
/// Chuyển động: nét được "viết" ra theo hướng bút (0,9 s, đường cong ink) → giữ → mờ đi → lặp mỗi 1,6 s.
/// Màu Ai; trên nền Ai dùng Mist. Reduce Motion → 3 chấm mờ dần.
/// Hình nét tính sẵn một lần (`EnsoGeometry.unit`) và vẽ thành một lớp; mỗi khung hình chỉ đổi mặt nạ lộ nét.
/// Thường dùng qua `ShoLoadingView`; kéo để tải lại dùng `.shoRefreshable`.
struct InkLoader: View {
    enum Tone: CaseIterable, Sendable {
        case standard, onBrand
    }

    var diameter: CGFloat = Metrics.largeDiameter
    var tone: Tone = .standard

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if reduceMotion {
                InkDots(color: tone.color, dotSize: max(diameter / 9, Metrics.minDotSize))
            } else {
                EnsoInk(color: tone.color)
                    .frame(width: diameter, height: diameter)
                    .keyframeAnimator(initialValue: InkFrame(), repeating: true) { ink, frame in
                        ink
                            .mask { EnsoReveal(progress: frame.progress, diameter: diameter) }
                            .opacity(frame.opacity)
                    } keyframes: { _ in
                        // Một chu kỳ 1,6 s: viết 0,9 s → giữ → mờ 0,3 s → trống 0,15 s.
                        KeyframeTrack(\.progress) {
                            MoveKeyframe(0)
                            LinearKeyframe(1, duration: Metrics.drawDuration, timingCurve: Metrics.ink)
                            LinearKeyframe(1, duration: Metrics.cycle - Metrics.drawDuration)
                        }
                        KeyframeTrack(\.opacity) {
                            MoveKeyframe(1)
                            LinearKeyframe(1, duration: Metrics.fadeStart)
                            LinearKeyframe(0, duration: Metrics.fadeDuration, timingCurve: Metrics.ink)
                            LinearKeyframe(0, duration: Metrics.cycle - Metrics.fadeStart - Metrics.fadeDuration)
                        }
                    }
            }
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }
}

private struct InkFrame {
    var progress: CGFloat = 0
    var opacity: Double = 1
}

extension InkLoader.Tone {
    var color: Color {
        switch self {
        case .standard: Color.sho.textBrand
        case .onBrand: Color.sho.textOnBrandSecondary
        }
    }
}

/// Nét ensō bút lông, hiện tới `progress` (0…1) theo hướng viết. Dùng cho chỉ báo kéo để tải lại.
struct EnsoBrush: View {
    var progress: CGFloat
    var diameter: CGFloat
    var color: Color

    var body: some View {
        EnsoInk(color: color)
            .frame(width: diameter, height: diameter)
            .mask { EnsoReveal(progress: progress, diameter: diameter) }
    }
}

/// Nét mực hoàn chỉnh (lõi + các sợi lông bút), dựng thành một lớp ảnh để không vẽ lại mỗi khung.
private struct EnsoInk: View, Equatable {
    let color: Color

    var body: some View {
        UnitPathShape(path: EnsoGeometry.unit.ink)
            .fill(color)
            .drawingGroup()
    }
}

/// Mặt nạ lộ nét: đường tâm cắt tới `progress`, nét rộng hơn chỗ dày nhất.
private struct EnsoReveal: View {
    let progress: CGFloat
    let diameter: CGFloat

    var body: some View {
        UnitPathShape(path: EnsoGeometry.unit.centerline)
            .trim(from: 0, to: min(max(progress, 0), 1))
            .stroke(
                Color.black,
                style: StrokeStyle(
                    lineWidth: diameter * EnsoGeometry.maxWidthRatio * Metrics.maskWidthFactor,
                    lineCap: .round, lineJoin: .round))
            .opacity(progress > 0 ? 1 : 0)
    }
}

/// Path tính sẵn trong hộp 100×100, co giãn theo khung.
private struct UnitPathShape: Shape, Equatable {
    let path: Path

    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let scale = side / EnsoGeometry.unitSize
        let transform = CGAffineTransform(
            translationX: rect.midX - side / 2, y: rect.midY - side / 2
        ).scaledBy(x: scale, y: scale)
        return path.applying(transform)
    }
}

/// Hình học nét ensō trong hộp 100×100 — tính một lần (`unit`), ngẫu nhiên có hạt giống cố định nên lần nào
/// cũng ra một hình. Nét = một lõi đặc + ~44 sợi lông bút chạy song song đường tâm:
/// - Bề rộng nét 17% đường kính ở nửa đầu, thu dần còn ~10% ở cuối.
/// - Lõi đặc phủ đoạn đầu rồi tắt dần (khoảng 25–60% nét) → từ đó chỉ còn các sợi, lộ khe trắng (xơ mực).
/// - Mỗi sợi bắt đầu lệch nhau chút ít (mép đầu nét xơ), mảnh dần và tắt ở điểm riêng; sợi phía ngoài
///   vòng chạy dài hơn sợi phía trong — giống mực cạn ở mép trong trước.
/// t ∈ [0, 1] chạy từ chỗ đặt bút (dưới trái, 128°) theo chiều kim đồng hồ 348°.
struct EnsoGeometry {
    static let unitSize: CGFloat = 100
    /// Bề rộng nét lớn nhất = 17% đường kính (dùng cho mặt nạ lộ nét).
    static let maxWidthRatio: CGFloat = 0.17
    static let startAngle: Double = 128 * .pi / 180
    static let sweep: Double = 348 * .pi / 180
    static let sampleCount = 110
    static let bristleCount = 44

    static let unit = EnsoGeometry()

    /// Toàn bộ mực (lõi + sợi), tô một lần.
    let ink: Path
    let centerline: Path

    private init() {
        let center = Self.unitSize / 2
        let radius = Self.unitSize * 0.385
        let maxWidth = Self.unitSize * Self.maxWidthRatio
        let ts = (0...Self.sampleCount).map { Double($0) / Double(Self.sampleCount) }
        var random = SeededRandom(seed: 0x5E_1A_C0DE)

        func point(_ t: Double) -> CGPoint {
            let angle = Self.startAngle + t * Self.sweep
            // Bán kính lệch ±2% + hơi nở ra ở cuối nét — tròn kiểu tay người.
            let r = radius * (1 + 0.02 * sin(2 * angle + 0.4) + 0.025 * Self.smoothstep(0.6, 1, t))
            return CGPoint(x: center + r * cos(angle), y: center + r * sin(angle))
        }
        func normal(_ t: Double) -> CGVector {
            let a = point(max(t - 0.002, 0))
            let b = point(min(t + 0.002, 1))
            let length = max(hypot(b.x - a.x, b.y - a.y), .ulpOfOne)
            return CGVector(dx: (b.y - a.y) / length, dy: -(b.x - a.x) / length)
        }
        /// Bề rộng cả nét: đậm ở nửa đầu, thu dần còn 58%.
        func spread(_ t: Double) -> CGFloat {
            maxWidth * CGFloat(1 - 0.42 * Self.smoothstep(0.3, 1, t))
        }
        func offset(_ t: Double, _ amount: CGFloat) -> CGPoint {
            let p = point(t)
            let n = normal(t)
            return CGPoint(x: p.x + n.dx * amount, y: p.y + n.dy * amount)
        }
        /// Dải bám đường tâm: tâm lệch `side(t)`, bề dày `thickness(t)`, trong khoảng [from, to].
        func ribbon(
            into path: inout Path, from: Double, to: Double,
            side: (Double) -> CGFloat, thickness: (Double) -> CGFloat
        ) {
            let span = ts.filter { $0 >= from && $0 <= to }
            guard span.count > 1 else { return }
            path.move(to: offset(span[0], side(span[0]) + thickness(span[0]) / 2))
            for t in span.dropFirst() { path.addLine(to: offset(t, side(t) + thickness(t) / 2)) }
            for t in span.reversed() { path.addLine(to: offset(t, side(t) - thickness(t) / 2)) }
            path.closeSubpath()
        }

        var ink = Path()
        // Lõi đặc: nửa đầu nét, mép trong tắt trước.
        ribbon(
            into: &ink, from: 0.03, to: 0.6,
            side: { t in spread(t) * 0.12 * CGFloat(Self.smoothstep(0.2, 0.6, t)) },
            thickness: { t in spread(t) * 0.78 * CGFloat(1 - Self.smoothstep(0.24, 0.6, t)) })

        for _ in 0..<Self.bristleCount {
            // −0,5 = mép trong vòng, 0,5 = mép ngoài.
            let lane = random.next(in: -0.5...0.5)
            let outer = lane + 0.5
            let start = random.next(in: 0...0.05)
            let end = min(0.42 + 0.5 * outer + random.next(in: 0...0.2), 1)
            let base = random.next(in: 0.02...0.055)
            let waveAmp = random.next(in: 0.01...0.035)
            let wavePhase = random.next(in: 0...(2 * .pi))
            ribbon(
                into: &ink, from: start, to: end,
                side: { t in spread(t) * CGFloat(lane + waveAmp * sin(t * 9 + wavePhase)) },
                thickness: { t in
                    let head = Self.smoothstep(start, start + 0.012, t)
                    let dry = 1 - 0.6 * Self.smoothstep(0.2, end, t)
                    let tail = 1 - Self.smoothstep(end - 0.08, end, t)
                    return spread(t) * CGFloat(base * head * dry * tail) * 1.4 + 0.02
                })
        }
        self.ink = ink

        var centerline = Path()
        centerline.move(to: point(0))
        for t in ts.dropFirst() { centerline.addLine(to: point(t)) }
        self.centerline = centerline
    }

    static func smoothstep(_ edge0: Double, _ edge1: Double, _ x: Double) -> Double {
        let t = min(max((x - edge0) / (edge1 - edge0), 0), 1)
        return t * t * (3 - 2 * t)
    }
}

/// Bộ sinh số ngẫu nhiên có hạt giống cố định (SplitMix64) — hình ensō giống nhau mỗi lần chạy.
private struct SeededRandom {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next(in range: ClosedRange<Double>) -> Double {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        z ^= z >> 31
        let unit = Double(z >> 11) / Double(1 << 53)
        return range.lowerBound + unit * (range.upperBound - range.lowerBound)
    }
}

/// Reduce Motion: 3 chấm sáng dần lần lượt (chu kỳ 1,2 s, lệch nhau 0,2 s).
private struct InkDots: View {
    let color: Color
    let dotSize: CGFloat

    var body: some View {
        TimelineView(.animation(minimumInterval: Metrics.dotFrameInterval)) { context in
            HStack(spacing: dotSize) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(color)
                        .frame(width: dotSize, height: dotSize)
                        .opacity(Self.opacity(at: context.date, index: index))
                }
            }
        }
    }

    static func opacity(at date: Date, index: Int) -> Double {
        let time = date.timeIntervalSinceReferenceDate - Double(index) * Metrics.dotDelay
        let phase = time.truncatingRemainder(dividingBy: Metrics.dotCycle) / Metrics.dotCycle
        let wave = (1 - cos(phase * 2 * .pi)) / 2
        return Metrics.dotMinOpacity + (1 - Metrics.dotMinOpacity) * wave
    }
}

private enum Metrics {
    static let largeDiameter: CGFloat = 72
    /// Mặt nạ rộng hơn nét dày nhất để không cắt mép.
    static let maskWidthFactor: CGFloat = 1.5
    static let minDotSize: CGFloat = 4
    static let cycle: Double = 1.6
    static let drawDuration: Double = 0.9
    static let fadeStart: Double = 1.15
    static let fadeDuration: Double = 0.3
    /// Motion.Curve.ink — cubic-bezier(0.2, 0.8, 0.2, 1).
    static let ink = UnitCurve.bezier(
        startControlPoint: UnitPoint(x: 0.2, y: 0.8), endControlPoint: UnitPoint(x: 0.2, y: 1))
    static let dotCycle: Double = 1.2
    static let dotDelay: Double = 0.2
    static let dotMinOpacity: Double = 0.2
    static let dotFrameInterval: Double = 1.0 / 30
}

#Preview {
    VStack(spacing: Spacing.xl) {
        EnsoBrush(progress: 1, diameter: 160, color: Color.sho.textBrand)
        InkLoader()
        InkLoader(diameter: 28)
        InkLoader(tone: .onBrand)
            .padding(Spacing.lg)
            .background(Color.sho.bgBrand)
        EnsoBrush(progress: 0.5, diameter: 28, color: Color.sho.textBrand)
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
