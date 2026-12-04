import SwiftUI

/// Dựng nét mực bút lông cho `WritingPad` từ các điểm người dùng viết (chuẩn hoá 0…1) **kèm thời gian**:
/// - Đường đi làm mượt bằng Catmull-Rom (4 điểm phụ / đoạn).
/// - Bề dày theo **tốc độ thật** (cạnh ô / giây): đi chậm → đậm, dày (110%); đi nhanh → mảnh (72%).
/// - **Đặt bút** là một vệt bút xiên 45° (khởi bút 起筆, hình bầu dục nghiêng), không phải chấm tròn; chạm
///   rồi kéo thì thân nét mọc ra liền từ vệt đó.
/// - **Giữ bút một chỗ → mực loang theo thân nét**: dừng quá 0,15 s thì đoạn nét quanh chỗ đó phình dần
///   (ease-out) tới 135% bề dày sau ~1,35 s, lan dọc nét ~3 bề dày mỗi phía rồi nhỏ dần về bình thường —
///   không thêm hình tròn riêng. Loang **ngay khi đang giữ** (WritingPad vẽ lại theo khung hình).
/// - Nhấc bút (`liftSpeed != nil`): đuôi nét thon theo tốc độ nhấc — vuốt nhanh rồi thả → đuôi dài, mảnh,
///   nhọn (hane/harai); dừng rồi nhấc → đuôi tròn (tome).
/// - Nét đang viết và nét đã xong dùng **cùng một công thức**, chỉ khác phần thon đuôi khi nhấc bút → không
///   có lớp phủ hay hiệu ứng chồng lên nên không nhấp nháy khi thả tay.
enum InkBrush {
    /// Một nét cần vẽ.
    struct Stroke: Equatable {
        /// Điểm chuẩn hoá 0…1.
        var points: [CGPoint]
        /// Thời gian bút ở lại mỗi điểm trước khi đi tiếp (giây), cùng số phần tử với `points`.
        var holds: [Double]
        /// Tốc độ lúc nhấc bút (cạnh ô / giây); `nil` = nét đang viết, chưa thon đuôi.
        var liftSpeed: CGFloat?

        init(points: [CGPoint], holds: [Double], liftSpeed: CGFloat?) {
            self.points = points
            self.holds = holds.count == points.count ? holds : Array(repeating: Metrics.frameHold, count: points.count)
            self.liftSpeed = liftSpeed
        }

        /// Nét không có dữ liệu thời gian (vd. nét màn hình truyền vào): coi như viết đều 60 Hz, nhấc vừa.
        init(points: [CGPoint]) {
            self.init(points: points, holds: [], liftSpeed: Metrics.defaultLiftSpeed)
        }
    }

    struct Sample {
        var point: CGPoint
        var width: CGFloat
    }

    // MARK: Draw

    static func draw(
        _ stroke: Stroke, side: CGFloat, baseWidth: CGFloat, color: Color, in context: inout GraphicsContext
    ) {
        let samples = samples(stroke, side: side, baseWidth: baseWidth)
        guard !samples.isEmpty else { return }
        let outline = outline(samples)
        // Thân nét và các đầu tô riêng: gộp một Path thì đầu nét và thân nét ngược chiều sẽ triệt tiêu nhau
        // (luật non-zero) → thủng lỗ.
        context.fill(outline.body, with: .color(color))
        context.fill(outline.caps, with: .color(color))
    }

    // MARK: Geometry

