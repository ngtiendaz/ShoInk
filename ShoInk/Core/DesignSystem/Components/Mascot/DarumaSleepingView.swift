import Lottie
import SwiftUI

/// Daruma nằm ngủ trên quyển sách (Lottie `Resources/Animations/DarumaSleeping.json`, khung 240×180, 3s lặp):
/// Daruma đứng yên, ba chữ "z" Ai lần lượt bay lên chéo phải, to dần rồi mờ đi.
/// Reduce Motion → dừng ở khung có hai chữ z. Trang trí, ẩn với VoiceOver.
struct DarumaSleepingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        LottieView(animation: .named(Metrics.animationName))
            .resizable()
            .playbackMode(
                reduceMotion
                    ? .paused(at: .frame(Metrics.staticFrame))
                    : .playing(.fromProgress(0, toProgress: 1, loopMode: .loop)))
            .aspectRatio(Metrics.aspectRatio, contentMode: .fit)
            .accessibilityHidden(true)
    }

    private enum Metrics {
        static let animationName = "DarumaSleeping"
        static let aspectRatio: CGFloat = 240.0 / 180.0
        static let staticFrame: AnimationFrameTime = 40
    }
}

#Preview {
    DarumaSleepingView()
        .frame(width: 120)
        .background(Color.sho.bgSurface)
}
