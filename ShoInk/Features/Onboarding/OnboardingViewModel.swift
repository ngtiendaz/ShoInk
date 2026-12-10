import Foundation
import Observation

/// Onboarding — 6 màn giới thiệu toàn màn hình có Daruma dẫn đường, chỉ lần đầu mở app, trước Sign in
/// (ONBOARDING_PLAN.md, design `Docs/design/screens/OnboardingDaruma.html`).
/// Bấm Next hoặc vuốt ngang để chuyển; Skip nhảy tới màn cuối (mục tiêu ngày + test xếp lớp).
/// Màn cuối: "Find my level" (ghi cờ test xếp lớp) hoặc "Start from N5 Unit 1" → Sign in.
@Observable @MainActor
final class OnboardingViewModel {
    enum Step: Int, CaseIterable, Identifiable, Hashable, Sendable {
        case welcome, path, writing, notebook, ai, goal

        var id: Int { rawValue }
    }

    /// Mục tiêu chọn sẵn khi cài đặt chưa có giá trị hợp lệ.
    static let defaultGoal = 10

    let steps = Step.allCases
    let goalOptions = UserSettings.dailyGoalOptions

    /// Màn đang hiện — gán trực tiếp khi người dùng vuốt (binding của pager).
    var currentStep: Step = .welcome
    private(set) var selectedGoal = OnboardingViewModel.defaultGoal
    private(set) var isFinishing = false

    var isLastStep: Bool { currentStep == steps.last }
    var currentIndex: Int { currentStep.rawValue }

    private let settingsRepository: any SettingsRepository
    private let preferences: any AppPreferencesRepository
    private let onFinished: () -> Void

    init(
        settings: any SettingsRepository, preferences: any AppPreferencesRepository,
        onFinished: @escaping () -> Void
    ) {
        self.settingsRepository = settings
        self.preferences = preferences
        self.onFinished = onFinished
    }

    /// Chọn sẵn mục tiêu đang lưu trong cài đặt nếu nằm trong các lựa chọn.
    func load() async {
        guard let settings = try? await settingsRepository.settings(),
            goalOptions.contains(settings.dailySessionMinutes)
        else { return }
        selectedGoal = settings.dailySessionMinutes
    }

    func go(to step: Step) {
        currentStep = step
    }

    /// Next: sang màn kế (màn cuối có 2 nút riêng → `finish(findLevel:)`).
    func next() {
        guard let next = Step(rawValue: currentStep.rawValue + 1) else { return }
        currentStep = next
    }

    /// Bỏ qua phần giới thiệu nhưng vẫn qua màn cuối để chọn mục tiêu.
    func skip() {
        guard let last = steps.last else { return }
        currentStep = last
    }

    func selectGoal(_ minutes: Int) {
        guard goalOptions.contains(minutes) else { return }
        selectedGoal = minutes
    }

    /// Lưu mục tiêu + cờ test xếp lớp, đánh dấu đã xem → Sign in.
    /// Lỗi lưu mục tiêu không chặn (đổi lại được ở Me › Settings).
    /// - Parameter findLevel: `true` = "Find my level" (làm test xếp lớp sau khi đăng nhập);
    ///   `false` = bắt đầu từ N5 Unit 1.
    func finish(findLevel: Bool) async {
        guard !isFinishing else { return }
        isFinishing = true
        if var settings = try? await settingsRepository.settings() {
            settings.dailySessionMinutes = selectedGoal
            _ = try? await settingsRepository.update(settings)
        }
        await preferences.setPlacementTestRequested(findLevel)
        await preferences.markOnboardingCompleted()
        isFinishing = false
        onFinished()
    }
}
