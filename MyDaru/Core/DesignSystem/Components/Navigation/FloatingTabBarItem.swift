import SwiftUI

/// Một mục của `FloatingTabBar`: icon thường, hoặc **nút Daruma nổi** (tab AI ở giữa — 2026-12-10).
struct FloatingTabBarItem<Tab: Hashable>: Identifiable {
    enum Glyph {
        case icon(ShoIcon)
        case mascot(DarumaMood)
    }

    let tab: Tab
    let title: LocalizedStringKey
    let glyph: Glyph

    var id: Tab { tab }

    init(tab: Tab, title: LocalizedStringKey, icon: ShoIcon) {
        self.tab = tab
        self.title = title
        self.glyph = .icon(icon)
    }

    init(tab: Tab, title: LocalizedStringKey, mascot: DarumaMood) {
        self.tab = tab
        self.title = title
        self.glyph = .mascot(mascot)
    }
}
