import Foundation

/// Ánh xạ 1–1 với `Resources/MockData/MockData.json` (schema: Docs/DATA_SCHEMA.md).
/// Chỉ dùng trong `MockDatabase`; ngoài thư mục Mock không ai thấy DTO này.
struct MockDataDTO: Decodable {
    let schemaVersion: Int
    let anchorDate: String
    let content: Content
    let user: User
    let mockBehavior: Behavior

    struct Content: Decodable {
        let characters: [Character]
        let words: [Word]
        let phrases: [Phrase]
        /// Bộ từ tab Learn (schema v3).
        let decks: [Deck]
        /// Lộ trình Learn: chương → bài (schema v4).
        let chapters: [Chapter]
    }

    struct Character: Decodable {
        let character: String
        let type: String
        let strokeCount: Int
        let meanings: [String: [String]]?
        let onyomi: [String]
        let kunyomi: [String]
        let jlpt: String?
        let strokes: [String]?
    }

    struct Word: Decodable {
        let id: String
        let written: String
        let reading: String
        /// Furigana từng chữ; thiếu → `Word.fallbackFurigana`.
        let furigana: [Token]?
        let partOfSpeech: String
        let jlpt: String
        let meanings: [String: [String]]
        let characters: [String]
        let examples: [Example]
    }

    struct Example: Decodable {
        let text: String
        let highlight: String
        let translations: [String: String]
    }

    struct Deck: Decodable {
        let id: String
        let japanese: String
        let titles: [String: String]
        let descriptions: [String: String]
        let wordIds: [String]
    }

    struct Chapter: Decodable {
        let id: String
        let level: String
        let number: Int
        let japanese: String
        let titles: [String: String]
        let lessons: [Lesson]
    }

    struct Lesson: Decodable {
        let id: String
        let kind: String
        let japanese: String
        let titles: [String: String]
        let wordIds: [String]
        let grammar: String?
        let steps: [String]
        let minutes: Int
        let deckId: String?
    }

    struct StudyProgress: Decodable {
        let wordId: String
        let status: String
        let updatedAt: String
    }

    struct Phrase: Decodable {
        let id: String
        let text: String
        let reading: String
        let romaji: String
        let kind: String
        let meanings: [String: [String]]
        let explanations: [String: String]
        let characters: [String]
    }

    struct User: Decodable {
        let profile: Profile
        let settings: Settings
        let todaySession: TodaySession
        let sessionHistory: [SessionSummary]
        let reviewCards: [ReviewCard]
        let journalEntries: [JournalEntry]
        /// Trạng thái học ở tab Learn (schema v3).
        let studyProgress: [StudyProgress]
        /// Bài đã học xong ở lộ trình Learn (schema v4); thiếu = chưa học bài nào.
        let completedLessonIds: [String]?
    }

    struct Profile: Decodable {
        let id: String
        let displayName: String
        let isSignedIn: Bool
        let syncStatus: String
    }

    struct Settings: Decodable {
        struct Reminder: Decodable {
            let enabled: Bool
            let time: String
        }

        let jlptLevel: String
        let dailySessionMinutes: Int
        let strokeChecking: String
        let morningReminder: Reminder
        let soundAndHaptics: Bool
    }

    struct TodaySession: Decodable {
        struct Step: Decodable {
            let kind: String
            let status: String
            let progress: Int?
            let total: Int?
        }

        let date: String
        let wordId: String
        let phraseId: String
        let steps: [Step]
        let minutesSoFar: Int
        let charactersWritten: Int
        let wordsReviewed: Int
        let strokeAccuracy: Double?
    }

    struct SessionSummary: Decodable {
        let date: String
        let wordId: String
        let phraseId: String
        let minutes: Int
        let charactersWritten: Int
        let wordsReviewed: Int
        let strokeAccuracy: Double
        let sealEarned: Bool
    }

    struct ReviewCard: Decodable {
        let id: String
        let wordId: String
        let source: String
        let addedAt: String
        let repetitions: Int
        let easeFactor: Double
        let intervalDays: Int
        let dueAt: String
        let lastReviewedAt: String?
        let lastRating: String?
        /// Tuỳ chọn trong JSON (mặc định 0).
        let lapses: Int?
        let lastStrokeAccuracy: Double?
    }

    struct Token: Decodable {
        let text: String
        let reading: String?
    }

    struct Vocabulary: Decodable {
        let wordId: String?
        let written: String
        let reading: String
        let meanings: [String: [String]]
        let selected: Bool
    }

    struct JournalEntry: Decodable {
        let id: String
        let date: String
        let sourceLanguage: String
        let level: String
        let sourceText: String
        let tokens: [Token]
        let vocabulary: [Vocabulary]
        let addedToReview: Bool
        let copiedByHand: Bool
        let copiedAt: String?
    }

    struct Translation: Decodable {
        let sourceLanguage: String
        let level: String
        let sourceText: String
        let tokens: [Token]
        let vocabulary: [Vocabulary]
    }

    struct Behavior: Decodable {
        let translateDelayMs: Int
        let translateResult: Translation
        let signInDelayMs: Int
    }
}
