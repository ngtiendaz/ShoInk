import SwiftUI

/// Learn › lộ trình (`design/screens/LearnPath.html`, chốt A 2026-12-11): các nút bài của một chương xếp
/// **uốn lượn** giữa ↔ phải ↔ giữa ↔ trái, nối bằng **đường chấm** (như cảnh 2 onboarding). Đoạn đã đi màu Ai nhạt,
/// đoạn sau màu Line. Bài kế có bóng chú thích "Start · Lesson 4" phía trên và Daru (determined) đứng phía đối diện.
/// Chạm nút hoặc bóng chú thích → `onSelect`.
struct LessonPathView: View {
    typealias Node = LearnViewModel.PathNode

    let nodes: [Node]
    /// Bóng chú thích của bài kế (vd. "Start · Lesson 4" / "6 steps · about 8 min").
    let startTitle: Text?
    let startDetail: Text?
    let onSelect: (Lesson.ID) -> Void
    /// Vị trí thật của tâm nút bài kế trên màn (toạ độ `.global`) + còn thấy hay không — để LearnView
    /// căn đúng giữa màn bằng đo đạc và chọn hướng mũi tên của nút quay về.
    var onCurrentAnchorChange: (CurrentAnchor) -> Void = { _ in }

    struct CurrentAnchor: Equatable {
        var midY: CGFloat
        var isVisible: Bool
    }

    private var currentIndex: Int? { nodes.firstIndex { $0.state == .current } }

    /// Tâm từng nút: x = tỉ lệ chiều ngang, y = toạ độ tuyệt đối.
    private var centers: [CGPoint] {
        var y = Metrics.firstCenterY
        return nodes.enumerated().map { index, node in
            if node.state == .current, startTitle != nil { y += Metrics.bubbleGap }
            let point = CGPoint(x: Metrics.xFractions[index % Metrics.xFractions.count], y: y)
            y += Metrics.step
            return point
        }
    }

    private var height: CGFloat {
        (centers.last?.y ?? 0) + Metrics.bottomInset
    }

    var body: some View {
        let points = centers
        let walked = currentIndex ?? (nodes.last?.state == .done ? nodes.count - 1 : 0)
        let radii = nodes.map { LessonNode.ringRadius(kind: $0.kind, state: $0.state) + Metrics.trailGap }
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack(alignment: .topLeading) {
                LessonTrail(points: points, radii: radii, segments: walked..<max(points.count - 1, walked))
                    .stroke(Color.sho.borderSubtle, style: Metrics.trailStyle)
                LessonTrail(points: points, radii: radii, segments: 0..<walked)
                    .stroke(Color.sho.borderBrand.opacity(ShoOpacity.disabled), style: Metrics.trailStyle)
                ForEach(Array(nodes.enumerated()), id: \.element.id) { index, node in
                    LessonNode(glyph: node.glyph, title: node.title, kind: node.kind, state: node.state) {
                        onSelect(node.id)
                    }
                    .position(x: points[index].x * width, y: points[index].y + labelShift(node))
                }
                // Mốc cuộn vô hình đúng bằng hình nút, tâm trùng tâm nút (không tính nhãn bên dưới) →
                // `scrollTo(id, anchor: .center)` đặt **tâm nút** vào đúng giữa màn.
                ForEach(Array(nodes.enumerated()), id: \.element.id) { index, node in
                    let diameter = radii[index] * 2
                    Color.clear
                        .frame(width: diameter, height: diameter)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                        .id(node.id)
                        .modifier(CurrentAnchorTracker(isEnabled: node.state == .current, onChange: onCurrentAnchorChange))
                        .position(x: points[index].x * width, y: points[index].y)
                }
                if let index = currentIndex {
                    current(index: index, point: points[index], width: width)
                }
            }
        }
        .frame(height: height)
    }

    /// `position` đặt tâm cả khối (nút + nhãn) → đẩy xuống nửa phần nhãn để tâm nút nằm đúng trên đường.
    private func labelShift(_ node: Node) -> CGFloat {
        node.state == .current ? Metrics.labelBlockCurrent / 2 : Metrics.labelBlock / 2
    }

    @ViewBuilder
    private func current(index: Int, point: CGPoint, width: CGFloat) -> some View {
        let node = nodes[index]
        if let startTitle {
            Button { onSelect(node.id) } label: {
                StartBubble(title: startTitle, detail: startDetail)
            }
            .buttonStyle(ShoPressableButtonStyle())
            .position(x: point.x * width, y: point.y - Metrics.bubbleOffset)
        }
        // Daru đứng phía đối diện nút (nút ở giữa / phải → Daru bên trái), không che đường chấm.
        let daruX = point.x >= 0.5 ? point.x - Metrics.daruShift : point.x + Metrics.daruShift
        DarumaView(.determined, height: Metrics.daruHeight)
            .position(x: daruX * width, y: point.y)
    }

    enum Metrics {
        /// Giữa → phải → giữa → trái (tỉ lệ chiều ngang).
        static let xFractions: [CGFloat] = [0.5, 0.74, 0.5, 0.26]
        static let firstCenterY: CGFloat = 44
        static let step: CGFloat = 104
        /// Chừa chỗ cho bóng chú thích phía trên bài kế.
        static let bubbleGap: CGFloat = 64
        static let bubbleOffset: CGFloat = 76
        static let bottomInset: CGFloat = 64
        /// Chiều cao nhãn + khoảng cách dưới nút (uiCaption 16 + đệm 4 + khoảng 6).
        static let labelBlock: CGFloat = 26
        static let labelBlockCurrent: CGFloat = 32
        static let daruHeight: CGFloat = 64
        static let daruShift: CGFloat = 0.3
        static let trailStyle = StrokeStyle(lineWidth: 4, lineCap: .round, dash: [1, 11])
        /// Khoảng hở giữa mép nút và đầu đường chấm.
        static let trailGap: CGFloat = 4
        /// Coi bài kế là "đang thấy" khi ≥ 50% nút nằm trong màn.
        static let visibleThreshold: Double = 0.5
    }
}

