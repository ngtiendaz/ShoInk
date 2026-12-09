import Lottie
import SwiftUI

/// Splash — chạy ngay sau launch screen của hệ thống (cùng nền Ai nên không bị chớp):
/// Daruma to ở góc dưới màn hình, liếc mắt trái ↔ phải, nhìn lên mặt trời Shu, nhún rồi bật nhảy về phía mặt trời,
/// thu nhỏ và biến mất khi chạm tới; mặt trời nảy nhẹ (`Resources/Animations/ShoInkSplashDaruma.json`, Lottie, 2,5s).
/// Khung Lottie 780×1300 (tỉ lệ 3:5), rộng bằng màn hình, bám đáy màn hình — phần đáy Daruma bị cắt như app icon.
/// Chạy xong gọi `onFinish`; RootView quyết định vào Daily hay Sign in.
/// Reduce Motion: hiện khung Daruma đang nhìn mặt trời một lúc ngắn rồi gọi `onFinish`.
/// Bản cũ (nét bút Ai + mặt trời, nền trắng) vẫn giữ ở `ShoInkSplash.json`.
struct SplashView: View {
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                Color.sho.bgSplash
                animation
                    .frame(
                        width: proxy.size.width,
                        height: proxy.size.width / Metrics.aspectRatio
                    )
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .bottom)
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "ShoInk"))
        .task {
            guard reduceMotion else { return }
            try? await Task.sleep(for: Metrics.staticHold)
            onFinish()
        }
    }

    private var animation: some View {
        LottieView(animation: .named(Metrics.animationName))
            .resizable()
            .playbackMode(
                reduceMotion
                    ? .paused(at: .frame(Metrics.staticFrame))
                    : .playing(.toProgress(1, loopMode: .playOnce))
            )
            .animationDidFinish { _ in
                guard !reduceMotion else { return }
                Task {
                    // Giữ khung cuối (chỉ còn mặt trời) một nhịp trước khi chuyển màn.
                    try? await Task.sleep(for: Metrics.finalHold)
                    onFinish()
                }
            }
    }
}

private enum Metrics {
    static let animationName = "ShoInkSplashDaruma"
    /// Tỉ lệ khung Lottie 780 × 1300.
    static let aspectRatio: CGFloat = 780.0 / 1300.0
    /// Khung Daruma đứng yên, mắt nhìn về mặt trời (dùng khi bật Reduce Motion).
    static let staticFrame: AnimationFrameTime = 76
    static let finalHold: Duration = .milliseconds(150)
    static let staticHold: Duration = .milliseconds(700)
}

#Preview {
    SplashView {}
}
