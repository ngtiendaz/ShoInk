import Observation

/// Nơi DUY NHẤT khởi tạo Repository/Service. Inject qua `.environment(container)`;
/// factory trong `App/Factories` lấy dependency từ đây để tạo ViewModel.
/// Phase 1: mọi repository là mock đọc `MockData.json`.
@Observable
final class AppContainer {
    let router: Router
    let appState: AppState

    let words: any WordRepository
    let phrases: any PhraseRepository
    let reviews: any ReviewRepository
    /// Bộ từ + trạng thái học tab Learn.
    let learn: any LearnRepository
    let sessions: any SessionRepository
    /// Bài Daily Reading (TẠM mock 3 bài).
    let readings: any ReadingRepository
    /// Sổ tay người dùng tự tạo (TẠM mock 4 sổ).
    let notebooks: any UserNotebookRepository
    let journal: any JournalRepository
    let auth: any AuthRepository
    let settings: any SettingsRepository
    /// Tuỳ chọn theo máy (cờ đã xem onboarding).
    let preferences: any AppPreferencesRepository

    let speech: any SpeechServicing
    /// Nguồn "bây giờ" cho ViewModel — factory truyền `clock.now` vào tham số `now:` của ViewModel.
    let clock: AppClock

    init(
        router: Router, appState: AppState, words: any WordRepository, phrases: any PhraseRepository,
        reviews: any ReviewRepository, learn: any LearnRepository, sessions: any SessionRepository,
        readings: any ReadingRepository, notebooks: any UserNotebookRepository, journal: any JournalRepository,
        auth: any AuthRepository, settings: any SettingsRepository, preferences: any AppPreferencesRepository,
        speech: any SpeechServicing,
        clock: AppClock = .system
    ) {
        self.router = router
        self.appState = appState
        self.words = words
        self.phrases = phrases
        self.reviews = reviews
        self.learn = learn
        self.sessions = sessions
        self.readings = readings
        self.notebooks = notebooks
        self.journal = journal
        self.auth = auth
        self.settings = settings
        self.preferences = preferences
        self.speech = speech
        self.clock = clock
    }

    /// Container dùng khi chạy app (Phase 1: dữ liệu giả; cờ onboarding lưu thật trong `UserDefaults`).
    static func live() -> AppContainer {
        mock(preferences: DefaultAppPreferencesRepository())
    }

    /// Container mới, dữ liệu giả độc lập — dùng cho `#Preview`.
    static var preview: AppContainer { mock(preferences: MockAppPreferencesRepository()) }

    private static func mock(preferences: any AppPreferencesRepository) -> AppContainer {
        let database = MockDatabase()
        return AppContainer(
            router: Router(), appState: AppState(),
            words: MockWordRepository(database: database),
            phrases: MockPhraseRepository(database: database),
            reviews: MockReviewRepository(database: database),
            learn: MockLearnRepository(database: database),
            sessions: MockSessionRepository(database: database),
            readings: MockReadingRepository(),
            notebooks: MockUserNotebookRepository(),
            journal: MockJournalRepository(database: database),
            auth: MockAuthRepository(database: database),
            settings: MockSettingsRepository(database: database),
            preferences: preferences,
            speech: SpeechService()
        )
    }
}
