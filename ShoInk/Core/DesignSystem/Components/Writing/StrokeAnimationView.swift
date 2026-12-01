import SwiftUI

/// Hoạt ảnh thứ tự nét: vẽ lần lượt từng nét mẫu bằng `trim(from:to:)` ("Play stroke animation").
///
/// Nền trong suốt — đặt chồng lên `WritingPad` (cùng khung vuông) hoặc dùng riêng.
/// Đặt `isPlaying = true` để phát từ đầu; khi xong tự đặt lại `false`. Khi không phát: hiện đủ nét.
/// Reduce Motion: không animate, hiện ngay trạng thái cuối.
///
/// ```swift
/// WritingPad(...).overlay { if vm.isDemo { StrokeAnimationView(strokes: d, isPlaying: $vm.isDemo) } }
/// ```
struct StrokeAnimationView: View {
    let strokes: [String]
    @Binding var isPlaying: Bool
    let strokeDuration: Double
    let pauseBetweenStrokes: Double
    let inkColor: Color
    let activeColor: Color

    @State private var progress: [CGFloat] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - strokes: path SVG `d` (hệ 109) theo thứ tự nét.
    ///   - strokeDuration: thời gian vẽ mỗi nét (giây).
    ///   - pauseBetweenStrokes: nghỉ giữa các nét (giây).
    ///   - inkColor: màu nét đã vẽ xong.
    ///   - activeColor: màu nét đang vẽ (mặc định Shu, giống Stroke Order Tile).
    init(
        strokes: [String],
        isPlaying: Binding<Bool>,
        strokeDuration: Double = 0.6,
        pauseBetweenStrokes: Double = 0.15,
        inkColor: Color = Color.sho.textPrimary,
        activeColor: Color = Color.sho.textAccent
    ) {
        self.strokes = strokes
        self._isPlaying = isPlaying
        self.strokeDuration = strokeDuration
        self.pauseBetweenStrokes = pauseBetweenStrokes
        self.inkColor = inkColor
        self.activeColor = activeColor
    }

    private enum Metrics {
        /// Độ dày nét ≈ 4.8% cạnh — khớp mực của `WritingPad`.
        static let inkWidth: CGFloat = 0.048
    }

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            ZStack {
                ForEach(Array(strokes.enumerated()), id: \.offset) { index, d in
                    StrokeShape(d)
                        .trim(from: 0, to: progress(at: index))
                        .stroke(color(at: index), style: .shoInk(width: side * Metrics.inkWidth))
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task(id: isPlaying) {
            guard isPlaying else {
                progress = Array(repeating: 1, count: strokes.count)
                return
            }
            await play()
        }
    }

    private func progress(at index: Int) -> CGFloat {
        progress.indices.contains(index) ? progress[index] : 1
    }

    private func color(at index: Int) -> Color {
        guard isPlaying, progress.indices.contains(index) else { return inkColor }
        let isActive = progress[index] > 0 && (index == strokes.count - 1 || progress[index + 1] == 0)
        return isActive ? activeColor : inkColor
    }

    private func play() async {
        guard !reduceMotion else {
            progress = Array(repeating: 1, count: strokes.count)
            isPlaying = false
            return
        }
        progress = Array(repeating: 0, count: strokes.count)
        for index in strokes.indices {
            withAnimation(.easeInOut(duration: strokeDuration)) { progress[index] = 1 }
            do {
                try await Task.sleep(for: .seconds(strokeDuration + pauseBetweenStrokes))
            } catch {
                return  // bị huỷ (isPlaying đổi / view biến mất)
            }
        }
        isPlaying = false
    }
}

#Preview {
    @Previewable @State var isPlaying = false
    @Previewable @State var ink: [[CGPoint]] = []
    let ki = ["M16,38 L93,38", "M54,12 L54,98", "M53,40 C44,58 30,74 14,84", "M56,40 C66,58 80,72 95,82"]
    VStack(spacing: Spacing.xl) {
        WritingPad(character: "木", referenceStrokes: ki, mode: .free, strokes: $ink)
            .overlay { StrokeAnimationView(strokes: ki, isPlaying: $isPlaying) }
        Button { isPlaying = true } label: {
            ShoIconView(.play, filled: isPlaying)
        }
        .accessibilityLabel(Text("Play stroke animation"))
    }
    .padding(Spacing.screen)
    .background(Color.sho.bgApp)
}
