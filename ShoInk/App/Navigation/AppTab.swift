import SwiftUI

/// 5 tab của tab bar nổi.
enum AppTab: String, CaseIterable, Hashable {
    case today, review, journal, notebook, me

    var title: LocalizedStringKey {
        switch self {
        case .today: "Today"
        case .review: "Review"
        case .journal: "Journal"
        case .notebook: "Notebook"
        case .me: "Me"
        }
    }

    var icon: ShoIcon {
        switch self {
        case .today: .tabToday
        case .review: .tabReview
        case .journal: .tabJournal
        case .notebook: .tabNotebook
        case .me: .tabMe
        }
    }
}
