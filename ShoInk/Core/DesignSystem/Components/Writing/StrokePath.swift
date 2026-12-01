import SwiftUI

/// Một nét chữ mẫu (KanjiVG): parse chuỗi SVG path `d` → các đoạn tuyệt đối trong hệ toạ độ 109×109.
///
/// Hỗ trợ đủ ngữ pháp path SVG: `M m L l H h V v C c S s Q q T t Z z` (+ `A a` xấp xỉ bằng đoạn thẳng),
/// số dính dấu/không có khoảng trắng (`5-0.1`, `0.5.5`, `1e-3`), lệnh lặp ngầm.
/// Thuần, deterministic, không phụ thuộc UI → dùng được cho chấm nét trong `Logic/`.
///
/// ```swift
/// let stroke = StrokePath("M18.5,38.5c1.5,0.5,3.3,0.6,5-0.1")
/// let path = stroke.path(in: rect)        // vẽ
/// let points = stroke.sampledPoints()     // 32 điểm đều theo độ dài, hệ 109
/// ```
nonisolated struct StrokePath: Sendable, Hashable {

    /// Cạnh viewBox của KanjiVG (`0 0 109 109`).
    static let canvasSize: CGFloat = 109

    /// Một đoạn đã chuẩn hoá về toạ độ tuyệt đối.
    enum Segment: Sendable, Hashable {
        case move(CGPoint)
        case line(CGPoint)
        case quad(control: CGPoint, to: CGPoint)
        case cubic(control1: CGPoint, control2: CGPoint, to: CGPoint)
        case close
    }

    /// Chuỗi `d` gốc.
    let source: String
    /// Các đoạn tuyệt đối (hệ 109). Rỗng nếu chuỗi không hợp lệ ngay từ đầu.
    let segments: [Segment]

    init(_ d: String) {
        source = d
        segments = StrokePathParser.parse(d)
    }

    var isEmpty: Bool { !segments.contains { if case .move = $0 { false } else { true } } }

    // MARK: Path

    /// Path trong hệ 109×109.
    var path: Path {
        var path = Path()
        for segment in segments {
            switch segment {
            case .move(let p): path.move(to: p)
            case .line(let p): path.addLine(to: p)
            case .quad(let c, let p): path.addQuadCurve(to: p, control: c)
            case .cubic(let c1, let c2, let p): path.addCurve(to: p, control1: c1, control2: c2)
            case .close: path.closeSubpath()
            }
        }
        return path
    }

    /// Path co giãn vào `rect` (giữ tỉ lệ, căn giữa).
    func path(in rect: CGRect) -> Path {
        path.applying(Self.transform(to: rect))
    }

    /// Phép biến đổi hệ 109 → `rect` (aspect-fit, căn giữa).
    static func transform(to rect: CGRect) -> CGAffineTransform {
        let scale = min(rect.width, rect.height) / canvasSize
        let offsetX = rect.minX + (rect.width - canvasSize * scale) / 2
        let offsetY = rect.minY + (rect.height - canvasSize * scale) / 2
        return CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: offsetX, ty: offsetY)
    }

    /// Khung bao của các điểm lấy mẫu (hệ 109) — sát nét hơn `Path.boundingRect` (vốn gồm cả điểm điều khiển).
    var boundingBox: CGRect {
        let points = flattenedPoints()
        guard let first = points.first else { return .null }
        var minX = first.x, minY = first.y, maxX = first.x, maxY = first.y
        for p in points {
            minX = min(minX, p.x); minY = min(minY, p.y)
            maxX = max(maxX, p.x); maxY = max(maxY, p.y)
        }
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    // MARK: Start / end (gợi ý nét: chấm đỏ + mũi tên)

    var startPoint: CGPoint? { flattenedPoints().first }
    var endPoint: CGPoint? { flattenedPoints().last }

    /// Hướng bắt đầu nét (vector đơn vị), đo trên đoạn đầu dài ≥ `Metrics.directionProbe`.
    var startDirection: CGVector? {
        Self.direction(along: flattenedPoints())
    }

    /// Hướng kết thúc nét (vector đơn vị) — dùng cho đầu mũi tên.
    var endDirection: CGVector? {
        Self.direction(along: flattenedPoints().reversed()).map { CGVector(dx: -$0.dx, dy: -$0.dy) }
    }

    // MARK: Sampling

    /// `count` điểm cách đều theo độ dài nét (hệ 109), gồm cả điểm đầu và cuối.
    /// Mặc định 32 — khớp thuật toán chấm nét (resample ~32 điểm).
    func sampledPoints(count: Int = 32) -> [CGPoint] {
        Self.resample(flattenedPoints(), count: count)
    }

    /// Như `sampledPoints(count:)` nhưng đã đổi sang `rect`.
    func sampledPoints(count: Int = 32, in rect: CGRect) -> [CGPoint] {
        let t = Self.transform(to: rect)
        return sampledPoints(count: count).map { $0.applying(t) }
    }

    /// Tổng độ dài nét (hệ 109).
    var length: CGFloat {
        let points = flattenedPoints()
        return zip(points, points.dropFirst()).reduce(0) { $0 + $1.0.distance(to: $1.1) }
    }

    /// Resample một polyline bất kỳ thành `count` điểm cách đều (dùng chung cho nét người dùng).
    static func resample(_ points: [CGPoint], count: Int) -> [CGPoint] {
        guard count > 0, let first = points.first else { return [] }
        guard count > 1 else { return [first] }
        var cumulative: [CGFloat] = [0]
        cumulative.reserveCapacity(points.count)
        for (a, b) in zip(points, points.dropFirst()) {
            cumulative.append(cumulative[cumulative.count - 1] + a.distance(to: b))
        }
        let total = cumulative[cumulative.count - 1]
        guard total > 0 else { return Array(repeating: first, count: count) }

        var result: [CGPoint] = []
        result.reserveCapacity(count)
        var index = 0
        for i in 0..<count {
            let target = total * CGFloat(i) / CGFloat(count - 1)
            while index < cumulative.count - 2, cumulative[index + 1] < target { index += 1 }
            let segmentLength = cumulative[index + 1] - cumulative[index]
            let t = segmentLength > 0 ? (target - cumulative[index]) / segmentLength : 0
            let a = points[index], b = points[index + 1]
            result.append(CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t))
        }
        return result
    }

    // MARK: Private

    private enum Metrics {
        /// Số điểm chia cho mỗi đường cong khi làm phẳng.
        static let curveSubdivisions = 24
        /// Độ dài (hệ 109) để đo hướng đầu/cuối nét — đủ xa để bỏ qua nhiễu của móc nhỏ.
        static let directionProbe: CGFloat = 6
    }

    /// Polyline dày đặc (hệ 109) theo đúng các đoạn.
    private func flattenedPoints() -> [CGPoint] {
        var points: [CGPoint] = []
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        let n = Metrics.curveSubdivisions
        for segment in segments {
            switch segment {
            case .move(let p):
                current = p; subpathStart = p
                if points.last != p { points.append(p) }
            case .line(let p):
                points.append(p); current = p
            case .quad(let c, let p):
                for i in 1...n {
                    let t = CGFloat(i) / CGFloat(n), u = 1 - t
                    points.append(CGPoint(
                        x: u * u * current.x + 2 * u * t * c.x + t * t * p.x,
                        y: u * u * current.y + 2 * u * t * c.y + t * t * p.y))
                }
                current = p
            case .cubic(let c1, let c2, let p):
                for i in 1...n {
                    let t = CGFloat(i) / CGFloat(n), u = 1 - t
                    let a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t
                    points.append(CGPoint(
                        x: a * current.x + b * c1.x + c * c2.x + d * p.x,
                        y: a * current.y + b * c1.y + c * c2.y + d * p.y))
                }
                current = p
            case .close:
                points.append(subpathStart); current = subpathStart
            }
        }
        return points
    }

    private static func direction<S: Sequence>(along points: S) -> CGVector? where S.Element == CGPoint {
        var iterator = points.makeIterator()
        guard let origin = iterator.next() else { return nil }
        var farthest: CGPoint?
        while let p = iterator.next() {
            farthest = p
            if origin.distance(to: p) >= Metrics.directionProbe { break }
        }
        guard let farthest else { return nil }
        let dx = farthest.x - origin.x, dy = farthest.y - origin.y
        let length = (dx * dx + dy * dy).squareRoot()
        guard length > 0 else { return nil }
        return CGVector(dx: dx / length, dy: dy / length)
    }
}

