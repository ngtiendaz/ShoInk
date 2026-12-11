import Foundation
import Observation

/// Nội dung được chép tay: câu của ngày hoặc một bài nhật ký.
enum CopySource: Hashable {
    case phrase(Phrase.ID)
    case journalEntry(JournalEntry.ID)
}

/// 4 · Copy the phrase — chép tay từng chữ của câu (cũng dùng để chép tay bài nhật ký).
@Observable @MainActor
final class PhraseViewModel {
    struct Content {
        let isJournal: Bool
        /// Câu tiếng Nhật đầy đủ.
        let text: String
        /// Kana để đọc (TTS).
        let reading: String
        /// "nana korobi ya oki · proverb" / ngày của bài nhật ký.
        let subtitle: String
        /// Nghĩa + giải thích (nội dung học) / câu gốc tiếng Anh.
        let meaning: String
        /// Các chữ cần chép (đã bỏ dấu câu, khoảng trắng).
        let characters: [Kanji]
        /// Câu của ngày hôm nay → lưu tiến độ bước `.copy`.
        let isTodaysPhrase: Bool
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    /// Kết thúc: quyết định con dấu + nút.
    enum Completion: Equatable {
        /// Câu hôm nay; `next` = bước chưa xong kế tiếp của phiên (`nil` = đủ 3 bước).
        case todaysPhrase(next: DailySession.StepKind?)
        case otherPhrase
        case journalEntry
    }

    struct ManuscriptWindow: Equatable {
        let characters: [String]
        let currentIndex: Int
    }

    /// Số ô 原稿用紙 hiển thị cùng lúc (spec: 6 ô cao bằng ô viết).
    static let manuscriptWindowSize = 6

    private(set) var state: ViewState = .loading
    /// Mực người dùng của chữ hiện tại (điểm chuẩn hoá 0…1).
    var strokes: [[CGPoint]] = []
    private(set) var currentIndex = 0
    private(set) var showsHint = false
    private(set) var feedback: WritingPadFeedback = .none
    private(set) var completion: Completion?
    private(set) var actionError: AppError?

    private var tracksSessionProgress = false
    /// Phiên hôm nay sau khi chép xong câu — để nút "đi tiếp" biết bước kế.
    private var finishedSession: DailySession?
    /// Lần chép này làm phiên hôm nay vừa đủ 3 bước → ăn mừng streak trước Session complete.
    private var completedSessionNow = false
    private var advanceTask: Task<Void, Never>?
    private var isFinishing = false

    private let source: CopySource
    private let phrases: any PhraseRepository
    private let journal: any JournalRepository
    private let words: any WordRepository
    private let sessions: any SessionRepository
    private let speech: any SpeechServicing
    private let router: Router
    private let now: () -> Date

    init(
        source: CopySource,
        phrases: any PhraseRepository,
        journal: any JournalRepository,
        words: any WordRepository,
        sessions: any SessionRepository,
        speech: any SpeechServicing,
        router: Router,
        now: @escaping () -> Date = { .now }
    ) {
        self.source = source
        self.phrases = phrases
        self.journal = journal
        self.words = words
        self.sessions = sessions
        self.speech = speech
        self.router = router
        self.now = now
    }

    // MARK: Derived state

    var isJournal: Bool {
        if case .journalEntry = source { return true }
        return false
    }

    private var content: Content? {
        if case .loaded(let content) = state { return content }
        return nil
    }

    var totalCharacters: Int { content?.characters.count ?? 0 }

    var currentCharacter: Kanji? {
        guard let content, content.characters.indices.contains(currentIndex) else { return nil }
        return content.characters[currentIndex]
    }

    var referenceStrokes: [String]? {
        currentCharacter?.hasStrokeData == true ? currentCharacter?.strokes : nil
    }

    var nextStrokeIndex: Int { strokes.count }
    var canUndo: Bool { !strokes.isEmpty }
    var sealGlyph: String { isJournal ? "書" : "完" }

    var manuscriptWindow: ManuscriptWindow {
        let all = content?.characters.map(\.character) ?? []
        let size = Self.manuscriptWindowSize
        guard all.count > size else { return ManuscriptWindow(characters: all, currentIndex: currentIndex) }
        // Giữ chữ đang viết ở ô thứ 3 khi có thể.
        let start = min(max(currentIndex - 2, 0), all.count - size)
        return ManuscriptWindow(characters: Array(all[start..<start + size]), currentIndex: currentIndex - start)
    }

    /// Số nét cần viết; `nil` = không biết (chỉ xong khi bấm Next).
    private var requiredStrokes: Int? {
        guard let character = currentCharacter else { return nil }
        if character.strokeCount > 0 { return character.strokeCount }
        if let count = character.strokes?.count, count > 0 { return count }
        return nil
    }

    // MARK: Actions

