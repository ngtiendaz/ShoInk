import Foundation
import SwiftUI
import Testing

@testable import ShoInk

/// `Router.continueSession` — đi tới bước chưa xong kế tiếp của phiên 3 bước (SCREEN_FLOWS §0, §7 #2–#5).
/// Review không thuộc phiên: mở riêng từ Notebook.
struct RouterSessionTests {
    private static func session(done: Set<DailySession.StepKind>) -> DailySession {
        DailySession(
            date: .now, wordId: "w", phraseId: "p",
            steps: DailySession.StepKind.allCases.map {
                DailySession.Step(kind: $0, status: done.contains($0) ? .done : .notStarted, progress: nil, total: nil)
            },
            minutesSoFar: 0, charactersWritten: 0, wordsReviewed: 0, strokeAccuracy: nil)
    }

    @Test func newWordOpensWordInDaily() {
        let router = Router()
        router.selectedTab = .notebook
        router.continueSession(Self.session(done: []))
        #expect(router.selectedTab == .daily)
        #expect(router.path(for: .daily).wrappedValue == [.word(id: "w")])
    }

    @Test func writeOpensWritingAboveWord() {
        let router = Router()
        router.continueSession(Self.session(done: [.newWord]))
        #expect(router.path(for: .daily).wrappedValue == [.word(id: "w"), .writing(wordId: "w")])
    }

    @Test func copyReplacesDailyStackWithPhrase() {
        let router = Router()
        router.push(.word(id: "w"))
        router.push(.writing(wordId: "w"))
        router.continueSession(Self.session(done: [.newWord, .write]))
        #expect(router.selectedTab == .daily)
        #expect(router.path(for: .daily).wrappedValue == [.phrase(id: "p")])
    }

    @Test func doneStepsAreSkipped() {
        // Câu đã chép trước → viết xong là đủ 3 bước: không chép lại câu, mở Session complete.
        let router = Router()
        router.push(.writing(wordId: "w"))
        router.continueSession(Self.session(done: [.newWord, .write, .copy]))
        #expect(router.isSessionCompletePresented)
        #expect(router.isAtRoot(.daily))
    }

    @Test func completeSessionPresentsSessionComplete() {
        let router = Router()
        router.selectedTab = .notebook
        router.continueSession(Self.session(done: Set(DailySession.StepKind.allCases)))
        #expect(router.isSessionCompletePresented)
        #expect(router.selectedTab == .daily)
        #expect(router.isAtRoot(.daily))
    }

    @Test func justCompletedSessionCelebratesStreakFirst() {
        let router = Router()
        router.continueSession(Self.session(done: Set(DailySession.StepKind.allCases)), celebratesStreak: true)
        #expect(router.isSessionCompletePresented)
        #expect(router.celebratesStreak)
        router.finishStreakCelebration()
        #expect(!router.celebratesStreak)
        #expect(router.isSessionCompletePresented)
    }

    @Test func reopeningSealFromDailyDoesNotCelebrate() {
        let router = Router()
        router.continueSession(Self.session(done: Set(DailySession.StepKind.allCases)))
        #expect(router.isSessionCompletePresented)
        #expect(!router.celebratesStreak)
    }

    @Test func dismissSessionCompleteClearsCelebration() {
        let router = Router()
        router.continueSession(Self.session(done: Set(DailySession.StepKind.allCases)), celebratesStreak: true)
        router.dismissSessionComplete()
        #expect(!router.celebratesStreak)
    }

    @Test func dismissSessionCompleteReturnsToDailyRoot() {
        let router = Router()
        router.open(.word(id: "w"), in: .daily)
        router.isSessionCompletePresented = true
        router.dismissSessionComplete()
        #expect(!router.isSessionCompletePresented)
        #expect(router.selectedTab == .daily)
        #expect(router.isAtRoot(.daily))
    }

    @Test func dismissSessionCompleteCanOpenAnotherTab() {
        let router = Router()
        router.isSessionCompletePresented = true
        router.dismissSessionComplete(thenOpen: .review, in: .notebook)
        #expect(!router.isSessionCompletePresented)
        #expect(router.selectedTab == .notebook)
        #expect(router.path(for: .notebook).wrappedValue == [.review])
    }

    @Test func avatarOpensMeInsideCurrentTab() {
        let router = Router()
        router.select(.learn)
        router.push(.me)
        #expect(router.selectedTab == .learn)
        #expect(router.path(for: .learn).wrappedValue == [.me])
        router.pop()
        #expect(router.isAtRoot(.learn))
    }

    @Test func continueTitleFollowsNextStep() {
        #expect(DailySession.continueTitle(for: .newWord).key == "Continue: New word")
        #expect(DailySession.continueTitle(for: .write).key == "Continue: Write")
        #expect(DailySession.continueTitle(for: .copy).key == "Continue: Copy")
        #expect(DailySession.continueTitle(for: nil).key == "See today's seal")
    }

    @Test func wordDetailOpensFromAnyTabAndLearnPushesWriting() {
        let router = Router()
        router.select(.learn)
        router.showWord("w-yama")
        #expect(router.presentedWord == WordDetailItem(id: "w-yama"))
        router.dismissWord(thenPush: .writing(wordId: "w-yama"))
        #expect(router.presentedWord == nil)
        #expect(router.path(for: .learn).wrappedValue == [.writing(wordId: "w-yama")])
        router.showWord("w-ki")
        router.dismissWord()
        #expect(router.presentedWord == nil)
    }

    @Test func sessionHasThreeStepsWithoutReview() {
        #expect(DailySession.StepKind.allCases == [.newWord, .write, .copy])
    }
}
