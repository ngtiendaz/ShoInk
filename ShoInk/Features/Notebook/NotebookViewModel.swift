import Foundation
import Observation

/// 5 · Notebook — tra từ (gõ tiếng Anh → từ tiếng Nhật) và ba mục chọn bằng thẻ số liệu:
/// từ đã lưu (đến hạn ôn + mọi từ, chip learning/known), ký tự đã gặp, câu đã chép.
/// Chạm từ / ký tự → bottom sheet chi tiết; chạm câu → màn chép câu. Lịch con dấu đã chuyển sang Daily (2026-12-04).
/// Ôn tập (Review) mở từ đây — `reviewNow`.
@Observable
@MainActor
final class NotebookViewModel {
    enum Section: Hashable, CaseIterable {
        case words, characters, phrases
    }

    struct DueWord: Identifiable, Hashable {
        let id: ReviewCard.ID
        let wordId: Word.ID
        let kanji: String
        let kana: String
        let meaning: String
        /// Số ngày đã quá hạn (0 = đến hạn hôm nay).
        let overdueDays: Int

        /// "today", "yesterday", "3 days ago" — qua String Catalog (plural cho "%lld days ago").
        var dueLabel: LocalizedStringResource {
            switch overdueDays {
            case 0: LocalizedStringResource("today", comment: "Notebook due label: card is due today")
            case 1: LocalizedStringResource("yesterday", comment: "Notebook due label: card was due yesterday")
            default:
                LocalizedStringResource("\(overdueDays) days ago", comment: "Notebook due label: days overdue")
            }
        }
    }

    struct CharacterItem: Identifiable, Hashable {
        var id: String { character }
        let character: String
        /// Nghĩa ngắn ("tree", "kana").
        let meaning: String
        let strokeCount: Int
        /// Từ mới nhất có chứa ký tự này — mở khi chạm vào ô.
        let wordId: Word.ID
    }

    struct PhraseItem: Identifiable {
        let id: Phrase.ID
        let text: String
        let reading: String
        let meaning: String
        let kind: LocalizedStringResource
    }

    struct Content {
        /// Mọi từ đã lưu, mới thêm trước.
        let words: [NotebookWordItem]
        let characters: [CharacterItem]
        let phrases: [PhraseItem]
        let dueWords: [DueWord]
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    enum SearchState: Equatable {
        /// Ô tìm kiếm trống → hiện nội dung Notebook.
        case idle
        case searching
        case results([NotebookWordItem])
        case failed
    }

    /// Số kết quả tìm kiếm tối đa.
    static let searchLimit = 30
    /// Chờ người dùng ngừng gõ rồi mới tra.
    static let searchDebounce: Duration = .milliseconds(200)

    private(set) var state: ViewState = .loading
    private(set) var search: SearchState = .idle
    var section: Section = .words
    var query = "" {
        didSet {
            guard query != oldValue else { return }
            scheduleSearch()
        }
    }
    var presentedWord: WordDetailItem?

    private let reviews: any ReviewRepository
    private let words: any WordRepository
    private let sessions: any SessionRepository
    private let phrases: any PhraseRepository
    private let router: Router
    private let calendar: Calendar
    private let now: () -> Date
    private let makeDetail: (Word.ID, @escaping (Word.ID) -> Void) -> WordDetailViewModel
    private var hasLoaded = false
    private var searchTask: Task<Void, Never>?

    init(
        reviews: any ReviewRepository,
        words: any WordRepository,
        sessions: any SessionRepository,
        phrases: any PhraseRepository,
        router: Router,
        calendar: Calendar = .current,
        now: @escaping () -> Date = { .now },
        makeDetail: @escaping (Word.ID, @escaping (Word.ID) -> Void) -> WordDetailViewModel
    ) {
        self.reviews = reviews
        self.words = words
        self.sessions = sessions
        self.phrases = phrases
        self.router = router
        self.calendar = calendar
        self.now = now
        self.makeDetail = makeDetail
    }

    var isTabSelected: Bool { router.selectedTab == .notebook }

    // MARK: - Actions

    /// Tải lần đầu và mỗi khi tab Notebook được chọn lại (số liệu đổi sau phiên học).
    func appear() async {
        guard !hasLoaded || isTabSelected else { return }
        await load()
    }

