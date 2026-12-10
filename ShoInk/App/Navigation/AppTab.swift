import SwiftUI

/// 5 tab của tab bar nổi — Daily · Learn · **Daru (AI, ở giữa)** · Dictionary · Notebook (pivot 2026-12-09,
/// PIVOT_PLAN §2). Me không còn là tab: avatar góc trên phải màn gốc → push `Route.me` trong stack tab đang mở.
/// Journal bỏ theo pivot (code Journal còn lại sẽ dọn ở B16).
enum AppTab: String, CaseIterable, Hashable {
    case daily, learn, ai, dictionary, notebook

    var title: LocalizedStringKey {
        switch self {
        case .daily: "Daily"
        case .learn: "Learn"
        case .ai: "Daru"
        case .dictionary: "Dictionary"
        case .notebook: "Notebook"
        }
    }

    /// Mục của tab bar: tab AI là nút Daruma nổi ở giữa, các tab khác là icon.
    var tabBarItem: FloatingTabBarItem<AppTab> {
        switch self {
        case .daily: FloatingTabBarItem(tab: self, title: title, icon: .tabDaily)
        case .learn: FloatingTabBarItem(tab: self, title: title, icon: .tabLearn)
        case .ai: FloatingTabBarItem(tab: self, title: title, mascot: .front)
        case .dictionary: FloatingTabBarItem(tab: self, title: title, icon: .tabDictionary)
        case .notebook: FloatingTabBarItem(tab: self, title: title, icon: .tabNotebook)
        }
    }
}
