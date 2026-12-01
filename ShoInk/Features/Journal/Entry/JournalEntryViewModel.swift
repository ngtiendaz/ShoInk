import Foundation
import Observation

/// 10 · Entry in Japanese — bản dịch có furigana, chọn từ để ôn, chép tay.
@Observable
@MainActor
final class JournalEntryViewModel {
    enum ViewState {
        case loading
        case loaded(JournalEntry)
        case failed(AppError)
    }

    private(set) var state: ViewState = .loading
    private(set) var isAddingToReview = false
    /// Lỗi của một thao tác (chọn từ, thêm vào ôn tập) — màn vẫn hiện bài.
    private(set) var actionError: AppError?

    private let entryId: JournalEntry.ID
    private let journal: any JournalRepository
    private let reviews: any ReviewRepository
    private let speech: any SpeechServicing
    private let router: Router

    init(
        entryId: JournalEntry.ID,
        journal: any JournalRepository,
        reviews: any ReviewRepository,
        speech: any SpeechServicing,
        router: Router
    ) {
        self.entryId = entryId
        self.journal = journal
        self.reviews = reviews
        self.speech = speech
        self.router = router
    }

    // MARK: - Derived state

    var entry: JournalEntry? {
        if case .loaded(let entry) = state { return entry }
        return nil
    }

    var selectedCount: Int { entry?.selectedWords.count ?? 0 }

    /// Từ đã chọn có trong dữ liệu đóng gói (mới thêm được vào ôn tập), không trùng.
    var reviewableWordIds: [Word.ID] {
        var seen = Set<Word.ID>()
        return (entry?.selectedWords ?? []).compactMap(\.wordId).filter { seen.insert($0).inserted }
    }

    var isAddedToReview: Bool { entry?.addedToReview ?? false }

    var canAddToReview: Bool { !isAddedToReview && !reviewableWordIds.isEmpty && !isAddingToReview }

    // MARK: - Actions

    /// Gọi mỗi lần màn xuất hiện (quay về từ màn chép tay → có dấu 書).
    func load() async {
        if case .failed = state { state = .loading }
        do {
            state = .loaded(try await journal.entry(id: entryId))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func back() {
        speech.stop()
        router.pop()
    }

    /// Phase 1: chưa sửa được bài đã dịch → quay lại.
    func editEnglish() {
        back()
    }

    func listen() {
        guard let entry else { return }
        speech.speak(entry.tokens.map { $0.reading ?? $0.text }.joined())
    }

    func toggle(_ word: JournalWord) async {
        guard var entry else { return }
        guard let index = entry.vocabulary.firstIndex(where: { $0.id == word.id }) else { return }
        let isSelected = !entry.vocabulary[index].isSelected
        let previous = entry
        entry.vocabulary[index].isSelected = isSelected
        state = .loaded(entry)
        actionError = nil
        do {
            state = .loaded(try await journal.setWordSelected(isSelected, word: word.id, in: entryId))
        } catch {
            state = .loaded(previous)
            actionError = error as? AppError ?? .unknown
        }
    }

    func addToReview() async {
        guard canAddToReview else { return }
        isAddingToReview = true
        actionError = nil
        defer { isAddingToReview = false }
        do {
            try await reviews.addWords(reviewableWordIds, source: .journal)
            state = .loaded(try await journal.markAddedToReview(entryId))
        } catch {
            actionError = error as? AppError ?? .unknown
        }
    }

    func copyByHand() {
        speech.stop()
        router.push(.journalCopy(entryId: entryId))
    }
}