    func load() async {
        if case .loaded = state { return }
        state = .loading
        do {
            let content: Content
            switch source {
            case .phrase(let id):
                let phrase = try await phrases.phrase(id: id)
                let session = try await sessions.session(on: now())
                let isToday = session.phraseId == phrase.id
                let characters = try await words.characters(Self.copyableCharacters(phrase.characters.joined()))
                content = Content(
                    isJournal: false, text: phrase.text, reading: phrase.reading,
                    subtitle: String(
                        localized: "\(phrase.romaji) · \(String(localized: phrase.kind.title))",
                        comment: "Copy the phrase: romaji · kind of phrase"),
                    meaning: Self.meaningText(phrase),
                    characters: characters, isTodaysPhrase: isToday)
                // Tiếp tục từ chữ đã chép (chỉ câu hôm nay, bước chưa xong).
                if isToday, let step = session.step(.copy), step.status != .done {
                    tracksSessionProgress = true
                    currentIndex = min(step.progress ?? 0, max(characters.count - 1, 0))
                    if step.status == .notStarted {
                        try await sessions.updateStep(.copy, status: .inProgress, progress: currentIndex, on: now())
                    }
                }
            case .journalEntry(let id):
                let entry = try await journal.entry(id: id)
                let characters = try await words.characters(Self.copyableCharacters(entry.japaneseText))
                content = Content(
                    isJournal: true, text: entry.japaneseText,
                    reading: entry.reading,
                    subtitle: entry.date.formatted(date: .long, time: .omitted),
                    meaning: entry.sourceText, characters: characters, isTodaysPhrase: false)
            }
            state = .loaded(content)
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func back() {
        cancelAdvance()
        router.pop()
    }

    func listen() {
        guard let content else { return }
        speech.speak(content.reading)
    }

    /// Gọi sau khi `WritingPad` đã thêm nét vào `strokes`.
    func strokeEnded(_ points: [CGPoint]) {
        guard advanceTask == nil, completion == nil else {
            if !strokes.isEmpty { strokes.removeLast() }
            return
        }
        // Phase 1: replaced by StrokeMatcher (C4) — mọi nét đều tính là đúng.
        feedback = .correct
        if let required = requiredStrokes,
            StrokeCheckPlaceholder.isComplete(drawnStrokes: strokes.count, expectedStrokes: required)
        {
            scheduleAdvance()
        }
    }

    func undo() {
        guard !strokes.isEmpty else { return }
        cancelAdvance()
        strokes.removeLast()
        feedback = .none
    }

    func clear() {
        cancelAdvance()
        strokes = []
        feedback = .none
    }

    func toggleHint() {
        showsHint.toggle()
    }

    /// Nút Next: chữ hiện tại tính là đã chép xong.
    func nextCharacter() async {
        cancelAdvance()
        await completeCharacter()
    }

    func retryFinish() async {
        await finish()
    }

    /// Màn biến mất (vuốt back, chuyển màn): huỷ việc tự sang chữ kế đang chờ.
    func disappear() {
        cancelAdvance()
    }

    /// Đi tới bước chưa xong kế tiếp (đã xong thì bỏ qua); đủ 3 bước → Session complete (SCREEN_FLOWS §7 #2, #3).
    func continueSession() {
        guard let finishedSession else { return }
        router.continueSession(finishedSession, celebratesStreak: completedSessionNow)
    }

    func backToDaily() {
        router.popToRoot(.daily)
    }

    func done() {
        router.pop()
    }

    // MARK: Flow

    private func scheduleAdvance() {
        advanceTask = Task { [weak self] in
            // Để người dùng kịp thấy nét cuối trước khi sang chữ kế.
            try? await Task.sleep(for: .milliseconds(Self.advanceDelayMilliseconds))
            guard !Task.isCancelled, let self else { return }
            self.advanceTask = nil
            await self.completeCharacter()
        }
    }

    private static let advanceDelayMilliseconds = 450

    private func cancelAdvance() {
        advanceTask?.cancel()
        advanceTask = nil
    }

    private func completeCharacter() async {
        guard let content, completion == nil, currentIndex < content.characters.count else { return }
        currentIndex += 1
        strokes = []
        feedback = .none
        if currentIndex >= content.characters.count {
            await finish()
        } else if tracksSessionProgress {
            // Lưu tiến độ không chặn việc viết; lỗi sẽ được lưu lại ở lần sau / khi xong.
            _ = try? await sessions.updateStep(.copy, status: .inProgress, progress: currentIndex, on: now())
        }
    }

    private func finish() async {
        guard let content, !isFinishing, completion == nil else { return }
        isFinishing = true
        defer { isFinishing = false }
        actionError = nil
        let count = content.characters.count
        do {
            var result: Completion
            switch source {
            case .phrase:
                if content.isTodaysPhrase {
                    let wasComplete = try await sessions.session(on: now()).isComplete
                    let updated = try await sessions.updateStep(.copy, status: .done, progress: count, on: now())
                    completedSessionNow = !wasComplete && updated.isComplete
                }
                result = content.isTodaysPhrase ? .todaysPhrase(next: nil) : .otherPhrase
            case .journalEntry(let id):
                try await journal.markCopiedByHand(id, at: now())
                result = .journalEntry
            }
            // Phase 1: replaced by StrokeMatcher (C4) — độ chính xác giả (StrokeCheckPlaceholder).
            let session = try await sessions.recordActivity(
                charactersWritten: count, wordsReviewed: 0, strokeAccuracy: StrokeCheckPlaceholder.accuracy, on: now())
            if content.isTodaysPhrase {
                finishedSession = session
                result = .todaysPhrase(next: session.currentStep)
            }
            completion = result
        } catch {
            actionError = error as? AppError ?? .unknown
        }
    }

    // MARK: Helpers

    /// Bỏ dấu câu (、。！？「」…), ký hiệu và khoảng trắng — chỉ giữ chữ để chép.
    private static func copyableCharacters(_ text: String) -> [String] {
        text.filter { !$0.isPunctuation && !$0.isSymbol && !$0.isWhitespace }.map(String.init)
    }

    /// "Fall seven times, stand up eight — keep going, no matter how often you fail."
    private static func meaningText(_ phrase: Phrase) -> String {
        let meaning = phrase.meanings.joined
        let explanation = phrase.explanation.current ?? ""
        if meaning.isEmpty { return explanation }
        if explanation.isEmpty { return meaning }
        return String(
            localized: "\(meaning) — \(explanation)",
            comment: "Copy the phrase: meaning of the phrase — short explanation")
    }
}
