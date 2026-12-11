import Lottie
import SwiftUI

/// Daruma thức, quyết tâm, ôm sách (Lottie `Resources/Animations/DarumaAwake.json`, khung 240×180 — cùng khung và vị trí với `DarumaSleepingView`, 4s lặp):
/// Daruma đứng yên; mắt liếc trái → phải → lên; lông mày nhướng / cau nhẹ theo ánh nhìn;
/// ngôi sao vàng nhấp nhô lên xuống và lấp lánh. Reduce Motion → khung 0. Trang trí, ẩn với VoiceOver.
struct DarumaAwakeView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        LottieView(animation: .named(Metrics.animationName))
            .resizable()
            .playbackMode(
                reduceMotion
                    ? .paused(at: .frame(0))
                    : .playing(.fromProgress(0, toProgress: 1, loopMode: .loop)))
            .aspectRatio(Metrics.aspectRatio, contentMode: .fit)
            .accessibilityHidden(true)
    }

    private enum Metrics {
        static let animationName = "DarumaAwake"
        static let aspectRatio: CGFloat = 240.0 / 180.0
    }
}

#Preview {
    DarumaAwakeView()
        .frame(width: 160)
        .background(Color.sho.bgSurface)
}
