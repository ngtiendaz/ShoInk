import Foundation
import Observation

/// Notebook › By topic › See all: mọi bộ từ theo chủ đề, "x / y known" theo `WordMasteryRules`.
/// Chạm một chủ đề → màn bộ từ (push trong stack Notebook).
@Observable
@MainActor
final class TopicListViewModel {
    enum ViewState {
        case loading
        case loaded([NotebookViewModel.TopicItem])
        case failed(AppError)
    }

    private(set) var state: ViewState = .loading

    private let reviews: any ReviewRepository
    private let learn: any LearnRepository
    private let router: Router

    init(reviews: any ReviewRepository, learn: any LearnRepository, router: Router) {
        self.reviews = reviews
        self.learn = learn
        self.router = router
    }

    func load() async {
        if case .failed = state { state = .loading }
        do {
            let known = WordMasteryRules.knownWordIds(cards: try await reviews.allCards())
            state = .loaded(NotebookViewModel.topics(from: try await learn.decks(), knownWordIds: known))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func open(_ topic: NotebookViewModel.TopicItem) {
        router.push(.deck(id: topic.id))
    }

    func back() {
        router.pop()
    }
}
