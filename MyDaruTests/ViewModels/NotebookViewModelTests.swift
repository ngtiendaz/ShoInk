import Foundation
import SwiftUI
import Testing

@testable import MyDaru

@MainActor
struct NotebookViewModelTests {
    private let container = AppContainer.preview

    private func viewModel() -> NotebookViewModel {
        NotebookViewModel(
            reviews: container.reviews, words: container.words, notebooks: container.notebooks,
            learn: container.learn, router: container.router, now: container.clock.now)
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

    @Test func summarizesMockCardsByMastery() async throws {
        let viewModel = viewModel()
        await viewModel.load()
        guard case .loaded(let content) = viewModel.state else {
            Issue.record("Notebook did not load")
            return
        }
        let cards = try await container.reviews.allCards()
        let summary = content.summary
        #expect(summary.total == Set(cards.map(\.wordId)).count)
        #expect(summary.known == cards.filter(\.isKnown).count)
        #expect(summary.tricky > 0)
        #expect(summary.savedOnly == 0)
    }

    @Test func listsTopicsAndEveryJLPTLevel() async throws {
        let viewModel = viewModel()
        await viewModel.load()
        guard case .loaded(let content) = viewModel.state else {
            Issue.record("Notebook did not load")
            return
        }
        let decks = try await container.learn.decks()
        #expect(content.topics.map(\.id) == decks.map(\.id))
        #expect(content.topics.allSatisfy { $0.knownCount <= $0.wordCount })
        #expect(content.levels.map(\.level) == JLPTLevel.allCases)
        let allWords = try await container.words.allWords()
        #expect(content.levels.reduce(0) { $0 + $1.wordCount } == allWords.count)
        // Mock: N5 còn từ chưa thuộc → N5 đang học, N4 → N1 khoá.
        let current = JLPTLevel.n5
        #expect(content.levels.filter(\.isCurrent).map(\.level) == [current])
        #expect(content.levels.filter(\.isLocked).map(\.level) == JLPTLevel.allCases.filter { $0.isHarder(than: current) })
    }

    @Test func seeAllTopicsPushesTopicListInNotebookStack() {
        container.router.selectedTab = .notebook
        viewModel().openAllTopics()
        #expect(container.router.selectedTab == .notebook)
        #expect(container.router.path(for: .notebook).wrappedValue == [.topics])
    }

    @Test func topicListLoadsEveryDeck() async throws {
        let list = TopicListViewModel(reviews: container.reviews, learn: container.learn, router: container.router)
        await list.load()
        guard case .loaded(let topics) = list.state else {
            Issue.record("Topic list did not load")
            return
        }
        let decks = try await container.learn.decks()
        #expect(topics.map(\.id) == decks.map(\.id))
    }

    @Test func topicPushesDeckInNotebookStack() async throws {
        container.router.selectedTab = .notebook
        let viewModel = viewModel()
        await viewModel.load()
        guard case .loaded(let content) = viewModel.state, let topic = content.topics.first else {
            Issue.record("No topic loaded")
            return
        }
        viewModel.open(topic)
        #expect(container.router.selectedTab == .notebook)
        #expect(container.router.path(for: .notebook).wrappedValue == [.deck(id: topic.id)])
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
            reviews: container.reviews, words: container.words, notebooks: container.notebooks,
            learn: container.learn, router: container.router)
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
