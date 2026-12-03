import Foundation
import Observation

/// 9 · New entry — người dùng viết 1–3 câu tiếng Anh, dịch sang tiếng Nhật theo cấp JLPT.
@Observable
@MainActor
final class JournalNewViewModel {
    /// Gợi ý chủ đề ("Need an idea?").
    enum Prompt: CaseIterable, Hashable {
        case noticedToday, ate, tomorrowPlan
    }

    enum Phase: Equatable {
        case editing
        case translating
        case failed(AppError)
    }

    static let maxSentences = 3

    var text = ""
    private(set) var selectedPrompt: Prompt?
    private(set) var phase: Phase = .editing
    /// Cấp JLPT dùng khi dịch (từ cài đặt; mặc định N5 khi chưa đọc được).
    private(set) var level: JLPTLevel = .n5
    let date: Date
    /// Ngôn ngữ người dùng viết (mã ISO 639, vd. "en") — lấy theo ngôn ngữ app, dự phòng "en".
    let sourceLanguage: String

    private let journal: any JournalRepository
    private let settings: any SettingsRepository
    private let router: Router
    @ObservationIgnored private var translateTask: Task<Void, Never>?

    init(
        journal: any JournalRepository,
        settings: any SettingsRepository,
        router: Router,
        now: () -> Date = { .now },
        locale: Locale = .current
    ) {
        self.journal = journal
        self.settings = settings
        self.router = router
        self.date = now()
        self.sourceLanguage = locale.language.languageCode?.identifier ?? Self.fallbackLanguage
    }

    private static let fallbackLanguage = "en"

    // MARK: - Derived state

    /// Số câu (tách theo . ! ?), bỏ đoạn rỗng.
    var sentenceCount: Int {
        text.split(whereSeparator: { ".!?".contains($0) })
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .count
    }

    var isTooLong: Bool { sentenceCount > Self.maxSentences }

    var isTranslating: Bool { phase == .translating }

    var canTranslate: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isTooLong && !isTranslating
    }

    var error: AppError? {
        if case .failed(let error) = phase { return error }
        return nil
    }

    // MARK: - Actions

    func load() async {
        if let current = try? await settings.settings() {
            level = current.jlptLevel
        }
    }

    /// Chọn/bỏ chọn gợi ý — chỉ đổi placeholder, không đụng vào chữ người dùng đã viết.
    func select(_ prompt: Prompt) {
        selectedPrompt = selectedPrompt == prompt ? nil : prompt
    }

    /// Huỷ (kể cả khi đang dịch) rồi quay lại Journal.
    func cancel() {
        cancelTranslation()
        router.pop()
    }

    /// Màn biến mất (vuốt back, đổi tab…): huỷ task dịch đang chạy.
    func cancelTranslation() {
        translateTask?.cancel()
        translateTask = nil
        if isTranslating { phase = .editing }
    }

    /// Bắt đầu dịch; xong thì thay màn này bằng bài tiếng Nhật (Back quay về Journal).
    func translate() {
        guard canTranslate else { return }
        phase = .translating
        let text = text
        let level = level
        let sourceLanguage = sourceLanguage
        translateTask = Task { [weak self, journal] in
            do {
                let entry = try await journal.translate(text, level: level, sourceLanguage: sourceLanguage)
                guard let self, !Task.isCancelled else { return }
                self.phase = .editing
                self.router.replaceTop(with: .journalEntry(id: entry.id))
            } catch is CancellationError {
                self?.phase = .editing
            } catch {
                self?.phase = .failed(error as? AppError ?? .unknown)
            }
        }
    }
}
