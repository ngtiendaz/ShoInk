import SwiftUI

/// Một mục của `FloatingTabBar`.
struct FloatingTabBarItem<Tab: Hashable>: Identifiable {
    let tab: Tab
    let title: LocalizedStringKey
    let icon: ShoIcon

    var id: Tab { tab }

    init(tab: Tab, title: LocalizedStringKey, icon: ShoIcon) {
        self.tab = tab
        self.title = title
        self.icon = icon
    }
}