    /// Các điểm (đã nhân `side`) kèm bề dày.
    static func samples(_ stroke: Stroke, side: CGFloat, baseWidth: CGFloat) -> [Sample] {
        let scaled = stroke.points.map { CGPoint(x: $0.x * side, y: $0.y * side) }
        guard !scaled.isEmpty, side > 0 else { return [] }
        let count = scaled.count
        let holds = stroke.holds

        guard count > 1 else {
            // Mới chạm, chưa kéo: vệt đặt bút, phình theo thời gian giữ (cùng bề dày với đầu nét khi bắt đầu kéo).
            let bulge = Metrics.maxBulge * spread(hold: holds[0])
            return [Sample(point: scaled[0], width: baseWidth * Metrics.slowFactor * (1 + bulge))]
        }

        // Bề dày theo tốc độ, tốc độ làm mượt **theo thời gian** (EMA hằng số 0,07 s): không phụ thuộc số điểm
        // (điểm bị lọc / 60 hay 120 Hz) nên không gợn bậc; chỉ nhìn về trước nên nét đang viết và nét xong
        // ra cùng một hình. Đầu nét lấy luôn tốc độ đoạn đầu (không coi là đứng yên) để đầu nét không phình
        // rồi thắt lại.
        func segmentSpeed(_ index: Int) -> CGFloat {
            let dt = max(holds[index - 1], Metrics.minHold)
            let distance = hypot(scaled[index].x - scaled[index - 1].x, scaled[index].y - scaled[index - 1].y) / side
            return distance / CGFloat(dt)
        }
        var factors: [CGFloat] = []
        factors.reserveCapacity(count)
        var speed = segmentSpeed(1)
        for index in 0..<count {
            if index > 1 {
                let alpha = CGFloat(1 - exp(-max(holds[index - 1], Metrics.minHold) / Metrics.speedSmoothing))
                speed += (segmentSpeed(index) - speed) * alpha
            }
            let normalizedSpeed = normalized(speed, slow: Metrics.slowSpeed, fast: Metrics.fastSpeed)
            factors.append(Metrics.slowFactor - (Metrics.slowFactor - Metrics.fastFactor) * normalizedSpeed)
        }

        // Catmull-Rom: 4 điểm phụ mỗi đoạn, bề dày nội suy tuyến tính.
        var result: [Sample] = []
        result.reserveCapacity((count - 1) * Metrics.subdivisions + 1)
        for index in 0..<(count - 1) {
            let p0 = scaled[max(index - 1, 0)]
            let p1 = scaled[index]
            let p2 = scaled[index + 1]
            let p3 = scaled[min(index + 2, count - 1)]
            for step in 0..<Metrics.subdivisions {
                let t = CGFloat(step) / CGFloat(Metrics.subdivisions)
                let width = (factors[index] + (factors[index + 1] - factors[index]) * t) * baseWidth
                result.append(Sample(point: catmullRom(p0, p1, p2, p3, t), width: width))
            }
        }
        result.append(Sample(point: scaled[count - 1], width: factors[count - 1] * baseWidth))

        // Đặt bút / nhấc bút tính theo **quãng đường** dọc nét (không theo số điểm).
        var distances: [CGFloat] = [0]
        distances.reserveCapacity(result.count)
        for index in 1..<result.count {
            let a = result[index - 1].point
            let b = result[index].point
            distances.append(distances[index - 1] + hypot(b.x - a.x, b.y - a.y))
        }
        let total = distances[distances.count - 1]

        // Mực loang theo thân nét ở các điểm giữ bút: điểm gốc thứ i nằm ở mẫu i × subdivisions.
        var dwells: [(distance: CGFloat, amount: CGFloat)] = []
        for index in 0..<count {
            let amount = spread(hold: holds[index])
            if amount > 0 { dwells.append((distances[index * Metrics.subdivisions], amount)) }
        }
        let reach = baseWidth * Metrics.bulgeReach

        // Đuôi: nhấc nhanh → dài, nhọn (gần 0); nhấc chậm → ngắn, gần như giữ bề dày (đầu tròn).
        var tailLength: CGFloat = 0
        var endScale: CGFloat = 1
        var sharpness: CGFloat = 0
        if let liftSpeed = stroke.liftSpeed {
            let lift = normalized(liftSpeed, slow: Metrics.slowLift, fast: Metrics.fastLift)
            tailLength = min(side * (Metrics.slowTailLength + (Metrics.fastTailLength - Metrics.slowTailLength) * lift),
                             total * Metrics.maxTailShare)
            endScale = Metrics.slowLiftScale - (Metrics.slowLiftScale - Metrics.fastLiftScale) * lift
            sharpness = lift
        }

        for index in result.indices {
            var scale: CGFloat = 1
            var bulge: CGFloat = 0
            for dwell in dwells {
                let x = abs(distances[index] - dwell.distance) / reach
                guard x < 1 else { continue }
                // Nhỏ dần êm (cos) ra hai phía dọc nét.
                bulge = max(bulge, Metrics.maxBulge * dwell.amount * (0.5 + 0.5 * cos(x * .pi)))
            }
            scale *= 1 + bulge
            let remaining = total - distances[index]
            if tailLength > 0, remaining < tailLength {
                let t = min(max(remaining / tailLength, 0), 1)
                // Nhấc chậm: smoothstep (vai tròn). Nhấc nhanh: sin — vào đuôi mượt, thon đều tới mũi nhọn.
                let progress = smoothstep(t) * (1 - sharpness) + sin(t * .pi / 2) * sharpness
                scale *= endScale + (1 - endScale) * progress
            }
            result[index].width *= scale
        }
        return result
    }

