#if DEBUG
import Foundation

/// Chỉ bản DEBUG: mở thẳng một màn khi khởi động, để chụp màn hình / kiểm tra nhanh.
/// `xcrun simctl launch <device> Daz.ShoInk -ShoInkScreen word`
/// Giá trị: onboarding, signIn, daily, learn, ai, dictionary, deck, flashcards, quiz, word, writing, phrase, notebook, review,
/// sessionComplete, streak, journalNew, journalEntry, journalCopy, me, credits.
enum DebugLaunch {
    static var screen: String? {
        UserDefaults.standard.string(forKey: "ShoInkScreen")
    }

    static func apply(to container: AppContainer) async {
        guard let screen else { return }
        let router = container.router
        if screen == "onboarding" {
            try? await container.auth.signOut()
            container.appState.showOnboarding()
            return
        }
        if screen == "signIn" {
            try? await container.auth.signOut()
            container.appState.didSignOut()
            return
        }
        // Màn trong app: vào thẳng trạng thái đã đăng nhập (bỏ qua `AppState.forcesOnboarding`).
        container.appState.didSignIn()
        let session = try? await container.sessions.session(on: .now)
        let firstEntry = try? await container.journal.entries().first
        switch screen {
        case "daily", "today": router.select(.daily)
        case "learn": router.select(.learn)
        case "deck": router.open(.deck(id: "d-nature"), in: .learn)
        case "flashcards": router.open(.flashcards(deckId: "d-everyday"), in: .learn)
        case "quiz": router.open(.quiz(deckId: "d-everyday"), in: .learn)
        case "review": router.open(.review, in: .notebook)
        case "ai", "daru": router.select(.ai)
        case "dictionary": router.select(.dictionary)
        case "notebook": router.select(.notebook)
        case "me": router.open(.me, in: .daily)
        case "word": session.map { router.open(.word(id: $0.wordId), in: .daily) }
        case "writing": session.map { router.open(.writing(wordId: $0.wordId), in: .daily) }
        case "phrase": session.map { router.open(.phrase(id: $0.phraseId), in: .daily) }
        case "sessionComplete": router.isSessionCompletePresented = true
        case "streak":
            // Đánh dấu đủ 3 bước hôm nay rồi mở như vừa xong bước cuối.
            for kind in DailySession.StepKind.allCases {
                _ = try? await container.sessions.updateStep(kind, status: .done, progress: nil, on: .now)
            }
            if let done = try? await container.sessions.session(on: .now) {
                router.continueSession(done, celebratesStreak: true)
            }
        // Journal không còn tab (pivot) — màn cũ mở trong stack Daily cho tới khi dọn ở B16.
        case "journalNew": router.open(.journalNew, in: .daily)
        case "journalEntry": firstEntry.map { router.open(.journalEntry(id: $0.id), in: .daily) }
        case "journalCopy": firstEntry.map { router.open(.journalCopy(entryId: $0.id), in: .daily) }
        case "credits":
            router.open(.me, in: .daily)
            router.push(.credits)
        default: break
        }
    }
}
#endif
