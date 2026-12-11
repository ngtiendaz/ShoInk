import Lottie
import SwiftUI

/// Daru nhìn quanh (Lottie `Resources/Animations/DarumaLookAround.json`, dựng từ ảnh `daruma-front` — đứng thẳng,
/// nhìn ra màn hình; khung 300×273 như ảnh gốc, khung 0 = y hệt ảnh tĩnh; 20s lặp,
/// sinh bằng `tools/dev/gen_daru_look_around.py`): 10s đầu chỉ nhìn thẳng và thỉnh thoảng chớp mắt; sau đó mới
/// chầm chậm liếc quanh một lượt (trái → chéo trái lên → lên → phải → chéo phải xuống → về giữa; tròng không bị
/// khung mắt cắt nên mắt luôn tròn),
/// lông mày nhướng / nghiêng theo ánh nhìn. Dùng cho nút Daru nổi trên tab bar.
/// Cao `height`, rộng tự theo khung. Reduce Motion → khung 0 (nhìn thẳng). Trang trí, ẩn với VoiceOver.
struct DarumaLookAroundView: View {
    let height: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(height: CGFloat) {
        self.height = height
    }

    var body: some View {
        LottieView(animation: .named(Metrics.animationName))
            .resizable()
            .playbackMode(
                reduceMotion
                    ? .paused(at: .frame(0))
                    : .playing(.fromProgress(0, toProgress: 1, loopMode: .loop)))
            .aspectRatio(Metrics.aspectRatio, contentMode: .fit)
            .frame(height: height)
            .shoShadow(.mascot)
            .accessibilityHidden(true)
    }

    private enum Metrics {
        static let animationName = "DarumaLookAround"
        static let aspectRatio: CGFloat = 300.0 / 273.0
    }
}

#Preview {
    DarumaLookAroundView(height: 160)
        .padding()
        .background(Color.sho.bgSurface)
}
