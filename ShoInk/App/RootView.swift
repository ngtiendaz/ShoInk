import SwiftUI

/// Chưa đăng nhập → Sign in; đã đăng nhập → MainTabView.
struct RootView: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        Group {
            switch container.appState.phase {
            case .launching:
                Color.sho.bgApp.ignoresSafeArea()
            case .signedOut:
                ScreenFactory.signIn(container: container)
            case .signedIn:
                MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: container.appState.phase)
        .task {
            await container.appState.restore(using: container.auth)
            #if DEBUG
                await DebugLaunch.apply(to: container)
            #endif
        }
        .onChange(of: container.appState.phase) { _, phase in
            if phase == .signedOut { container.router.reset() }
        }
    }
}

#Preview {
    RootView().environment(AppContainer.preview)
}