    /// Độ loang 0…1 theo thời gian giữ bút (ease-out: loang nhanh lúc đầu rồi chậm lại, có giới hạn).
    static func spread(hold: Double) -> CGFloat {
        let t = min(max((hold - Metrics.dwellDelay) / Metrics.dwellDuration, 0), 1)
        return CGFloat(1 - pow(1 - t, 3))
    }

    private static func normalized(_ value: CGFloat, slow: CGFloat, fast: CGFloat) -> CGFloat {
        min(max((value - slow) / (fast - slow), 0), 1)
    }

    private static func smoothstep(_ x: CGFloat) -> CGFloat {
        let t = min(max(x, 0), 1)
        return t * t * (3 - 2 * t)
    }

    /// Viền nét: `body` = mép trái đi tới, mép phải đi về; `caps` = vệt đặt bút xiên ở đầu, đầu tròn ở cuối
    /// và ở chỗ gấp góc > 35°.
    static func outline(_ samples: [Sample]) -> (body: Path, caps: Path) {
        var path = Path()
        var caps = Path()
        guard let first = samples.first else { return (path, caps) }
        caps.addPath(entryMark(at: first.point, width: first.width))
        guard samples.count > 1 else { return (path, caps) }
        var left: [CGPoint] = []
        var right: [CGPoint] = []
        left.reserveCapacity(samples.count)
        right.reserveCapacity(samples.count)
        for index in samples.indices {
            let previous = samples[max(index - 1, 0)].point
            let next = samples[min(index + 1, samples.count - 1)].point
            let dx = next.x - previous.x
            let dy = next.y - previous.y
            let length = max(hypot(dx, dy), .ulpOfOne)
            let half = samples[index].width / 2
            let normal = CGVector(dx: -dy / length * half, dy: dx / length * half)
            let point = samples[index].point
            left.append(CGPoint(x: point.x + normal.dx, y: point.y + normal.dy))
            right.append(CGPoint(x: point.x - normal.dx, y: point.y - normal.dy))
        }
        path.addLines(left + right.reversed())
        path.closeSubpath()
        // Chỉ bo ở chỗ gấp góc thật (> 35°): chấm ở mọi điểm sẽ lồi ra thành bậc gờ ở đoạn nét đang thon.
        for index in stride(from: Metrics.subdivisions, to: samples.count - 1, by: Metrics.subdivisions) {
            let before = samples[index - 1].point
            let point = samples[index].point
            let after = samples[index + 1].point
            let incoming = atan2(point.y - before.y, point.x - before.x)
            let outgoing = atan2(after.y - point.y, after.x - point.x)
            var turn = abs(outgoing - incoming)
            if turn > .pi { turn = 2 * .pi - turn }
            if turn > Metrics.cornerAngle {
                caps.addEllipse(in: circle(point, radius: samples[index].width / 2))
            }
        }
        if let last = samples.last {
            caps.addEllipse(in: circle(last.point, radius: last.width / 2))
        }
        return (path, caps)
    }

    /// Vệt đặt bút: bầu dục nghiêng 45° (đầu bút chếch lên trái như cầm bút lông), đủ rộng để phủ kín đầu
    /// thân nét theo mọi hướng.
    private static func entryMark(at center: CGPoint, width: CGFloat) -> Path {
        let a = width * Metrics.entryMajor
        let b = width * Metrics.entryMinor
        return Path(ellipseIn: CGRect(x: -a, y: -b, width: 2 * a, height: 2 * b))
            .applying(CGAffineTransform(translationX: center.x, y: center.y).rotated(by: Metrics.entryAngle))
    }

