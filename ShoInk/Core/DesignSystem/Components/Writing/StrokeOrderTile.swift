import SwiftUI

/// Stroke Order Tile — ô nhỏ nền giấy ấm: các nét 1…n, nét n tô Shu kèm số thứ tự, nét trước đó màu mực.
/// Dùng ở hàng "STROKE ORDER · 木" (màn Word). Ô vuông lấp chiều rộng được cấp.
///
/// ```swift
/// LazyVGrid(columns: ...) { ForEach(strokes.indices, id: \.self) { StrokeOrderTile(strokes: strokes, strokeIndex: $0) } }
/// ```
struct StrokeOrderTile: View {
    let strokes: [String]
    let strokeIndex: Int
    let showsNumber: Bool
    let accessibilityLabel: LocalizedStringResource?

    /// - Parameters:
    ///   - strokes: toàn bộ nét mẫu (path SVG `d`, hệ 109) theo thứ tự.
    ///   - strokeIndex: nét được tô (0-based); tile vẽ nét 0…strokeIndex.
    ///   - showsNumber: hiện số `strokeIndex + 1` cạnh điểm đầu nét.
    ///   - accessibilityLabel: nhãn VoiceOver; mặc định "Stroke <n> of <tổng>".
    init(
        strokes: [String],
        strokeIndex: Int,
        showsNumber: Bool = true,
        accessibilityLabel: LocalizedStringResource? = nil
    ) {
        self.strokes = strokes
        self.strokeIndex = strokeIndex
        self.showsNumber = showsNumber
        self.accessibilityLabel = accessibilityLabel
    }

