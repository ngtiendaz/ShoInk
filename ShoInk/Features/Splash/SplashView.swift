import Lottie
import SwiftUI

/// Splash — chạy ngay sau launch screen của hệ thống (cùng nền trắng nên không bị chớp):
/// nét bút Ai quét ngang rồi mặt trời Shu hiện lên (`Resources/Animations/ShoInkSplash.json`, Lottie, 2s).
/// Chạy xong gọi `onFinish`; RootView quyết định vào Today hay Sign in.
/// Reduce Motion: hiện khung cuối (logo tĩnh) một lúc ngắn rồi gọi `onFinish`.
struct SplashView: View {
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Color.sho.bgSplash
                .ignoresSafeArea()
            animation
                .frame(width: Metrics.logoSize, height: Metrics.logoSize)
        }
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
                    ? .paused(at: .progress(1))
                    : .playing(.toProgress(1, loopMode: .playOnce))
            )
            .animationDidFinish { _ in
                guard !reduceMotion else { return }
                Task {
                    // Giữ logo hoàn chỉnh một nhịp trước khi chuyển màn.
                    try? await Task.sleep(for: Metrics.finalHold)
                    onFinish()
                }
            }
    }
}

private enum Metrics {
    static let animationName = "ShoInkSplash"
    /// Khung Lottie 400×400; nét bút + mặt trời chiếm khoảng 3/4 bề ngang.
    static let logoSize: CGFloat = 240
    static let finalHold: Duration = .milliseconds(250)
    static let staticHold: Duration = .milliseconds(700)
}

#Preview {
    SplashView {}
}