    func load() async {
        hasLoaded = true
        if case .failed = state { state = .loading }
        do {
            let now = now()
            // Mới thêm trước.
            let cards = try await reviews.allCards().sorted { $0.addedAt > $1.addedAt }
            let dueCards = try await reviews.dueCards(on: now)

            let wordIds = Array(Set(cards.map(\.wordId)).union(dueCards.map(\.wordId)))
            let cardWords = try await words.words(ids: wordIds)
            let wordsById = Dictionary(cardWords.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

            let savedWords = cards.compactMap { card in
                wordsById[card.wordId].map { NotebookWordItem(word: $0, status: NotebookWordItem.Status(card: card)) }
            }

            state = .loaded(
                Content(
                    words: savedWords,
                    characters: try await characterItems(cards: cards, wordsById: wordsById),
                    phrases: try await phraseItems(on: now),
                    dueWords: dueCards.compactMap { card in
                        guard let word = wordsById[card.wordId] else { return nil }
                        return DueWord(
                            id: card.id, wordId: word.id, kanji: word.written, kana: word.reading,
                            meaning: word.meanings.joined, overdueDays: overdueDays(for: card.dueAt, now: now))
                    }))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func select(_ section: Section) {
        self.section = section
    }

    /// Mở màn ôn tập trong stack Notebook (Review không còn là tab).
    func reviewNow() {
        router.push(.review)
    }

    func open(_ item: NotebookWordItem) {
        presentedWord = WordDetailItem(id: item.id)
    }

    func open(_ due: DueWord) {
        presentedWord = WordDetailItem(id: due.wordId)
    }

    func open(_ character: CharacterItem) {
        presentedWord = WordDetailItem(id: character.wordId)
    }

    func open(_ phrase: PhraseItem) {
        router.push(.phrase(id: phrase.id))
    }

    func clearSearch() {
        query = ""
    }

    func detailViewModel(for item: WordDetailItem) -> WordDetailViewModel {
        makeDetail(item.id) { [weak self] wordId in self?.learn(wordId) }
    }

    // MARK: - Private

    /// Đóng sheet rồi mở màn luyện viết từ đó (trong stack tab Notebook).
    private func learn(_ wordId: Word.ID) {
        presentedWord = nil
        router.push(.writing(wordId: wordId))
    }

    /// Các ký tự (không trùng) của những từ đã lưu, theo thứ tự từ mới thêm trước.
    private func characterItems(cards: [ReviewCard], wordsById: [Word.ID: Word]) async throws -> [CharacterItem] {
        var wordIdByCharacter: [String: Word.ID] = [:]
        var ordered: [String] = []
        for card in cards {
            guard let word = wordsById[card.wordId] else { continue }
            for character in word.characters where wordIdByCharacter[character] == nil {
                wordIdByCharacter[character] = word.id
                ordered.append(character)
            }
        }
        let kanji = try await words.characters(ordered)
        return zip(ordered, kanji).map { character, info in
            let meaning: String
            switch info.kind {
            case .hiragana, .katakana:
                meaning = String(localized: "kana", comment: "Character tile caption for a hiragana/katakana character")
            case .kanji:
                meaning = info.meanings?.current?.first ?? ""
            }
            return CharacterItem(
                character: character, meaning: meaning, strokeCount: info.strokeCount,
                wordId: wordIdByCharacter[character] ?? "")
        }
    }

    /// Câu đã chép: câu hôm nay (nếu đã chép xong) rồi tới các ngày có con dấu, mới nhất trước, không trùng.
    private func phraseItems(on date: Date) async throws -> [PhraseItem] {
        let session = try await sessions.session(on: date)
        let history = try await sessions.history()
        var ids: [Phrase.ID] = []
        if session.step(.copy)?.status == .done { ids.append(session.phraseId) }
        for record in history where record.sealEarned && !ids.contains(record.phraseId) {
            ids.append(record.phraseId)
        }
        let byId = Dictionary(
            try await phrases.phrases().map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return ids.compactMap { id in
            byId[id].map {
                PhraseItem(
                    id: $0.id, text: $0.text, reading: $0.reading, meaning: $0.meanings.joined, kind: $0.kind.title)
            }
        }
    }

    private func scheduleSearch() {
        searchTask?.cancel()
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            search = .idle
            return
        }
        if case .results = search {} else { search = .searching }
        searchTask = Task { [weak self] in
            try? await Task.sleep(for: Self.searchDebounce)
            guard !Task.isCancelled else { return }
            await self?.runSearch(text)
        }
    }

    private func runSearch(_ text: String) async {
        do {
            let found = try await words.search(text, limit: Self.searchLimit)
            let cards = try await reviews.allCards()
            guard !Task.isCancelled else { return }
            let cardsByWord = Dictionary(cards.map { ($0.wordId, $0) }, uniquingKeysWith: { first, _ in first })
            search = .results(
                found.map { word in
                    NotebookWordItem(word: word, status: cardsByWord[word.id].map(NotebookWordItem.Status.init(card:)))
                })
        } catch {
            guard !Task.isCancelled else { return }
            search = .failed
        }
    }

    /// Số ngày đã quá hạn tính theo ngày lịch (thẻ đến hạn hôm nay hoặc sớm hơn → ≥ 0).
    private func overdueDays(for dueAt: Date, now: Date) -> Int {
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: dueAt), to: calendar.startOfDay(for: now)
        ).day ?? 0
        return max(days, 0)
    }
}
