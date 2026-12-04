import Foundation
import Observation

/// Onboarding — 5 màn giới thiệu toàn màn hình, chỉ lần đầu mở app, trước Sign in (ONBOARDING_PLAN.md).
/// Bấm Next hoặc vuốt ngang để chuyển; Skip nhảy tới màn cuối (chọn cấp JLPT); Get started → Sign in.
@Observable @MainActor
final class OnboardingViewModel {
    enum Step: Int, CaseIterable, Identifiable, Hashable, Sendable {
        case welcome, session, writing, review, journal

        var id: Int { rawValue }
    }

    let steps = Step.allCases
    let levels = JLPTLevel.allCases

    /// Màn đang hiện — gán trực tiếp khi người dùng vuốt (binding của pager).
    var currentStep: Step = .welcome
    private(set) var selectedLevel: JLPTLevel = .n5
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

    /// Chọn sẵn cấp đang lưu trong cài đặt.
    func load() async {
        guard let settings = try? await settingsRepository.settings() else { return }
        selectedLevel = settings.jlptLevel
    }

    func go(to step: Step) {
        currentStep = step
    }

    /// Next: sang màn kế (màn cuối: nút thành "Get started" → `finish()`).
    func next() {
        guard let next = Step(rawValue: currentStep.rawValue + 1) else { return }
        currentStep = next
    }

    /// Bỏ qua phần giới thiệu nhưng vẫn qua màn cuối để chọn cấp.
    func skip() {
        guard let last = steps.last else { return }
        currentStep = last
    }

    func select(_ level: JLPTLevel) {
        selectedLevel = level
    }

    /// Lưu cấp + đánh dấu đã xem → Sign in. Lỗi lưu cấp không chặn (cấp đổi lại được ở Me).
    func finish() async {
        guard !isFinishing else { return }
        isFinishing = true
        if var settings = try? await settingsRepository.settings() {
            settings.jlptLevel = selectedLevel
            _ = try? await settingsRepository.update(settings)
        }
        await preferences.markOnboardingCompleted()
        isFinishing = false
        onFinished()
    }
}
