import Foundation
import Observation

/// Chi tiết một từ (toàn màn hình, mở từ bất kỳ đâu qua `Router.showWord`): chữ + furigana, nghĩa, các ký tự,
/// câu ví dụ; "Learn to write" → đóng rồi luyện viết từ đó, bookmark → thêm/bỏ khỏi ôn tập, ✕ → đóng.
@Observable @MainActor
final class WordDetailViewModel {
    struct CharacterItem: Identifiable, Hashable {
        let id: Int
        let character: String
        /// Nghĩa ngắn trên ô ký tự ("tree", "kana").
        let meaning: String
        let strokeCount: Int
    }

    struct Content {
        let word: Word
        let meaning: String
        let partOfSpeech: LocalizedStringResource
        let characters: [CharacterItem]
        let example: ExampleSentence?
        let exampleTranslation: String?
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    private(set) var state: ViewState = .loading
    /// Trạng thái ôn tập hiện tại; `nil` = chưa có trong ôn tập.
    private(set) var status: NotebookWordItem.Status?
    private(set) var isUpdatingSaved = false

    let wordId: Word.ID
    private let words: any WordRepository
    private let reviews: any ReviewRepository
    private let speech: any SpeechServicing
    private let router: Router

    init(
        wordId: Word.ID, words: any WordRepository, reviews: any ReviewRepository, speech: any SpeechServicing,
        router: Router
    ) {
        self.wordId = wordId
        self.words = words
        self.reviews = reviews
        self.speech = speech
        self.router = router
    }

    var isSaved: Bool { status != nil }

    func load() async {
        if case .failed = state { state = .loading }
        do {
            let word = try await words.word(id: wordId)
            let kanji = try await words.characters(word.characters)
            try await refreshStatus()
            let example = word.examples.first
            state = .loaded(
                Content(
                    word: word,
                    meaning: Self.sentenceCase(word.meanings.joined),
                    partOfSpeech: word.partOfSpeechTitle,
                    characters: kanji.enumerated().map { Self.item(index: $0.offset, kanji: $0.element) },
                    example: example,
                    exampleTranslation: example?.translation.current))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func listen() {
        guard case .loaded(let content) = state else { return }
        speech.speak(content.word.reading)
    }

    func toggleSaved() async {
        guard !isUpdatingSaved else { return }
        isUpdatingSaved = true
        defer { isUpdatingSaved = false }
        do {
            if isSaved {
                try await reviews.removeWord(wordId)
            } else {
                try await reviews.addWords([wordId], source: .dailyWord)
            }
            try await refreshStatus()
        } catch {
            // Giữ nguyên nút nếu lỗi; nút phản ánh dữ liệu thật.
        }
    }

    /// Đóng màn chi tiết rồi mở luyện viết từ này trong stack của tab đang mở.
    func learn() {
        speech.stop()
        router.dismissWord(thenPush: .writing(wordId: wordId))
    }

    func close() {
        speech.stop()
        router.dismissWord()
    }

    // MARK: Helpers

    private func refreshStatus() async throws {
        let card = try await reviews.allCards().first { $0.wordId == wordId }
        status = card.map(NotebookWordItem.Status.init(card:))
    }

    private static func item(index: Int, kanji: Kanji) -> CharacterItem {
        let meaning: String
        switch kanji.kind {
        case .hiragana, .katakana:
            meaning = String(localized: "kana", comment: "Character tile caption for a hiragana/katakana character")
        case .kanji:
            meaning = kanji.meanings?.current?.first ?? ""
        }
        return CharacterItem(id: index, character: kanji.character, meaning: meaning, strokeCount: kanji.strokeCount)
    }

    /// "sunlight filtering…" → "Sunlight filtering…".
    private static func sentenceCase(_ text: String) -> String {
        guard let first = text.first else { return text }
        return first.uppercased() + text.dropFirst()
    }
}
