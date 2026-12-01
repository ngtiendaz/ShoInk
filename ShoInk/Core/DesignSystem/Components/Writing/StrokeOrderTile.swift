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

    /// - Parameters:
    ///   - strokes: toàn bộ nét mẫu (path SVG `d`, hệ 109) theo thứ tự.
    ///   - strokeIndex: nét được tô (0-based); tile vẽ nét 0…strokeIndex.
    ///   - showsNumber: hiện số `strokeIndex + 1` cạnh điểm đầu nét.
    init(strokes: [String], strokeIndex: Int, showsNumber: Bool = true) {
        self.strokes = strokes
        self.strokeIndex = strokeIndex
        self.showsNumber = showsNumber
    }

    private enum Metrics {
        /// Kẻ ô cách mép 6%, dày 1%, đứt 3/3% (spec viewBox 100 của Word.dc.html).
        static let guideInset: CGFloat = 0.06
        static let guideWidth: CGFloat = 0.01
        static let guideDash: CGFloat = 0.03
        /// Nét: 6% cạnh.
        static let strokeWidth: CGFloat = 0.06
        /// Số thứ tự đặt lùi khỏi điểm đầu nét 11% cạnh, ngược hướng nét, và nằm trong lề 9%.
        static let numberOffset: CGFloat = 0.11
        static let numberMargin: CGFloat = 0.09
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
                        .position(numberPosition(for: highlighted, in: rect))
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .background(Color.sho.bgSurfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: Radius.sm))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Stroke \(strokeIndex + 1) of \(strokes.count)"))
    }

    private func numberPosition(for stroke: StrokePath, in rect: CGRect) -> CGPoint {
        let transform = StrokePath.transform(to: rect)
        guard let start = stroke.startPoint?.applying(transform) else { return CGPoint(x: rect.midX, y: rect.midY) }
        let direction = stroke.startDirection ?? CGVector(dx: 1, dy: 0)
        let offset = rect.width * Metrics.numberOffset
        let margin = rect.width * Metrics.numberMargin
        let x = start.x - direction.dx * offset
        let y = start.y - direction.dy * offset
        return CGPoint(x: min(max(x, margin), rect.maxX - margin), y: min(max(y, margin), rect.maxY - margin))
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