/// Theo dõi mốc của bài kế: tâm nút trên màn (`.global`) + còn thấy ≥ 50% trong vùng cuộn hay không.
private struct CurrentAnchorTracker: ViewModifier {
    let isEnabled: Bool
    let onChange: (LessonPathView.CurrentAnchor) -> Void

    @State private var anchor = LessonPathView.CurrentAnchor(midY: 0, isVisible: true)

    func body(content: Content) -> some View {
        if isEnabled {
            content
                .onScrollVisibilityChange(threshold: LessonPathView.Metrics.visibleThreshold) { visible in
                    anchor.isVisible = visible
                    onChange(anchor)
                }
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).midY } action: { midY in
                    anchor.midY = midY
                    onChange(anchor)
                }
        } else {
            content
        }
    }
}

/// Đường chấm nối các nút: rời nút **từ cạnh bên** (phía nút kế) theo phương ngang rồi cong xuống, vào nút kế
/// **từ đỉnh** — nên không đi qua nhãn tên bài nằm dưới mỗi nút. `points.x` là tỉ lệ chiều ngang;
/// `radii` = bán kính vòng ngoài của từng nút (+ khe hở).
struct LessonTrail: Shape {
    let points: [CGPoint]
    let radii: [CGFloat]
    /// Các đoạn cần vẽ (đoạn i nối điểm i → i + 1).
    let segments: Range<Int>

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard points.count > 1, radii.count == points.count else { return path }
        let scaled = points.map { CGPoint(x: $0.x * rect.width, y: $0.y) }
        for index in segments where index + 1 < scaled.count {
            let center = scaled[index]
            let next = scaled[index + 1]
            let direction: CGFloat = next.x >= center.x ? 1 : -1
            let start = CGPoint(x: center.x + direction * radii[index], y: center.y)
            let end = CGPoint(x: next.x, y: next.y - radii[index + 1])
            path.move(to: start)
            path.addQuadCurve(to: end, control: CGPoint(x: next.x, y: center.y))
        }
        return path
    }
}

/// Bóng chú thích trên bài kế: Paper viền Line bo `Radius.md`, đuôi nhọn chỉ xuống nút.
private struct StartBubble: View {
    let title: Text
    let detail: Text?

    var body: some View {
        VStack(spacing: Spacing.xxxs) {
            title
                .shoTextStyle(.uiCalloutBold)
                .foregroundStyle(Color.sho.textPrimary)
            if let detail {
                detail
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(Color.sho.textSecondary)
            }
        }
        .lineLimit(1)
        .fixedSize()
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, Spacing.xs)
        .background {
            RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                .fill(Color.sho.bgSurface)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(Color.sho.bgSurface)
                        .frame(width: Metrics.tail, height: Metrics.tail)
                        .rotationEffect(.degrees(45))
                        .offset(y: Metrics.tail / 2)
                }
        }
        .compositingGroup()
        .shoShadow(.raised)
        .padding(.bottom, Metrics.tail / 2)
    }

    private enum Metrics {
        static let tail: CGFloat = 12
    }
}

#Preview {
    ScrollView {
        LessonPathView(
            nodes: [
                .init(id: "1", glyph: "一", title: "Greetings", kind: .lesson, state: .done),
                .init(id: "2", glyph: "二", title: "Introducing yourself", kind: .lesson, state: .done),
                .init(id: "cp", glyph: "関", title: "Checkpoint", kind: .checkpoint, state: .done),
                .init(id: "3", glyph: "三", title: "Time & days", kind: .lesson, state: .current),
                .init(id: "4", glyph: "四", title: "Shopping", kind: .lesson, state: .locked),
                .init(id: "t", glyph: "試", title: "Chapter test", kind: .chapterTest, state: .locked),
            ],
            startTitle: Text(verbatim: "Start · Lesson 3"), startDetail: Text(verbatim: "6 steps · about 8 min")
        ) { _ in }
        .padding(.horizontal, Spacing.screen)
    }
    .shoScreenBackground()
}
