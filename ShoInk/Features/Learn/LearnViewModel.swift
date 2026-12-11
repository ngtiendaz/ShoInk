import Foundation
import Observation

/// Tab Learn 学ぶ (gốc) — lộ trình chương → bài (`design/screens/LearnPath.html`, chốt A + C 2026-12-11):
/// chip cấp + số bài đã xong, mỗi chương một thẻ + đường chấm các bài (`Logic/LessonPath`: bài kế = bài đầu
/// tiên chưa xong, các bài sau khoá). Chạm bài → bottom sheet chi tiết (`selectedLesson`), "Start" trong sheet.
@Observable
@MainActor
final class LearnViewModel {
    /// Một nút trên đường chấm của chương.
    struct PathNode: Identifiable, Hashable {
        let id: Lesson.ID
        let glyph: String
        let title: String
        let kind: Lesson.Kind
        let state: LessonState
    }

    struct ChapterItem: Identifiable, Hashable {
        let id: Chapter.ID
        let number: Int
        let level: JLPTLevel
        let japanese: String
        let title: String
        let state: LessonState
        let doneCount: Int
        let nodes: [PathNode]
        /// Bài kế nếu nằm trong chương này.
        let next: LessonDetail?

        var totalCount: Int { nodes.count }
    }

    /// Nội dung sheet khi chạm một bài.
    struct LessonDetail: Identifiable, Hashable {
        let id: Lesson.ID
        let chapterNumber: Int
        let kind: Lesson.Kind
        /// Số thứ tự bài thường trong chương (Lesson 4); checkpoint / bài kiểm tra → `nil`.
        let ordinal: Int?
        let glyph: String
        let japanese: String
        let title: String
        let state: LessonState
        /// Dạng viết các từ mới (時, 今…).
        let words: [String]
        /// Kanji của các từ mới, không trùng, tối đa `kanjiLimit` — dòng "Writing".
        let kanji: [String]
        let grammar: String?
        let steps: [LessonStep]
        let minutes: Int
        let deckId: Deck.ID?
    }

    enum Phase {
        case loading
        case loaded
        case failed(AppError)
    }

    /// MVP chỉ có nội dung N5 (PIVOT_PLAN §3.1). Đổi cấp khi có nội dung N4+.
    static let level: JLPTLevel = .n5
    static let kanjiLimit = 3

    private(set) var phase: Phase = .loading
    private(set) var chapters: [ChapterItem] = []
    private(set) var doneCount = 0
    private(set) var totalCount = 0
    /// Bài đang mở trong bottom sheet.
    var selectedLesson: LessonDetail?

    private let learn: any LearnRepository
    private let words: any WordRepository
    private let router: Router
    private var details: [Lesson.ID: LessonDetail] = [:]

    init(learn: any LearnRepository, words: any WordRepository, router: Router) {
        self.learn = learn
        self.words = words
        self.router = router
    }

    var level: JLPTLevel { Self.level }

    /// Bài kế ("bài hôm nay") — để cuộn tới và hiện trên nút quay về.
    var currentLesson: LessonDetail? {
        chapters.lazy.compactMap(\.next).first
    }

    var currentLessonId: Lesson.ID? { currentLesson?.id }

    /// Gọi mỗi lần màn hiện lại (sau khi học xong một bài) — không nháy loading khi đã có dữ liệu.
    func load() async {
        if chapters.isEmpty { phase = .loading }
        do {
            let path = try await learn.chapters(level: Self.level)
            let completed = try await learn.completedLessonIds()
            let wordIds = Array(Set(path.flatMap(\.lessons).flatMap(\.wordIds)))
            let wordsById = Dictionary(
                try await words.words(ids: wordIds).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            let states = LessonPath.states(chapters: path, completed: completed)

            var details: [Lesson.ID: LessonDetail] = [:]
            chapters = path.map { chapter in
                let glyphs = LessonPath.glyphs(for: chapter)
                let ordinals = LessonPath.ordinals(for: chapter)
                let nodes = chapter.lessons.map { lesson in
                    let state = states[lesson.id] ?? .locked
                    let lessonWords = lesson.wordIds.compactMap { wordsById[$0] }
                    let glyph = glyphs[lesson.id] ?? ""
                    details[lesson.id] = LessonDetail(
                        id: lesson.id, chapterNumber: chapter.number, kind: lesson.kind,
                        ordinal: ordinals[lesson.id], glyph: glyph, japanese: lesson.japanese,
                        title: lesson.title.current ?? "", state: state, words: lessonWords.map(\.written),
                        kanji: Self.kanji(in: lessonWords), grammar: lesson.grammar, steps: lesson.steps,
                        minutes: lesson.minutes, deckId: lesson.deckId)
                    return PathNode(
                        id: lesson.id, glyph: glyph, title: lesson.title.current ?? "", kind: lesson.kind,
                        state: state)
                }
                let next = nodes.first { $0.state == .current }.flatMap { details[$0.id] }
                return ChapterItem(
                    id: chapter.id, number: chapter.number, level: chapter.level, japanese: chapter.japanese,
                    title: chapter.title.current ?? "", state: LessonPath.chapterState(chapter, states: states),
                    doneCount: nodes.filter { $0.state == .done }.count, nodes: nodes, next: next)
            }
            self.details = details
            doneCount = states.values.filter { $0 == .done }.count
            totalCount = states.count
            phase = .loaded
        } catch {
            phase = .failed(error as? AppError ?? .unknown)
        }
    }

    /// Chạm nút bài / bóng chú thích → mở sheet.
    func select(_ lessonId: Lesson.ID) {
        selectedLesson = details[lessonId]
    }

    /// Nút ✕ / chạm nền mờ → đóng sheet.
    func closeLesson() {
        selectedLesson = nil
    }

    /// "Start lesson" / "Review lesson" trong sheet. TẠM (chưa có màn Lesson): mở Flashcards của bộ từ gắn
    /// với bài, push trong stack Learn.
    func start() {
        guard let lesson = selectedLesson, lesson.state != .locked else { return }
        selectedLesson = nil
        if let deckId = lesson.deckId {
            router.push(.flashcards(deckId: deckId))
        }
    }

    /// Kanji (không trùng, theo thứ tự) của các từ — bỏ kana.
    private static func kanji(in words: [Word]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for character in words.flatMap(\.characters) where character.unicodeScalars.allSatisfy(Self.isKanji) {
            if seen.insert(character).inserted { result.append(character) }
        }
        return Array(result.prefix(kanjiLimit))
    }

    private static func isKanji(_ scalar: Unicode.Scalar) -> Bool {
        (0x4E00...0x9FFF).contains(scalar.value) || (0x3400...0x4DBF).contains(scalar.value)
    }
}