    /// Nhãn VoiceOver mặc định.
    static func defaultAccessibilityLabel(strokeNumber: Int, total: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "Stroke \(strokeNumber) of \(total)", comment: "Stroke order tile VoiceOver label")
    }

    private enum Metrics {
        /// Kẻ ô cách mép 6%, dày 1%, đứt 3/3% (spec viewBox 100 của Word.dc.html).
        static let guideInset: CGFloat = 0.06
        static let guideWidth: CGFloat = 0.01
        static let guideDash: CGFloat = 0.03
        /// Nét: 6% cạnh.
        static let strokeWidth: CGFloat = 0.06
        /// Số thứ tự đặt lệch khỏi điểm đầu nét 10% cạnh theo phương vuông góc với hướng nét
        /// (lùi thêm 3% ngược hướng nét), về phía thoáng hơn, và nằm trong lề 9% (Word.dc.html).
        static let numberPerpendicularOffset: CGFloat = 0.10
        static let numberBackOffset: CGFloat = 0.03
        static let numberMargin: CGFloat = 0.09
        /// Số điểm lấy mẫu mỗi nét khi đo độ thoáng.
        static let clearanceSamples = 16
        /// Chênh độ thoáng dưới 1% cạnh coi như bằng nhau.
        static let clearanceTolerance: CGFloat = 0.01
    }

    private var visibleStrokes: [StrokePath] {
        guard !strokes.isEmpty else { return [] }
        let last = min(max(strokeIndex, 0), strokes.count - 1)
        return strokes[0...last].map(StrokePath.init)
    }

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let rect = CGRect(x: 0, y: 0, width: side, height: side)
            let paths = visibleStrokes
            ZStack(alignment: .topLeading) {
                WritingGuides(insetFraction: Metrics.guideInset)
                    .stroke(
                        Color.sho.borderDefault,
                        style: StrokeStyle(
                            lineWidth: side * Metrics.guideWidth,
                            dash: [side * Metrics.guideDash, side * Metrics.guideDash]))
                ForEach(Array(paths.enumerated()), id: \.offset) { index, stroke in
                    StrokeShape(stroke)
                        .stroke(
                            index == paths.count - 1 ? Color.sho.textAccent : Color.sho.textPrimary,
                            style: .shoInk(width: side * Metrics.strokeWidth))
                }
                if showsNumber, let highlighted = paths.last {
                    Text(verbatim: "\(paths.count)")
                        .font(.sho.uiLabelBold)
                        .foregroundStyle(Color.sho.textAccent)
                        .fixedSize()
                        .position(numberPosition(for: highlighted, among: paths, in: rect))
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .background(Color.sho.bgSurfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: Radius.sm))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(
            accessibilityLabel
                ?? Self.defaultAccessibilityLabel(strokeNumber: strokeIndex + 1, total: strokes.count)))
    }

    /// Vị trí số thứ tự: hai ứng viên vuông góc với hướng đầu nét (hai bên điểm đầu), chọn bên xa các nét
    /// đã vẽ hơn (hoà thì chọn bên xa tâm ô), rồi kẹp trong lề.
    private func numberPosition(for stroke: StrokePath, among paths: [StrokePath], in rect: CGRect) -> CGPoint {
        let transform = StrokePath.transform(to: rect)
        guard let start = stroke.startPoint?.applying(transform) else { return CGPoint(x: rect.midX, y: rect.midY) }
        let direction = stroke.startDirection ?? CGVector(dx: 1, dy: 0)
        let perpendicular = rect.width * Metrics.numberPerpendicularOffset
        let back = rect.width * Metrics.numberBackOffset
        let margin = rect.width * Metrics.numberMargin

        func clamp(_ point: CGPoint) -> CGPoint {
            CGPoint(
                x: min(max(point.x, rect.minX + margin), rect.maxX - margin),
                y: min(max(point.y, rect.minY + margin), rect.maxY - margin))
        }
        // Hai pháp tuyến (dy, -dx) và (-dy, dx).
        let normals = [CGVector(dx: direction.dy, dy: -direction.dx), CGVector(dx: -direction.dy, dy: direction.dx)]
        let candidates: [CGPoint] = normals.map { normal in
            let x: CGFloat = start.x + normal.dx * perpendicular - direction.dx * back
            let y: CGFloat = start.y + normal.dy * perpendicular - direction.dy * back
            return clamp(CGPoint(x: x, y: y))
        }
        let inkPoints = paths.flatMap { $0.sampledPoints(count: Metrics.clearanceSamples, in: rect) }
        let center = CGPoint(x: rect.midX, y: rect.midY)

        func clearance(_ point: CGPoint) -> CGFloat {
            inkPoints.map { hypot($0.x - point.x, $0.y - point.y) }.min() ?? .greatestFiniteMagnitude
        }
        func distanceFromCenter(_ point: CGPoint) -> CGFloat { hypot(point.x - center.x, point.y - center.y) }

        let tolerance = rect.width * Metrics.clearanceTolerance
        return candidates.max { lhs, rhs in
            let (cl, cr) = (clearance(lhs), clearance(rhs))
            if abs(cl - cr) > tolerance { return cl < cr }
            return distanceFromCenter(lhs) < distanceFromCenter(rhs)
        } ?? candidates[0]
    }
}

#Preview {
    let ki = ["M16,38 L93,38", "M54,12 L54,98", "M53,40 C44,58 30,74 14,84", "M56,40 C66,58 80,72 95,82"]
    let kiKana = ["M30,28 L78,24", "M26,48 L82,42", "M46,12 C54,40 62,60 74,70", "M38,72 C34,84 48,90 76,90"]
    VStack(spacing: Spacing.sm) {
        HStack(spacing: Spacing.xs) {
            ForEach(ki.indices, id: \.self) { StrokeOrderTile(strokes: ki, strokeIndex: $0) }
        }
        HStack(spacing: Spacing.xs) {
            ForEach(kiKana.indices, id: \.self) { StrokeOrderTile(strokes: kiKana, strokeIndex: $0) }
        }
    }
    .padding(Spacing.md)
    .background(Color.sho.bgSurface)
}
