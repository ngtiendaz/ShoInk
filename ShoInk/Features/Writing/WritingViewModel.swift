import Foundation
import Observation

/// 3 · Writing practice — luyện viết từng ký tự của một từ (Trace / Guided / Free), mỗi ký tự 3 lần.
@Observable @MainActor
final class WritingViewModel {
    struct Content {
        let word: Word
        let characters: [Kanji]
        /// Từ của ngày hôm nay → cập nhật bước `.write` và đi tiếp bước chưa xong kế tiếp khi xong.
        let isTodaysWord: Bool
    }

    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    /// Số lần viết mỗi ký tự.
    static let repetitionsPerCharacter = 3
    static let modes: [WritingPadMode] = [.trace, .guided, .free]

    private(set) var state: ViewState = .loading
    var mode: WritingPadMode = .trace
    /// Mực người dùng của lần viết hiện tại (điểm chuẩn hoá 0…1) — `WritingPad` thêm nét vào đây.
    var strokes: [[CGPoint]] = []
    /// Đang phát hoạt ảnh thứ tự nét (mực người dùng ẩn đi).
    var isPlayingAnimation = false
    private(set) var currentIndex = 0
    private(set) var feedback: WritingPadFeedback = .none
    /// Lỗi khi lưu kết quả cuối buổi (hiện kèm nút thử lại).
    private(set) var finishError: AppError?

    /// Số lần đã viết xong của từng ký tự.
    private var repetitionsDone: [Int] = []
    private var advanceTask: Task<Void, Never>?
    private var isFinishing = false

    private let wordId: Word.ID
    private let words: any WordRepository
    private let sessions: any SessionRepository
    private let router: Router
    private let now: () -> Date

    init(
        wordId: Word.ID,
        words: any WordRepository,
        sessions: any SessionRepository,
        router: Router,
        now: @escaping () -> Date = { .now }
    ) {
        self.wordId = wordId
        self.words = words
        self.sessions = sessions
        self.router = router
        self.now = now
    }

    // MARK: Derived state

    private var content: Content? {
        if case .loaded(let content) = state { return content }
        return nil
    }

    var currentCharacter: Kanji? {
        guard let content, content.characters.indices.contains(currentIndex) else { return nil }
        return content.characters[currentIndex]
    }

    /// Số nét cần viết; `nil` = không biết (chỉ xong khi bấm Next).
    var requiredStrokes: Int? {
        guard let character = currentCharacter else { return nil }
        if character.strokeCount > 0 { return character.strokeCount }
        if let count = character.strokes?.count, count > 0 { return count }
        return nil
    }

    /// Nét đang viết (1-based) cho badge "Stroke 3 / 4".
    var currentStrokeNumber: Int {
        min(strokes.count + 1, requiredStrokes ?? strokes.count + 1)
    }

    var nextStrokeIndex: Int { strokes.count }

    var referenceStrokes: [String]? {
        currentCharacter?.hasStrokeData == true ? currentCharacter?.strokes : nil
    }

    var canPlayAnimation: Bool { referenceStrokes != nil && !isPlayingAnimation }
    var canUndo: Bool { !strokes.isEmpty && !isPlayingAnimation }
    var showsStrokeHint: Bool { mode != .free }

    /// "き · ki" — cách đọc chính của ký tự hiện tại + romaji (`Kanji.primaryReading`).
    var readingText: String {
        guard let character = currentCharacter else { return "" }
        let reading = character.primaryReading
        let romaji = character.primaryReadingRomaji
        guard !reading.isEmpty, !romaji.isEmpty else { return reading }
        return String(
            localized: "\(reading) · \(romaji)",
            comment: "Writing practice: reading of the character in kana · romaji (き · ki)")
    }

    /// "tree" — nghĩa đầu tiên (kanji) hoặc loại chữ (kana).
    var meaningText: String {
        guard let character = currentCharacter else { return "" }
        switch character.kind {
        case .hiragana: return String(localized: "hiragana", comment: "Writing practice: kind of character")
        case .katakana: return String(localized: "katakana", comment: "Writing practice: kind of character")
        case .kanji: return character.meanings?.current?.first ?? ""
        }
    }

    var hintText: LocalizedStringResource {
        if mode == .free { return "Write it from memory." }
        if referenceStrokes != nil { return "Start at the red dot and follow the arrow." }
        return "Follow the faint character stroke by stroke."
    }

    func tileState(at index: Int) -> CharacterTileState {
        if index == currentIndex { return .selected }
        return isCharacterDone(at: index) ? .done : .default
    }