    private static func circle(_ center: CGPoint, radius: CGFloat) -> CGRect {
        CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
    }

    private static func catmullRom(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint, _ t: CGFloat) -> CGPoint {
        let t2 = t * t
        let t3 = t2 * t
        func axis(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat) -> CGFloat {
            0.5 * (2 * b + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3)
        }
        return CGPoint(x: axis(p0.x, p1.x, p2.x, p3.x), y: axis(p0.y, p1.y, p2.y, p3.y))
    }

    private enum Metrics {
        static let subdivisions = 4
        /// Góc gấp (rad) từ đó mới thêm chấm bo tròn.
        static let cornerAngle: CGFloat = 35 * .pi / 180
        /// Một khung hình 60 Hz — thời gian giữ mặc định khi nét không có dữ liệu thời gian.
        static let frameHold: Double = 1.0 / 60
        static let minHold: Double = 1.0 / 240
        /// Tốc độ bút (cạnh ô / giây): ≤ 0,4 = chậm nhất, ≥ 2,6 = nhanh nhất.
        static let slowSpeed: CGFloat = 0.4
        static let fastSpeed: CGFloat = 2.6
        static let slowFactor: CGFloat = 1.1
        static let fastFactor: CGFloat = 0.72
        /// Hằng số thời gian làm mượt tốc độ (giây).
        static let speedSmoothing: Double = 0.07
        /// Vệt đặt bút: bán trục 62% × 51% bề dày, nghiêng 45° (xuống phải) — vừa phủ đầu thân nét.
        static let entryMajor: CGFloat = 0.62
        static let entryMinor: CGFloat = 0.51
        static let entryAngle: CGFloat = .pi / 4
        /// Nhấc bút (cạnh ô / giây): ≤ 0,3 = dừng rồi nhấc, ≥ 2,2 = vuốt nhanh rồi thả.
        static let slowLift: CGFloat = 0.3
        static let fastLift: CGFloat = 2.2
        static let defaultLiftSpeed: CGFloat = 1.0
        /// Đuôi thon dài 5% cạnh ô (nhấc chậm) → 14% (nhấc nhanh), tối đa 50% chiều dài nét.
        static let slowTailLength: CGFloat = 0.05
        static let fastTailLength: CGFloat = 0.14
        static let maxTailShare: CGFloat = 0.5
        /// Bề dày ở mũi đuôi: nhấc chậm 90% (tròn) → nhấc nhanh 6% (nhọn).
        static let slowLiftScale: CGFloat = 0.9
        static let fastLiftScale: CGFloat = 0.06
        /// Giữ bút: bắt đầu loang sau 0,15 s, loang hết sau thêm 1,2 s; thân nét phình thêm tối đa 35%,
        /// lan dọc nét 3 bề dày mỗi phía (phình thoai thoải, không thành cục).
        static let dwellDelay: Double = 0.15
        static let dwellDuration: Double = 1.2
        static let maxBulge: CGFloat = 0.35
        static let bulgeReach: CGFloat = 3
    }
}

/// Nét đang viết: điểm + thời điểm chạm (giây) để tính tốc độ và thời gian giữ bút.
struct InkTrace: Equatable {
    private(set) var points: [CGPoint] = []
    private(set) var times: [Double] = []

    var isEmpty: Bool { points.isEmpty }

    /// Thêm điểm; bỏ qua nếu cách điểm trước < `minDistance` (bút coi như đứng yên → thời gian giữ tăng dần).
    mutating func add(_ point: CGPoint, at time: Double, minDistance: CGFloat) {
        if let last = points.last, hypot(point.x - last.x, point.y - last.y) < minDistance { return }
        points.append(point)
        times.append(time)
    }

    /// Nét để vẽ tại thời điểm `now` (điểm cuối tính là đang giữ tới `now`).
    func stroke(now: Double, liftSpeed: CGFloat? = nil) -> InkBrush.Stroke {
        var holds: [Double] = []
        holds.reserveCapacity(times.count)
        for index in times.indices {
            let next = index + 1 < times.count ? times[index + 1] : now
            holds.append(max(next - times[index], 0))
        }
        return InkBrush.Stroke(points: points, holds: holds, liftSpeed: liftSpeed)
    }
}
