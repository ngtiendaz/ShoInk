import SwiftUI

/// Dựng màn hình (View + ViewModel với dependency từ `AppContainer`).
/// Mỗi feature có file `<Feature>Factory.swift` riêng trong thư mục này, khai báo `extension ScreenFactory`.
enum ScreenFactory {
    @ViewBuilder
    static func root(for tab: AppTab, container: AppContainer) -> some View {
        switch tab {
        case .daily: daily(container: container)
        case .learn: learn(container: container)
        case .ai: aiHome()
        case .dictionary: dictionary()
        case .notebook: notebook(container: container)
        }
    }

    @ViewBuilder
    static func destination(for route: Route, container: AppContainer) -> some View {
        switch route {
        case .word(let id): word(id: id, container: container)
        case .writing(let wordId): writing(wordId: wordId, container: container)
        case .phrase(let id): phrase(id: id, container: container)
        case .review: review(container: container)
        case .journalNew: journalNew(container: container)
        case .journalEntry(let id): journalEntry(id: id, container: container)
        case .journalCopy(let entryId): journalCopy(entryId: entryId, container: container)
        case .notebooks(let create): notebooks(startsCreating: create, container: container)
        case .topics: topics(container: container)
        case .deck(let id): deck(id: id, container: container)
        case .flashcards(let deckId): flashcards(deckId: deckId, container: container)
        case .quiz(let deckId): quiz(deckId: deckId, container: container)
        case .me: me(container: container)
        case .credits: credits(container: container)
        }
    }
}
