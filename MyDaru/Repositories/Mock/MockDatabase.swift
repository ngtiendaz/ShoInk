import Foundation
import os

/// Kho dữ liệu giả trong bộ nhớ cho Phase 1, nạp từ `MockData.json`.
/// Mọi ngày tháng được dời theo `anchorDate` → hôm nay, để streak/thẻ đến hạn luôn "hiện tại".
/// Các Mock…Repository dùng chung một instance (do `AppContainer` tạo).
final class MockDatabase {
    private static let logger = Logger(subsystem: "Daz.MyDaru", category: "MockDatabase")

    let calendar: Calendar
    let today: Date

    // Nội dung học
    private(set) var characters: [String: Kanji] = [:]
    private(set) var words: [Word.ID: Word] = [:]
    private(set) var phrases: [Phrase] = []
    private(set) var decks: [Deck] = []
    private(set) var chapters: [Chapter] = []

    // Dữ liệu người dùng (thay đổi được)
    var profile: UserProfile
    var settings: UserSettings
    var todaySession: DailySession
    var history: [SessionSummary]
    var reviewCards: [ReviewCard]
    var journalEntries: [JournalEntry]
    /// Trạng thái học ở tab Learn; từ không có bản ghi là `.new`.
    var studyProgress: [Word.ID: StudyRecord]
    /// Bài đã học xong ở lộ trình Learn.
    var completedLessonIds: Set<Lesson.ID>

    // Hành vi giả lập
    let translateDelay: Duration
    let signInDelay: Duration
    let translationTemplate: JournalEntry

    init(bundle: Bundle = .main, now: Date = .now, calendar: Calendar = .current) {
        self.calendar = calendar
        let today = calendar.startOfDay(for: now)
        self.today = today

        guard let url = bundle.url(forResource: "MockData", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let dto = try? JSONDecoder().decode(MockDataDTO.self, from: data)
        else {
            Self.logger.fault("MockData.json missing or invalid")
            fatalError("MockData.json missing or invalid — see Docs/DATA_SCHEMA.md")
        }

        let shifter = DateShifter(anchor: dto.anchorDate, today: today, calendar: calendar)
        let mapper = MockMapper(shift: shifter)

        characters = Dictionary(uniqueKeysWithValues: dto.content.characters.map { ($0.character, mapper.kanji($0)) })
        words = Dictionary(uniqueKeysWithValues: dto.content.words.map { ($0.id, mapper.word($0)) })
        phrases = dto.content.phrases.map(mapper.phrase)
        let wordIds = Set(words.keys)
        decks = dto.content.decks.map { mapper.deck($0, knownWordIds: wordIds) }
        chapters = dto.content.chapters.compactMap { mapper.chapter($0, knownWordIds: wordIds) }

        profile = mapper.profile(dto.user.profile)
        settings = mapper.settings(dto.user.settings)
        todaySession = mapper.session(dto.user.todaySession)
        history = dto.user.sessionHistory.map(mapper.record).sorted { $0.date > $1.date }
        reviewCards = dto.user.reviewCards.map(mapper.card)
        journalEntries = dto.user.journalEntries.map(mapper.journal).sorted { $0.date > $1.date }
        studyProgress = Dictionary(
            dto.user.studyProgress.compactMap(mapper.studyRecord), uniquingKeysWith: { _, latest in latest })
        completedLessonIds = Set(dto.user.completedLessonIds ?? [])

        translateDelay = .milliseconds(dto.mockBehavior.translateDelayMs)
        signInDelay = .milliseconds(dto.mockBehavior.signInDelayMs)
        translationTemplate = mapper.translation(dto.mockBehavior.translateResult, date: today)
    }

    struct StudyRecord {
        var status: StudyStatus
        var updatedAt: Date
    }

    func isSameDay(_ lhs: Date, _ rhs: Date) -> Bool {
        calendar.isDate(lhs, inSameDayAs: rhs)
    }
}

// MARK: - Dời ngày

private struct DateShifter {
    let offsetDays: Int
    let calendar: Calendar

    init(anchor: String, today: Date, calendar: Calendar) {
        self.calendar = calendar
        let anchorDate = Self.parseDay(anchor, calendar: calendar) ?? today
        offsetDays = calendar.dateComponents([.day], from: anchorDate, to: today).day ?? 0
    }

