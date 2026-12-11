import SwiftUI

/// Flow layout — xếp các view con theo hàng, hết chỗ thì xuống dòng (chip từ mới ở Journal,
/// ô chữ của `FuriganaText`, thẻ chọn từ…).
///
/// - Kích thước: rộng bằng hàng dài nhất (ôm nội dung), không vượt chiều rộng đề xuất.
///   Muốn căn giữa/phải trong cả khung thì đặt `.frame(maxWidth: .infinity)` bên ngoài.
/// - View con rộng hơn một hàng được đề xuất đúng chiều rộng hàng (để nó tự xuống dòng bên trong).
///
///     FlowLayout(spacing: Spacing.xsPlus, lineSpacing: Spacing.xsPlus) {
///         ForEach(words) { ShoChip(verbatim: $0.text, variant: .tag) }
///     }
///     // Ô furigana: căn đáy mỗi hàng, căn giữa các hàng
///     FlowLayout(spacing: 0, lineSpacing: Spacing.xxs, alignment: .center, rowAlignment: .bottom) { … }
struct FlowLayout: Layout {
    /// Khoảng cách ngang giữa 2 view trong một hàng.
    var spacing: CGFloat
    /// Khoảng cách dọc giữa các hàng.
    var lineSpacing: CGFloat
    /// Căn các hàng: `.leading` / `.center` / `.trailing`.
    var alignment: HorizontalAlignment
    /// Căn view trong một hàng: `.top` / `.center` / `.bottom`.
    var rowAlignment: VerticalAlignment

    init(
        spacing: CGFloat = Spacing.xs,
        lineSpacing: CGFloat = Spacing.xs,
        alignment: HorizontalAlignment = .leading,
        rowAlignment: VerticalAlignment = .center
    ) {
        self.spacing = spacing
        self.lineSpacing = lineSpacing
        self.alignment = alignment
        self.rowAlignment = rowAlignment
    }

    private struct Line {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func sizes(for subviews: Subviews, maxWidth: CGFloat) -> [CGSize] {
        subviews.map { subview in
            let ideal = subview.sizeThatFits(.unspecified)
            guard ideal.width > maxWidth else { return ideal }
            return subview.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
        }
    }

    private func lines(for sizes: [CGSize], maxWidth: CGFloat) -> [Line] {
        var lines: [Line] = []
        var line = Line()
        for (index, size) in sizes.enumerated() {
            if !line.indices.isEmpty, line.width + spacing + size.width > maxWidth {
                lines.append(line)
                line = Line()
            }
            line.width = line.indices.isEmpty ? size.width : line.width + spacing + size.width
            line.height = max(line.height, size.height)
            line.indices.append(index)
        }
        if !line.indices.isEmpty { lines.append(line) }
        return lines
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let lines = lines(for: sizes(for: subviews, maxWidth: maxWidth), maxWidth: maxWidth)
        let width = lines.map(\.width).max() ?? 0
        let height = lines.map(\.height).reduce(0, +) + lineSpacing * CGFloat(max(lines.count - 1, 0))
        return CGSize(width: min(width, maxWidth), height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = sizes(for: subviews, maxWidth: bounds.width)
        var y = bounds.minY
        for line in lines(for: sizes, maxWidth: bounds.width) {
            var x: CGFloat
            switch alignment {
            case .center: x = bounds.minX + (bounds.width - line.width) / 2
            case .trailing: x = bounds.maxX - line.width
            default: x = bounds.minX
            }
            for index in line.indices {
                let size = sizes[index]
                let offsetY: CGFloat
                switch rowAlignment {
                case .top: offsetY = 0
                case .bottom: offsetY = line.height - size.height
                default: offsetY = (line.height - size.height) / 2
                }
                subviews[index].place(at: CGPoint(x: x, y: y + offsetY), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += line.height + lineSpacing
        }
    }
}

#Preview {
    let words = ["今朝", "駅", "歩く", "葉", "赤い", "空気", "冷たい", "紅葉狩り"]
    VStack(alignment: .leading, spacing: Spacing.xxl) {
        FlowLayout(spacing: Spacing.xsPlus, lineSpacing: Spacing.xsPlus) {
            ForEach(words, id: \.self) { ShoChip(verbatim: $0, variant: .tag) }
        }
        FlowLayout(alignment: .center) {
            ForEach(words, id: \.self) { ShoChip(verbatim: $0, variant: .level) }
        }
        .frame(maxWidth: .infinity)
    }
    .padding(Spacing.screen)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .background(Color.sho.bgApp)
}
