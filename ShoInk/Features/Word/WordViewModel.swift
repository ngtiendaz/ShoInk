import Foundation
import Observation

/// 2 · Word of the day — chi tiết từ, các ký tự, thứ tự nét, câu ví dụ, lưu vào ôn tập.
@Observable @MainActor
final class WordViewModel {
    struct CharacterItem: Identifiable {
        let id: Int
        let kanji: Kanji
        /// Nghĩa ngắn trên ô ký tự ("tree", "kana").
        let meaning: String
        /// Âm On/Kun nối bằng "、"; `nil` nếu không có.
        let onyomi: String?
        let kunyomi: String?
    }

    struct Content {
        let word: Word
        let meaning: String
        /// Loại từ đã bản địa hoá ("noun").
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
    private(set) var selectedIndex = 0
    private(set) var isSaved = false
    private(set) var isUpdatingSaved = false

    let wordId: Word.ID
    private let words: any WordRepository
    private let reviews: any ReviewRepository
    private let sessions: any SessionRepository
    private let router: Router
    private let speech: any SpeechServicing
    private let now: () -> Date

    init(
        wordId: Word.ID, words: any WordRepository, reviews: any ReviewRepository,
        sessions: any SessionRepository, router: Router, speech: any SpeechServicing,
        now: @escaping () -> Date = { .now }
    ) {
        self.wordId = wordId
        self.words = words
        self.reviews = reviews
        self.sessions = sessions
        self.router = router
        self.speech = speech
        self.now = now
    }

    var selectedCharacter: CharacterItem? {
        guard case .loaded(let content) = state, content.characters.indices.contains(selectedIndex) else {
            return nil
        }
        return content.characters[selectedIndex]
    }

    func load() async {
        if case .failed = state { state = .loading }
        do {
            let word = try await words.word(id: wordId)
            let kanji = try await words.characters(word.characters)
            isSaved = try await reviews.containsWord(wordId)
            let example = word.examples.first
            state = .loaded(
                Content(
                    word: word,
                    meaning: Self.sentenceCase(word.meanings.joined),
                    partOfSpeech: Self.partOfSpeechTitle(word.partOfSpeech),
                    characters: kanji.enumerated().map { Self.item(index: $0.offset, kanji: $0.element) },
                    example: example,
                    exampleTranslation: example?.translation.current))
            if selectedIndex >= kanji.count { selectedIndex = 0 }
            await markNewWordDoneIfToday()
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func select(_ index: Int) {
        selectedIndex = index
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
            isSaved = try await reviews.containsWord(wordId)
        } catch {
            // Giữ nguyên trạng thái nút nếu lỗi; nút phản ánh dữ liệu thật.
        }
    }

    func listen() {
        guard case .loaded(let content) = state else { return }
        speech.speak(content.word.reading)
    }

    func startWriting() {
        router.push(.writing(wordId: wordId))
    }

    func goBack() {
        router.pop()
    }

    // MARK: Helpers

    /// Chỉ đánh dấu bước "New word" khi đây là từ của hôm nay.
    private func markNewWordDoneIfToday() async {
        let date = now()
        guard let session = try? await sessions.session(on: date), session.wordId == wordId else { return }
        _ = try? await sessions.updateStep(.newWord, status: .done, progress: nil, on: date)
    }

    private static func item(index: Int, kanji: Kanji) -> CharacterItem {
        let meaning: String
        switch kanji.kind {
        case .hiragana, .katakana:
            meaning = String(localized: "kana", comment: "Character tile caption for a hiragana/katakana character")
        case .kanji:
            meaning = kanji.meanings?.current?.first ?? ""
        }
        return CharacterItem(
            id: index, kanji: kanji, meaning: meaning,
            onyomi: kanji.onyomi.isEmpty ? nil : kanji.onyomi.joined(separator: "、"),
            kunyomi: kanji.kunyomi.isEmpty ? nil : kanji.kunyomi.joined(separator: "、"))
    }

    /// Mã loại từ trong data ("noun", "godan verb"…) → nhãn UI qua String Catalog.
    static func partOfSpeechTitle(_ code: String) -> LocalizedStringResource {
        switch code {
        case "noun": LocalizedStringResource("noun", comment: "Part of speech")
        case "pronoun": LocalizedStringResource("pronoun", comment: "Part of speech")
        case "godan verb": LocalizedStringResource("godan verb", comment: "Part of speech: 五段動詞")
        case "ichidan verb": LocalizedStringResource("ichidan verb", comment: "Part of speech: 一段動詞")
        case "suru verb": LocalizedStringResource("suru verb", comment: "Part of speech: する動詞")
        case "verb": LocalizedStringResource("verb", comment: "Part of speech")
        case "i-adjective": LocalizedStringResource("i-adjective", comment: "Part of speech: い形容詞")
        case "na-adjective": LocalizedStringResource("na-adjective", comment: "Part of speech: な形容詞")
        case "adverb": LocalizedStringResource("adverb", comment: "Part of speech")
        case "expression": LocalizedStringResource("expression", comment: "Part of speech")
        // Mã lạ: tra động theo chính mã (không sinh key rác trong String Catalog).
        default: LocalizedStringResource(String.LocalizationValue(code))
        }
    }

    private static func sentenceCase(_ text: String) -> String {
        guard let first = text.first else { return text }
        return first.uppercased() + text.dropFirst()
    }
}
