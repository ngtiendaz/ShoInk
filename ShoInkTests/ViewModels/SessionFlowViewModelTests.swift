import Foundation
import SwiftUI
import Testing

@testable import ShoInk

/// Luồng phiên ngày qua các ViewModel, dữ liệu giả `AppContainer.preview`
/// (MockData: New word + Write xong, Copy đang làm ở chữ thứ 4/6, có thẻ đến hạn).
/// Phiên 3 bước New word → Write → Copy; Review độc lập, mở từ Notebook.
struct SessionFlowViewModelTests {
    private let container = AppContainer.preview

    private var router: Router { container.router }

    private func session() async throws -> DailySession {
        try await container.sessions.session(on: .now)
    }

    // MARK: Daily

    private func dailyViewModel() -> DailyViewModel {
        DailyViewModel(
            words: container.words, phrases: container.phrases,
            sessions: container.sessions, learn: container.learn, settings: container.settings, router: router)
    }

    @Test func dailyContinueOpensNextUnfinishedStep() async throws {
        let viewModel = dailyViewModel()
        await viewModel.load()
        guard case .loaded(let content) = viewModel.state else {
            Issue.record("Daily did not load")
            return
        }
        #expect(content.continueTitle?.key == "Continue: Copy")
        viewModel.continueSession()
        let phraseId = try await session().phraseId
        #expect(router.selectedTab == .daily)
        #expect(router.path(for: .daily).wrappedValue == [.phrase(id: phraseId)])
    }

    @Test func dailyHidesContinueWhenSessionComplete() async throws {
        try await container.sessions.updateStep(.copy, status: .done, progress: nil, on: .now)
        let viewModel = dailyViewModel()
        await viewModel.load()
        guard case .loaded(let content) = viewModel.state else {
            Issue.record("Daily did not load")
            return
        }
        #expect(content.continueTitle == nil)
        viewModel.continueSession()
        #expect(router.isSessionCompletePresented)
    }

    @Test func dailyCardsStayHiddenUntilTheirStepStarts() async throws {
        // Đưa bước Copy về "chưa làm": thẻ câu úp; New word đã xong → thẻ từ mở sẵn.
        try await container.sessions.updateStep(.copy, status: .notStarted, progress: nil, on: .now)
        let viewModel = dailyViewModel()
        await viewModel.load()
        #expect(viewModel.isWordRevealed)
        #expect(!viewModel.isPhraseRevealed)
        viewModel.revealPhrase()
        #expect(viewModel.isPhraseRevealed)
        // Tải lại (quay về tab) không úp lại thẻ đã lật.
        await viewModel.load()
        #expect(viewModel.isPhraseRevealed)
    }

    // MARK: Copy the phrase

    private func phraseViewModel() async throws -> PhraseViewModel {
        PhraseViewModel(
            source: .phrase(try await session().phraseId), phrases: container.phrases, journal: container.journal,
            words: container.words, sessions: container.sessions, speech: container.speech, router: router)
    }

    /// Bấm Next tới khi chép xong câu (tối đa 20 lần).
    private func copyToEnd(_ viewModel: PhraseViewModel) async {
        for _ in 0..<20 where viewModel.completion == nil {
            await viewModel.nextCharacter()
        }
    }

    @Test func copyingTodaysPhraseCompletesSessionAndEarnsSeal() async throws {
        let viewModel = try await phraseViewModel()
        await viewModel.load()
        await copyToEnd(viewModel)
        // Copy là bước cuối: không còn chuyển sang Review.
        #expect(viewModel.completion == .todaysPhrase(next: nil))
        // Con dấu đã được ghi ngay khi xong bước cuối — kể cả khi người dùng bấm "Back to Daily".
        let history = try await container.sessions.history()
        let today = try #require(history.first)
        #expect(Calendar.current.isDateInToday(today.date))
        #expect(today.sealEarned)
        viewModel.continueSession()
        #expect(router.isSessionCompletePresented)
        #expect(router.isAtRoot(.daily))
    }

    @Test func backToDailyPopsDailyStack() async throws {
        let viewModel = try await phraseViewModel()
        router.open(.phrase(id: try await session().phraseId), in: .daily)
        viewModel.backToDaily()
        #expect(router.isAtRoot(.daily))
    }

    // MARK: Writing

    @Test func finishingTodaysWordSkipsToNextUnfinishedStep() async throws {
        let wordId = try await session().wordId
        let phraseId = try await session().phraseId
        router.open(.word(id: wordId), in: .daily)
        router.push(.writing(wordId: wordId))
        let viewModel = WritingViewModel(wordId: wordId, words: container.words, sessions: container.sessions, router: router)
        await viewModel.load()
        // Mỗi ký tự 3 lần; dừng khi đã điều hướng đi.
        for _ in 0..<60 where router.path(for: .daily).wrappedValue.last == .writing(wordId: wordId) {
            await viewModel.next()
        }
        #expect(router.path(for: .daily).wrappedValue == [.phrase(id: phraseId)])
    }

    // MARK: Review (độc lập, từ Notebook)

    private func reviewViewModel() -> ReviewViewModel {
        ReviewViewModel(reviews: container.reviews, words: container.words, sessions: container.sessions, router: router)
    }

    /// Ôn hết thẻ đến hạn (Show answer → Good).
    private func reviewAll(_ viewModel: ReviewViewModel) async {
        for _ in 0..<50 where viewModel.isInSession {
            viewModel.reveal()
            await viewModel.rate(.good)
        }
    }

    @Test func reviewFromNotebookDoesNotTouchDailySession() async throws {
        let stepsBefore = try await session().steps
        router.open(.review, in: .notebook)
        let viewModel = reviewViewModel()
        await viewModel.load()
        await reviewAll(viewModel)
        guard case .finished(let wordsReviewed) = viewModel.phase else {
            Issue.record("Review did not finish")
            return
        }
        #expect(wordsReviewed > 0)
        #expect(try await session().steps == stepsBefore)
        #expect(!router.isSessionCompletePresented)
        #expect(router.selectedTab == .notebook)
        viewModel.close()
        #expect(router.isAtRoot(.notebook))
    }

    // MARK: Session complete

    @Test func sessionCompleteIsReadOnlyAndDismisses() async throws {
        let historyBefore = try await container.sessions.history()
        router.isSessionCompletePresented = true
        let viewModel = SessionCompleteViewModel(sessions: container.sessions, reviews: container.reviews, router: router)
        await viewModel.load()
        let historyAfter = try await container.sessions.history()
        #expect(historyAfter == historyBefore)
        viewModel.writeJournalEntry()
        #expect(!router.isSessionCompletePresented)
        #expect(router.path(for: .journal).wrappedValue == [.journalNew])
    }
}
