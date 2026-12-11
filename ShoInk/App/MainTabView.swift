import SwiftUI

/// 5 tab (Daily · Learn · Daru · Dictionary · Notebook), mỗi tab một NavigationStack riêng (giữ trạng thái khi
/// đổi tab) + tab bar nổi. Tab bar chỉ hiện ở màn gốc của tab, trừ khi màn gốc yêu cầu ẩn (`.hidesTabBar()`).
/// Avatar Me ở góc trên phải màn gốc (cùng điều kiện với tab bar) → push `Route.me` trong stack tab đang mở.
struct MainTabView: View {
    @Environment(AppContainer.self) private var container
    @State private var rootHidesTabBar: [AppTab: Bool] = [:]

    var body: some View {
        let router = container.router
        ZStack(alignment: .bottom) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                let isSelected = router.selectedTab == tab
                NavigationStack(path: router.path(for: tab)) {
                    ScreenFactory.root(for: tab, container: container)
                        .toolbar(.hidden, for: .navigationBar)
                        .navigationDestination(for: Route.self) { route in
                            ScreenFactory.destination(for: route, container: container)
                                .toolbar(.hidden, for: .navigationBar)
                        }
                }
                .onPreferenceChange(HidesTabBarKey.self) { hidden in
                    rootHidesTabBar[tab] = hidden
                }
                .opacity(isSelected ? 1 : 0)
                .allowsHitTesting(isSelected)
                .accessibilityHidden(!isSelected)
            }
        }
        // Tab bar đo từ mép dưới màn hình (28pt, như thiết kế), không cộng vùng home indicator,
        // và luôn nằm ở đáy — bỏ qua cả safe area bàn phím nên không bị đẩy lên khi gõ.
        .overlay(alignment: .bottom) {
            ZStack(alignment: .bottom) {
                Color.clear
                if showsRootChrome {
                    FloatingTabBar(selection: tabSelection, items: tabItems)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .ignoresSafeArea(.all, edges: .bottom)
        }
        .overlay(alignment: .topTrailing) {
            if showsRootChrome {
                AvatarButton { router.push(.me) }
                    .padding(.trailing, Spacing.screen - Metrics.avatarTouchInset)
                    .padding(.top, Spacing.xxs)
                    .transition(.opacity)
            }
        }
        // Theo dõi cả việc màn gốc xin ẩn tab bar (vd. Learn mở bottom sheet) để tab bar trượt ra / vào mượt
        // cùng lúc với sheet, không bật / tắt đột ngột.
        .animation(Metrics.chromeAnimation, value: showsRootChrome)
        .background(Color.sho.bgApp)
        // 7 · Session complete: toàn màn hình, mở được từ bất kỳ tab nào (Router.continueSession);
        // vừa giữ chuỗi → màn ăn mừng streak trước (SessionCompleteFlow).
        .fullScreenCover(isPresented: Bindable(router).isSessionCompletePresented) {
            SessionCompleteFlow(container: container)
        }
        // Chi tiết từ: chạm vào từ ở bất kỳ tab nào (Router.showWord). Gắn vào lớp khác với Session complete
        // vì một view chỉ trình bày được một fullScreenCover.
        .background {
            Color.clear
                .fullScreenCover(item: Bindable(router).presentedWord) { item in
                    ScreenFactory.wordDetail(id: item.id, container: container)
                }
        }
    }

    private var tabItems: [FloatingTabBarItem<AppTab>] {
        AppTab.allCases.map(\.tabBarItem)
    }

    /// Tab bar + avatar Me: chỉ ở màn gốc của tab, trừ khi màn gốc yêu cầu ẩn.
    private var showsRootChrome: Bool {
        let router = container.router
        return router.isAtRoot(router.selectedTab) && rootHidesTabBar[router.selectedTab] != true
    }

    private enum Metrics {
        /// Avatar 40 trong vùng chạm 44: lùi 2 để mép tròn thẳng lề màn hình.
        static let avatarTouchInset: CGFloat = 2
        static let chromeAnimation: Animation = .spring(response: 0.38, dampingFraction: 0.9)
    }

    /// Chạm lại tab đang mở → quay về màn gốc.
    private var tabSelection: Binding<AppTab> {
        Binding(
            get: { container.router.selectedTab },
            set: { tab in
                if tab == container.router.selectedTab {
                    container.router.popToRoot(tab)
                } else {
                    container.router.select(tab)
                }
            }
        )
    }
}

#Preview {
    let container = AppContainer.preview
    MainTabView().environment(container)
}
