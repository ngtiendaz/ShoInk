import SwiftUI

/// Đường kẻ 田字格 (chữ thập, tuỳ chọn thêm 2 đường chéo 米字格). Vẽ bằng `.stroke` nét đứt ở chỗ dùng.
/// Trang trí → nơi dùng tự `.accessibilityHidden(true)`.
struct WritingGuides: Shape {
    /// Khoảng chừa ở mép, tính theo tỉ lệ cạnh (0.04 = 4%).
    var insetFraction: CGFloat = 0.04
    var showsDiagonals = false

    nonisolated func path(in rect: CGRect) -> Path {
        let inset = min(rect.width, rect.height) * insetFraction
        let r = rect.insetBy(dx: inset, dy: inset)
        var path = Path()
        path.move(to: CGPoint(x: r.midX, y: r.minY))
        path.addLine(to: CGPoint(x: r.midX, y: r.maxY))
        path.move(to: CGPoint(x: r.minX, y: r.midY))
        path.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        if showsDiagonals {
            path.move(to: CGPoint(x: r.minX, y: r.minY))
            path.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            path.move(to: CGPoint(x: r.maxX, y: r.minY))
            path.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        }
        return path
    }
}

#Preview {
    HStack(spacing: Spacing.md) {
        WritingGuides()
            .stroke(Color.sho.borderDefault, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
        WritingGuides(showsDiagonals: true)
            .stroke(Color.sho.borderDefault, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
    }
    .frame(height: 140)
    .padding()
    .background(Color.sho.bgSurface)
}
