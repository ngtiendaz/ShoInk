import SwiftUI

/// 5 tab, mỗi tab một NavigationStack riêng (giữ trạng thái khi đổi tab) + tab bar nổi.
/// Tab bar chỉ hiện ở màn gốc của tab, trừ khi màn gốc yêu cầu ẩn (`.hidesTabBar()`).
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
                if router.isAtRoot(router.selectedTab) && rootHidesTabBar[router.selectedTab] != true {
                    FloatingTabBar(selection: tabSelection, items: tabItems)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .ignoresSafeArea(.all, edges: .bottom)
        }
        .animation(.easeOut(duration: 0.2), value: router.isAtRoot(router.selectedTab))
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
        AppTab.allCases.map { FloatingTabBarItem(tab: $0, title: $0.title, icon: $0.icon) }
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
