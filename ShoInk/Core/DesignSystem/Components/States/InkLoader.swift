import SwiftUI

/// Figma/Motion: **InkLoader** (MotionLoading.dc.html §1) — vòng ensō 円相 tự vẽ bằng `trim` 0 → 0.92
/// (đường cong ink, 0,88 s) → mờ đi → lặp mỗi 1,6 s. Màu Ai; trên nền Ai dùng Mist.
/// Reduce Motion → 3 chấm mờ dần. Thường dùng qua `ShoLoadingView`; kéo để tải lại dùng `.shoRefreshable`.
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
                TimelineView(.animation) { context in
                    let frame = Self.frame(at: context.date)
                    EnsoStroke(progress: frame.trim, diameter: diameter, color: tone.color)
                        .opacity(frame.opacity)
                }
            }
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }

    /// Một chu kỳ 1,6 s: 0–55% vẽ nét, 55–80% mờ đi, 80–100% trống.
    static func frame(at date: Date) -> (trim: CGFloat, opacity: Double) {
        let t = date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: Metrics.cycle) / Metrics.cycle
        switch t {
        case ..<Metrics.drawEnd:
            return (EnsoStroke.maxTrim * Metrics.ink.value(at: t / Metrics.drawEnd), 1)
        case ..<Metrics.fadeEnd:
            let fade = (t - Metrics.drawEnd) / (Metrics.fadeEnd - Metrics.drawEnd)
            return (EnsoStroke.maxTrim, 1 - Metrics.ink.value(at: fade))
        default:
            return (0, 0)
        }
    }
}

extension InkLoader.Tone {
    var color: Color {
        switch self {
        case .standard: Color.sho.textBrand
        case .onBrand: Color.sho.textOnBrandSecondary
        }
    }
}

/// Nét ensō vẽ tới `progress` (giá trị `trim`, tối đa `maxTrim` 0.92). Dùng cho InkLoader và chỉ báo kéo để tải lại.
struct EnsoStroke: View {
    /// Vòng không khép kín — để hở một khe như nét bút thật.
    static let maxTrim: CGFloat = 0.92

    var progress: CGFloat
    var diameter: CGFloat
    var color: Color

    var body: some View {
        EnsoShape()
            .trim(from: 0, to: min(max(progress, 0), Self.maxTrim))
            .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            .frame(width: diameter, height: diameter)
    }

    /// 6% đường kính ở cỡ lớn, tối thiểu 2,2 pt ở cỡ nhỏ (spec: 72 → 6, 22 → 2,2).
    private var lineWidth: CGFloat {
        max(diameter * Metrics.lineRatio, Metrics.minLineWidth)
    }
}

/// Đường ensō trong hộp 100×100 (MotionLoading.dc.html): bắt đầu ở góc trên phải, đi theo chiều kim đồng hồ.
struct EnsoShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 100
        let origin = CGPoint(x: rect.midX - 50 * scale, y: rect.midY - 50 * scale)
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: origin.x + x * scale, y: origin.y + y * scale)
        }
        var path = Path()
        path.move(to: point(62, 14))
        path.addCurve(to: point(74, 78), control1: point(88, 22), control2: point(94, 58))
        path.addCurve(to: point(12, 66), control1: point(56, 96), control2: point(22, 92))
        path.addCurve(to: point(50, 12), control1: point(3, 42), control2: point(20, 14))
        return path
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
    static let lineRatio: CGFloat = 0.06
    static let minLineWidth: CGFloat = 2.2
    static let minDotSize: CGFloat = 4
    static let cycle: Double = 1.6
    static let drawEnd: Double = 0.55
    static let fadeEnd: Double = 0.8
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
        InkLoader()
        InkLoader(diameter: 22)
        InkLoader(tone: .onBrand)
            .padding(Spacing.lg)
            .background(Color.sho.bgBrand)
        EnsoStroke(progress: 0.5, diameter: 28, color: Color.sho.textBrand)
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
