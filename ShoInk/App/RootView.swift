import SwiftUI

/// Splash (Lottie) → lần đầu: Onboarding → Sign in; đã đăng nhập: MainTabView.
/// Splash phủ lên trên cho tới khi animation chạy xong VÀ đã khôi phục xong phiên đăng nhập.
struct RootView: View {
    @Environment(AppContainer.self) private var container
    @State private var isSplashFinished = false

    private var showsSplash: Bool {
        !isSplashFinished || container.appState.phase == .launching
    }

    var body: some View {
        ZStack {
            content
            if showsSplash {
                SplashView { isSplashFinished = true }
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showsSplash)
        // Chạm ra ngoài ô nhập ở bất kỳ màn nào → ẩn bàn phím.
        .dismissesKeyboardOnTapOutside()
        .task {
            await container.appState.restore(using: container.auth, preferences: container.preferences)
            #if DEBUG
                await DebugLaunch.apply(to: container)
            #endif
        }
        .onChange(of: container.appState.phase) { _, phase in
            if phase == .signedOut { container.router.reset() }
        }
    }

    private var content: some View {
        Group {
            switch container.appState.phase {
            case .launching:
                Color.sho.bgSplash.ignoresSafeArea()
            case .onboarding:
                ScreenFactory.onboarding(container: container)
            case .signedOut:
                ScreenFactory.signIn(container: container)
            case .signedIn:
                MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: container.appState.phase)
    }
}

#Preview {
    RootView().environment(AppContainer.preview)
}