    /// "YYYY-MM-DD" → đầu ngày (giờ địa phương), đã dời.
    func day(_ string: String) -> Date {
        let date = Self.parseDay(string, calendar: calendar) ?? .now
        return calendar.date(byAdding: .day, value: offsetDays, to: date) ?? date
    }

    /// ISO-8601 → thời điểm, đã dời.
    func instant(_ string: String) -> Date {
        let date = (try? Date(string, strategy: .iso8601)) ?? .now
        return calendar.date(byAdding: .day, value: offsetDays, to: date) ?? date
    }

    private static func parseDay(_ string: String, calendar: Calendar) -> Date? {
        let parts = string.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}

// MARK: - DTO → Model

private struct MockMapper {
    let shift: DateShifter

    func kanji(_ dto: MockDataDTO.Character) -> Kanji {
        Kanji(
            character: dto.character,
            kind: Kanji.Kind(rawValue: dto.type) ?? .kanji,
            strokeCount: dto.strokeCount,
            strokes: dto.strokes,
            meanings: dto.meanings.map { Localized($0) },
            onyomi: dto.onyomi,
            kunyomi: dto.kunyomi,
            jlpt: dto.jlpt.flatMap(JLPTLevel.init(rawValue:))
        )
    }

    func word(_ dto: MockDataDTO.Word) -> Word {
        Word(
            id: dto.id, written: dto.written, reading: dto.reading,
            furigana: dto.furigana.map { $0.map { ReadingSegment($0.text, reading: $0.reading) } }
                ?? Word.fallbackFurigana(written: dto.written, reading: dto.reading),
            partOfSpeech: dto.partOfSpeech, jlpt: JLPTLevel(rawValue: dto.jlpt) ?? .n5,
            meanings: Localized(dto.meanings), characters: dto.characters,
            examples: dto.examples.map {
                ExampleSentence(text: $0.text, highlight: $0.highlight, translation: Localized($0.translations))
            }
        )
    }

    func phrase(_ dto: MockDataDTO.Phrase) -> Phrase {
        Phrase(
            id: dto.id, text: dto.text, reading: dto.reading, romaji: dto.romaji,
            kind: Phrase.Kind(rawValue: dto.kind) ?? .kotowaza, meanings: Localized(dto.meanings),
            explanation: Localized(dto.explanations), characters: dto.characters
        )
    }

    /// Bỏ id từ không có trong `words[]` (DATA_SCHEMA: mỗi id phải tồn tại).
    func deck(_ dto: MockDataDTO.Deck, knownWordIds: Set<String>) -> Deck {
        Deck(
            id: dto.id, japanese: dto.japanese, title: Localized(dto.titles), summary: Localized(dto.descriptions),
            wordIds: dto.wordIds.filter(knownWordIds.contains))
    }

    /// Bỏ chương có cấp không hợp lệ và bài có loại / bước không hợp lệ; lọc từ không có trong kho.
    func chapter(_ dto: MockDataDTO.Chapter, knownWordIds: Set<String>) -> Chapter? {
        guard let level = JLPTLevel(rawValue: dto.level) else { return nil }
        let lessons = dto.lessons.compactMap { lesson -> Lesson? in
            guard let kind = Lesson.Kind(rawValue: lesson.kind) else { return nil }
            return Lesson(
                id: lesson.id, kind: kind, japanese: lesson.japanese, title: Localized(lesson.titles),
                wordIds: lesson.wordIds.filter(knownWordIds.contains), grammar: lesson.grammar,
                steps: lesson.steps.compactMap(LessonStep.init(rawValue:)), minutes: lesson.minutes,
                deckId: lesson.deckId)
        }
        return Chapter(
            id: dto.id, level: level, number: dto.number, japanese: dto.japanese, title: Localized(dto.titles),
            lessons: lessons)
    }

    func studyRecord(_ dto: MockDataDTO.StudyProgress) -> (String, MockDatabase.StudyRecord)? {
        guard let status = StudyStatus(rawValue: dto.status) else { return nil }
        return (dto.wordId, MockDatabase.StudyRecord(status: status, updatedAt: shift.instant(dto.updatedAt)))
    }

