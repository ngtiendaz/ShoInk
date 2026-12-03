import SwiftUI

// Owner: B8 (Journal, New entry, Entry in Japanese).
extension ScreenFactory {
    static func journal(container: AppContainer) -> some View {
        JournalView(
            viewModel: JournalViewModel(journal: container.journal, router: container.router, now: container.clock.now))
    }

    static func journalNew(container: AppContainer) -> some View {
        JournalNewView(
            viewModel: JournalNewViewModel(
                journal: container.journal, settings: container.settings, router: container.router,
                now: container.clock.now))
    }

    static func journalEntry(id: JournalEntry.ID, container: AppContainer) -> some View {
        JournalEntryView(
            viewModel: JournalEntryViewModel(
                entryId: id, journal: container.journal, reviews: container.reviews, speech: container.speech,
                router: container.router))
    }
}
