import Foundation
import Observation

/// 11 · Me & settings — hồ sơ, cài đặt học, cài đặt app, đăng xuất.
@Observable
@MainActor
final class SettingsViewModel {
    enum ViewState {
        case loading
        case loaded(Content)
        case failed(AppError)
    }

    struct Content {
        var profile: UserProfile?
        var settings: UserSettings
    }

    static let sessionLengthOptions = UserSettings.dailyGoalOptions

    private(set) var state: ViewState = .loading
    private(set) var isSigningOut = false
    /// Lỗi khi lưu cài đặt / đăng xuất — màn vẫn hiện cài đặt.
    private(set) var actionError: AppError?

    private let auth: any AuthRepository
    private let settingsRepository: any SettingsRepository
    private let router: Router
    private let onSignedOut: () -> Void
    private let calendar: Calendar
    private let now: () -> Date
    @ObservationIgnored private var saveTask: Task<Void, Never>?

    init(
        auth: any AuthRepository,
        settings: any SettingsRepository,
        router: Router,
        calendar: Calendar = .current,
        now: @escaping () -> Date = { .now },
        onSignedOut: @escaping () -> Void
    ) {
        self.auth = auth
        self.settingsRepository = settings
        self.router = router
        self.calendar = calendar
        self.now = now
        self.onSignedOut = onSignedOut
    }

    // MARK: - Derived state

    var settings: UserSettings? {
        if case .loaded(let content) = state { return content.settings }
        return nil
    }

    var profile: UserProfile? {
        if case .loaded(let content) = state { return content.profile }
        return nil
    }

    var syncStatusText: LocalizedStringResource {
        switch profile?.syncStatus {
        case .synced: "Signed in with Apple · synced"
        case .syncing: "Signed in with Apple · syncing…"
        case .localOnly: "Signed in with Apple · not synced"
        case nil: "Not signed in"
        }
    }

    /// Giờ nhắc buổi sáng (hôm nay, theo giờ/phút đã lưu) — View định dạng bằng FormatStyle.
    var reminderTime: Date? {
        guard let reminder = settings?.morningReminder else { return nil }
        return calendar.date(bySettingHour: reminder.hour, minute: reminder.minute, second: 0, of: now())
    }

    /// Tên ngôn ngữ hiện tại của app theo chính ngôn ngữ đó ("English").
    var appLanguageName: String {
        let code = Locale.current.language.languageCode?.identifier ?? "en"
        return Locale.current.localizedString(forLanguageCode: code) ?? code
    }

    // MARK: - Actions

    func load() async {
        if case .loaded = state { return }
        state = .loading
        do {
            let settings = try await settingsRepository.settings()
            let profile = try? await auth.currentProfile()
            state = .loaded(Content(profile: profile, settings: settings))
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func reload() async {
        state = .loading
        await load()
    }

    func setJLPTLevel(_ level: JLPTLevel) {
        update { $0.jlptLevel = level }
    }

    func setDailySessionMinutes(_ minutes: Int) {
        update { $0.dailySessionMinutes = minutes }
    }

    func setStrokeChecking(_ checking: StrokeChecking) {
        update { $0.strokeChecking = checking }
    }

    /// Phase 1: chỉ lưu cài đặt, chưa lên lịch thông báo.
    func setMorningReminder(_ isEnabled: Bool) {
        update { $0.morningReminder.isEnabled = isEnabled }
    }

    func setSoundAndHaptics(_ isEnabled: Bool) {
        update { $0.soundAndHaptics = isEnabled }
    }

    func openCredits() {
        router.push(.credits)
    }

    /// Me mở bằng avatar (push trong stack tab đang mở) → Back quay lại màn gốc của tab.
    func back() {
        router.pop()
    }

    func signOut() async {
        guard !isSigningOut else { return }
        isSigningOut = true
        actionError = nil
        defer { isSigningOut = false }
        do {
            try await auth.signOut()
            onSignedOut()
        } catch {
            actionError = error as? AppError ?? .unknown
        }
    }

    // MARK: - Private

    /// Đổi cài đặt ngay trên màn rồi lưu (lần lưu sau huỷ lần trước chưa xong).
    private func update(_ change: (inout UserSettings) -> Void) {
        guard case .loaded(var content) = state else { return }
        change(&content.settings)
        state = .loaded(content)
        actionError = nil
        let newSettings = content.settings
        saveTask?.cancel()
        saveTask = Task { [weak self, settingsRepository] in
            do {
                try await settingsRepository.update(newSettings)
            } catch is CancellationError {
                return
            } catch {
                self?.actionError = error as? AppError ?? .unknown
            }
        }
    }
}