    func profile(_ dto: MockDataDTO.Profile) -> UserProfile {
        UserProfile(
            id: dto.id, displayName: dto.displayName, isSignedIn: dto.isSignedIn,
            syncStatus: UserProfile.SyncStatus(rawValue: dto.syncStatus) ?? .synced
        )
    }

    func settings(_ dto: MockDataDTO.Settings) -> UserSettings {
        let time = dto.morningReminder.time.split(separator: ":").compactMap { Int($0) }
        return UserSettings(
            jlptLevel: JLPTLevel(rawValue: dto.jlptLevel) ?? .n5,
            dailySessionMinutes: dto.dailySessionMinutes,
            strokeChecking: StrokeChecking(rawValue: dto.strokeChecking) ?? .standard,
            morningReminder: .init(
                isEnabled: dto.morningReminder.enabled, hour: time.first ?? 7, minute: time.dropFirst().first ?? 30),
            soundAndHaptics: dto.soundAndHaptics
        )
    }

    func session(_ dto: MockDataDTO.TodaySession) -> DailySession {
        DailySession(
            date: shift.day(dto.date), wordId: dto.wordId, phraseId: dto.phraseId,
            steps: dto.steps.compactMap { step in
                guard let kind = DailySession.StepKind(rawValue: step.kind) else { return nil }
                return .init(
                    kind: kind, status: DailySession.StepStatus(rawValue: step.status) ?? .notStarted,
                    progress: step.progress, total: step.total)
            },
            minutesSoFar: dto.minutesSoFar, charactersWritten: dto.charactersWritten,
            wordsReviewed: dto.wordsReviewed, strokeAccuracy: dto.strokeAccuracy
        )
    }

    func record(_ dto: MockDataDTO.SessionSummary) -> SessionSummary {
        SessionSummary(
            date: shift.day(dto.date), wordId: dto.wordId, phraseId: dto.phraseId, minutes: dto.minutes,
            charactersWritten: dto.charactersWritten, wordsReviewed: dto.wordsReviewed,
            strokeAccuracy: dto.strokeAccuracy, sealEarned: dto.sealEarned
        )
    }

    func card(_ dto: MockDataDTO.ReviewCard) -> ReviewCard {
        ReviewCard(
            id: dto.id, wordId: dto.wordId, source: ReviewCard.Source(rawValue: dto.source) ?? .dailyWord,
            addedAt: shift.instant(dto.addedAt), repetitions: dto.repetitions, easeFactor: dto.easeFactor,
            intervalDays: dto.intervalDays, dueAt: shift.instant(dto.dueAt),
            lastReviewedAt: dto.lastReviewedAt.map(shift.instant),
            lastRating: dto.lastRating.flatMap(ReviewRating.init(rawValue:)),
            lastStrokeAccuracy: dto.lastStrokeAccuracy, lapses: dto.lapses ?? 0
        )
    }

    func journal(_ dto: MockDataDTO.JournalEntry) -> JournalEntry {
        JournalEntry(
            id: dto.id, date: shift.day(dto.date), sourceLanguage: dto.sourceLanguage,
            level: JLPTLevel(rawValue: dto.level) ?? .n5, sourceText: dto.sourceText,
            tokens: dto.tokens.map(token), vocabulary: dto.vocabulary.map(vocabulary),
            addedToReview: dto.addedToReview, copiedByHand: dto.copiedByHand,
            copiedAt: dto.copiedAt.map(shift.instant)
        )
    }

    func translation(_ dto: MockDataDTO.Translation, date: Date) -> JournalEntry {
        JournalEntry(
            id: "template", date: date, sourceLanguage: dto.sourceLanguage,
            level: JLPTLevel(rawValue: dto.level) ?? .n5, sourceText: dto.sourceText,
            tokens: dto.tokens.map(token), vocabulary: dto.vocabulary.map(vocabulary),
            addedToReview: false, copiedByHand: false, copiedAt: nil
        )
    }

    private func token(_ dto: MockDataDTO.Token) -> JournalToken {
        JournalToken(text: dto.text, reading: dto.reading)
    }

    private func vocabulary(_ dto: MockDataDTO.Vocabulary) -> JournalWord {
        JournalWord(
            wordId: dto.wordId, written: dto.written, reading: dto.reading, meanings: Localized(dto.meanings),
            isSelected: dto.selected)
    }
}
