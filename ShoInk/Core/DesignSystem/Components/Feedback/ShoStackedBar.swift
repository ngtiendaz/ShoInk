import SwiftUI

/// Thanh chồng nhiều đoạn (capsule cao 8, khe 2 giữa các đoạn) — tỉ lệ các nhóm, vd. Notebook
/// Known · Learning · Tricky · Saved only. Đoạn có giá trị 0 bị bỏ; tổng 0 → chỉ còn track.
/// Chỉ để nhìn (ẩn với VoiceOver): con số đọc ở các ô bên dưới.
struct ShoStackedBar: View {
    struct Segment: Identifiable {
        let id: String
        let value: Int
        let color: Color
    }

    let segments: [Segment]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var visible: [Segment] { segments.filter { $0.value > 0 } }
    private var total: Int { visible.reduce(0) { $0 + $1.value } }

    var body: some View {
        GeometryReader { proxy in
            let gaps = CGFloat(max(visible.count - 1, 0)) * Metrics.gap
            let width = max(proxy.size.width - gaps, 0)
            HStack(spacing: Metrics.gap) {
                ForEach(visible) { segment in
                    Rectangle()
                        .fill(segment.color)
                        .frame(width: total > 0 ? width * CGFloat(segment.value) / CGFloat(total) : 0)
                }
            }
        }
        .frame(height: Metrics.height)
        .background(Color.sho.bgTrack)
        .clipShape(Capsule())
        .animation(reduceMotion ? nil : .easeInOut(duration: Metrics.animationDuration), value: segments.map(\.value))
        .accessibilityHidden(true)
    }

    private enum Metrics {
        static let height: CGFloat = 8
        static let gap: CGFloat = 2
        static let animationDuration: Double = 0.3
    }
}

#Preview {
    VStack(spacing: Spacing.xl) {
        ShoStackedBar(segments: [
            .init(id: "known", value: 44, color: Color.sho.dataKnown),
            .init(id: "learning", value: 49, color: Color.sho.dataLearning),
            .init(id: "tricky", value: 9, color: Color.sho.dataTricky),
            .init(id: "saved", value: 26, color: Color.sho.dataSavedOnly),
        ])
        ShoStackedBar(segments: [])
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