nonisolated extension CGPoint {
    fileprivate func distance(to other: CGPoint) -> CGFloat {
        let dx = other.x - x, dy = other.y - y
        return (dx * dx + dy * dy).squareRoot()
    }
}

// MARK: - Parser

/// Tokenizer + parser cho SVG path `d`. Gặp lỗi cú pháp thì dừng và giữ các đoạn đã đọc (giống trình duyệt).
private nonisolated enum StrokePathParser {

    private enum Token: Equatable {
        case command(Character)
        case number(CGFloat)
    }

    static func parse(_ d: String) -> [StrokePath.Segment] {
        let tokens = tokenize(d)
        var segments: [StrokePath.Segment] = []
        var index = 0
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        var lastCubicControl: CGPoint?
        var lastQuadControl: CGPoint?
        var command: Character?

        func nextNumbers(_ count: Int) -> [CGFloat]? {
            guard index + count <= tokens.count else { return nil }
            var values: [CGFloat] = []
            for token in tokens[index..<(index + count)] {
                guard case .number(let v) = token else { return nil }
                values.append(v)
            }
            index += count
            return values
        }

        while index < tokens.count {
            if case .command(let c) = tokens[index] {
                command = c
                index += 1
                if c == "Z" || c == "z" {
                    segments.append(.close)
                    current = subpathStart
                    lastCubicControl = nil; lastQuadControl = nil
                    continue
                }
            } else if command == nil || command == "Z" || command == "z" {
                break  // số không có lệnh đứng trước
            }
            guard let cmd = command else { break }
            let relative = cmd.isLowercase
            func abs(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
            }

            switch cmd {
            case "M", "m":
                guard let v = nextNumbers(2) else { return segments }
                current = abs(v[0], v[1]); subpathStart = current
                segments.append(.move(current))
                command = relative ? "l" : "L"  // cặp số tiếp theo = lineto ngầm
                lastCubicControl = nil; lastQuadControl = nil
            case "L", "l":
                guard let v = nextNumbers(2) else { return segments }
                current = abs(v[0], v[1])
                segments.append(.line(current))
                lastCubicControl = nil; lastQuadControl = nil
            case "H", "h":
                guard let v = nextNumbers(1) else { return segments }
                current = CGPoint(x: relative ? current.x + v[0] : v[0], y: current.y)
                segments.append(.line(current))
                lastCubicControl = nil; lastQuadControl = nil
            case "V", "v":
                guard let v = nextNumbers(1) else { return segments }
                current = CGPoint(x: current.x, y: relative ? current.y + v[0] : v[0])
                segments.append(.line(current))
                lastCubicControl = nil; lastQuadControl = nil
            case "C", "c":
                guard let v = nextNumbers(6) else { return segments }
                let c1 = abs(v[0], v[1]), c2 = abs(v[2], v[3]), p = abs(v[4], v[5])
                segments.append(.cubic(control1: c1, control2: c2, to: p))
                current = p; lastCubicControl = c2; lastQuadControl = nil
            case "S", "s":
                guard let v = nextNumbers(4) else { return segments }
                let c1 = lastCubicControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                let c2 = abs(v[0], v[1]), p = abs(v[2], v[3])
                segments.append(.cubic(control1: c1, control2: c2, to: p))
                current = p; lastCubicControl = c2; lastQuadControl = nil
            case "Q", "q":
                guard let v = nextNumbers(4) else { return segments }
                let c = abs(v[0], v[1]), p = abs(v[2], v[3])
                segments.append(.quad(control: c, to: p))
                current = p; lastQuadControl = c; lastCubicControl = nil
            case "T", "t":
                guard let v = nextNumbers(2) else { return segments }
                let c = lastQuadControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                let p = abs(v[0], v[1])
                segments.append(.quad(control: c, to: p))
                current = p; lastQuadControl = c; lastCubicControl = nil
            case "A", "a":
                // KanjiVG không dùng cung; xấp xỉ bằng đoạn thẳng tới điểm cuối.
                guard let v = nextNumbers(7) else { return segments }
                current = abs(v[5], v[6])
                segments.append(.line(current))
                lastCubicControl = nil; lastQuadControl = nil
            default:
                return segments
            }
        }
        return segments
    }

    private static func tokenize(_ d: String) -> [Token] {
        var tokens: [Token] = []
        let chars = Array(d.utf8)
        var i = 0
        func isDigit(_ c: UInt8) -> Bool { c >= 48 && c <= 57 }
        while i < chars.count {
            let c = chars[i]
            switch c {
            case UInt8(ascii: " "), UInt8(ascii: ","), UInt8(ascii: "\t"), UInt8(ascii: "\n"), UInt8(ascii: "\r"):
                i += 1
            case UInt8(ascii: "-"), UInt8(ascii: "+"), UInt8(ascii: "."), 48...57:
                // Số: [sign] digits [. digits] [e [sign] digits]; dấu chấm thứ hai bắt đầu số mới.
                let start = i
                if c == UInt8(ascii: "-") || c == UInt8(ascii: "+") { i += 1 }
                while i < chars.count, isDigit(chars[i]) { i += 1 }
                if i < chars.count, chars[i] == UInt8(ascii: ".") {
                    i += 1
                    while i < chars.count, isDigit(chars[i]) { i += 1 }
                }
                if i < chars.count, chars[i] == UInt8(ascii: "e") || chars[i] == UInt8(ascii: "E") {
                    var j = i + 1
                    if j < chars.count, chars[j] == UInt8(ascii: "-") || chars[j] == UInt8(ascii: "+") { j += 1 }
                    if j < chars.count, isDigit(chars[j]) {
                        i = j
                        while i < chars.count, isDigit(chars[i]) { i += 1 }
                    }
                }
                let text = String(decoding: chars[start..<i], as: UTF8.self)
                guard let value = Double(text) else { return tokens }  // "-" hoặc "." đứng một mình
                tokens.append(.number(CGFloat(value)))
            default:
                let scalar = Character(Unicode.Scalar(c))
                guard "MmLlHhVvCcSsQqTtAaZz".contains(scalar) else { return tokens }
                tokens.append(.command(scalar))
                i += 1
            }
        }
        return tokens
    }
}
