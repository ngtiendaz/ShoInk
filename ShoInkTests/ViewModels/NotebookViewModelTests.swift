import Foundation
import Testing

@testable import ShoInk

@MainActor
struct NotebookViewModelTests {
    private let container = AppContainer.preview

    private func viewModel() -> NotebookViewModel {
        NotebookViewModel(
            reviews: container.reviews, words: container.words, sessions: container.sessions,
            phrases: container.phrases, notebooks: container.notebooks, router: container.router)
    }

    @Test func loadsNotebookShelf() async throws {
        let viewModel = viewModel()
        await viewModel.load()
        guard case .loaded(let content) = viewModel.state else {
            Issue.record("Notebook did not load")
            return
        }
        #expect(content.notebooks.map(\.id) == ["nb-n5", "nb-travel", "nb-anime", "nb-cooking"])
        #expect(content.notebooks.allSatisfy { $0.wordCount > 0 })
    }

    @Test func reviewTilePushesReviewInNotebookStack() async {
        container.router.selectedTab = .notebook
        let viewModel = viewModel()
        await viewModel.load()
        viewModel.reviewNow()
        #expect(container.router.selectedTab == .notebook)
        #expect(container.router.path(for: .notebook).wrappedValue == [.review])
    }

    @Test func selectingSectionChangesList() async {
        let viewModel = viewModel()
        await viewModel.load()
        #expect(viewModel.section == .words)
        viewModel.select(.characters)
        #expect(viewModel.section == .characters)
    }
}

@MainActor
struct NotebookListViewModelTests {
    private let container = AppContainer.preview

    private func viewModel(startsCreating: Bool = false) -> NotebookListViewModel {
        NotebookListViewModel(notebooks: container.notebooks, router: container.router, startsCreating: startsCreating)
    }

    @Test func seeAllAndNewTilePushNotebooks() async {
        container.router.selectedTab = .notebook
        let notebook = NotebookViewModel(
            reviews: container.reviews, words: container.words, sessions: container.sessions,
            phrases: container.phrases, notebooks: container.notebooks, router: container.router)
        notebook.openAllNotebooks()
        #expect(container.router.path(for: .notebook).wrappedValue == [.notebooks()])
        notebook.createNotebook()
        #expect(container.router.path(for: .notebook).wrappedValue.last == .notebooks(create: true))
        #expect(viewModel(startsCreating: true).isCreating)
    }

    @Test func createIsDisabledUntilNameEntered() async {
        let viewModel = viewModel()
        await viewModel.load()
        viewModel.startCreating()
        #expect(viewModel.isCreating)
        #expect(!viewModel.canCreate)
        viewModel.draft.name = "   "
        #expect(!viewModel.canCreate)
        viewModel.draft.name = "Kanji practice"
        #expect(viewModel.canCreate)
    }

    @Test func createInsertsNotebookFirstAndClosesSheet() async {
        let viewModel = viewModel()
        await viewModel.load()
        viewModel.startCreating()
        viewModel.draft = .init(name: "  Kanji practice ", cover: .moss)
        await viewModel.create()
        #expect(!viewModel.isCreating)
        guard case .loaded(let items) = viewModel.state else {
            Issue.record("List did not load")
            return
        }
        #expect(items.count == 5)
        #expect(items.first?.name == "Kanji practice")
        #expect(items.first?.japaneseName == nil)
        #expect(items.first?.cover == .moss)
        #expect(items.first?.wordCount == 0)
    }

    @Test func draftNameIsClampedToMaxLength() {
        let viewModel = viewModel()
        viewModel.draft.name = String(repeating: "a", count: 60)
        #expect(viewModel.draft.name.count == NotebookListViewModel.maxNameLength)
    }
}
