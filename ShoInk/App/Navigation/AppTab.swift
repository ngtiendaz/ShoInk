import SwiftUI

/// 5 tab của tab bar nổi — Daily · Learn · Notebook · Journal · Me (chốt 2026-12-04, SCREEN_FLOWS §0).
/// Ôn tập (Review) không còn là tab: là màn `Route.review` mở từ Notebook.
enum AppTab: String, CaseIterable, Hashable {
    case daily, learn, notebook, journal, me

    var title: LocalizedStringKey {
        switch self {
        case .daily: "Daily"
        case .learn: "Learn"
        case .notebook: "Notebook"
        case .journal: "Journal"
        case .me: "Me"
        }
    }

    var icon: ShoIcon {
        switch self {
        case .daily: .tabDaily
        case .learn: .tabLearn
        case .notebook: .tabNotebook
        case .journal: .tabJournal
        case .me: .tabMe
        }
    }
}
