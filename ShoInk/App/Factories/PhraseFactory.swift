import SwiftUI

// Owner: B6 (Copy the phrase + copy journal entry by hand).
extension ScreenFactory {
    static func phrase(id: Phrase.ID, container: AppContainer) -> some View {
        PhraseView(viewModel: phraseViewModel(source: .phrase(id), container: container))
    }

    static func journalCopy(entryId: JournalEntry.ID, container: AppContainer) -> some View {
        PhraseView(viewModel: phraseViewModel(source: .journalEntry(entryId), container: container))
    }

    private static func phraseViewModel(source: CopySource, container: AppContainer) -> PhraseViewModel {
        PhraseViewModel(
            source: source, phrases: container.phrases, journal: container.journal, words: container.words,
            sessions: container.sessions, speech: container.speech, router: container.router,
            now: container.clock.now)
    }
}