    var repetitionStates: [ShoStepState] {
        let done = repetitionsDone.indices.contains(currentIndex) ? repetitionsDone[currentIndex] : 0
        return ShoStepState.states(count: Self.repetitionsPerCharacter, currentIndex: done)
    }

    private func isCharacterDone(at index: Int) -> Bool {
        repetitionsDone.indices.contains(index) && repetitionsDone[index] >= Self.repetitionsPerCharacter
    }

    // MARK: Actions

    func load() async {
        if case .loaded = state { return }
        state = .loading
        do {
            let word = try await words.word(id: wordId)
            let characters = try await words.characters(word.characters)
            let session = try await sessions.session(on: now())
            let isTodaysWord = session.wordId == word.id
            if isTodaysWord, session.step(.write)?.status != .done {
                try await sessions.updateStep(.write, status: .inProgress, progress: nil, on: now())
            }
            repetitionsDone = Array(repeating: 0, count: characters.count)
            currentIndex = 0
            state = .loaded(
                Content(word: word, characters: characters, isTodaysWord: isTodaysWord))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func close() {
        cancelAdvance()
        router.pop()
    }

    func select(_ index: Int) {
        guard let content, content.characters.indices.contains(index), index != currentIndex else { return }
        cancelAdvance()
        currentIndex = index
        resetPad()
    }

    /// Gọi sau khi `WritingPad` đã thêm nét vào `strokes`.
    func strokeEnded(_ points: [CGPoint]) {
        // Đang chuyển lần viết / đang phát mẫu → bỏ nét vừa vẽ.
        guard advanceTask == nil, !isPlayingAnimation else {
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
        resetPad()
    }

    func playAnimation() {
        guard referenceStrokes != nil else { return }
        isPlayingAnimation = true
    }

    /// Nút Next: tính lần viết hiện tại là xong (ký tự không có dữ liệu nét chỉ xong theo cách này).
    func next() async {
        cancelAdvance()
        await completeRepetition()
    }

    func retryFinish() async {
        await finish()
    }

    /// Màn biến mất (vuốt back, chuyển màn): huỷ việc tự chuyển lần viết đang chờ.
    func disappear() {
        cancelAdvance()
    }

    // MARK: Flow

    private func scheduleAdvance() {
        advanceTask = Task { [weak self] in
            // Để người dùng kịp thấy nét cuối + "Nice" trước khi xoá ô.
            try? await Task.sleep(for: .milliseconds(Self.advanceDelayMilliseconds))
            guard !Task.isCancelled, let self else { return }
            self.advanceTask = nil
            await self.completeRepetition()
        }
    }

    private static let advanceDelayMilliseconds = 450

    private func cancelAdvance() {
        advanceTask?.cancel()
        advanceTask = nil
    }

    private func resetPad() {
        strokes = []
        feedback = .none
        isPlayingAnimation = false
    }

    private func completeRepetition() async {
        guard let content, repetitionsDone.indices.contains(currentIndex) else { return }
        repetitionsDone[currentIndex] = min(repetitionsDone[currentIndex] + 1, Self.repetitionsPerCharacter)
        resetPad()
        guard isCharacterDone(at: currentIndex) else { return }

        // Sang ký tự chưa xong kế tiếp (vòng lại từ đầu); hết → kết thúc.
        let count = content.characters.count
        let nextIndex = (1..<max(count, 1))
            .map { (currentIndex + $0) % count }
            .first { !isCharacterDone(at: $0) }
        if let nextIndex {
            currentIndex = nextIndex
        } else {
            await finish()
        }
    }

    private func finish() async {
        guard let content, !isFinishing else { return }
        isFinishing = true
        defer { isFinishing = false }
        finishError = nil
        do {
            var wasComplete = false
            if content.isTodaysWord {
                wasComplete = try await sessions.session(on: now()).isComplete
                try await sessions.updateStep(.write, status: .done, progress: nil, on: now())
            }
            // Phase 1: replaced by StrokeMatcher (C4) — độ chính xác giả (StrokeCheckPlaceholder).
            let session = try await sessions.recordActivity(
                charactersWritten: content.characters.count, wordsReviewed: 0,
                strokeAccuracy: StrokeCheckPlaceholder.accuracy, on: now())
            if content.isTodaysWord {
                // Sang bước chưa xong kế tiếp (thường là Copy; bỏ qua bước đã xong) — SCREEN_FLOWS §7 #2.
                // Vừa đủ 3 bước (trước đó chưa) → ăn mừng streak trước Session complete.
                router.continueSession(session, celebratesStreak: !wasComplete && session.isComplete)
            } else {
                router.pop()
            }
        } catch {
            finishError = error as? AppError ?? .unknown
        }
    }
}
