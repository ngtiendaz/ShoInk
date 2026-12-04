import SwiftUI

/// Onboarding (ONBOARDING_PLAN.md) — 5 màn **toàn màn hình**, chỉ lần đầu mở app, trước Sign in.
/// Mỗi màn: cảnh minh hoạ chuyển động ở trên, tiêu đề + mô tả ở dưới; màn cuối thêm chọn cấp JLPT.
/// Vuốt ngang hoặc bấm Next để chuyển; Skip (góc phải) nhảy tới màn cuối; Get started → Sign in.
/// Cảnh chỉ chạy khi màn đang hiện (`isActive`) và chạy lại mỗi lần quay lại; Reduce Motion → hình tĩnh.
struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel

    init(viewModel: OnboardingViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            TabView(selection: $viewModel.currentStep) {
                ForEach(viewModel.steps) { step in
                    page(step)
                        .tag(step)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            bottomBar
        }
        .shoScreenBackground()
        .sensoryFeedback(.selection, trigger: viewModel.currentStep)
        .task { await viewModel.load() }
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack {
            Spacer()
            Button {
                withAnimation(Metrics.pageAnimation) { viewModel.skip() }
            } label: {
                Text("Skip")
                    .shoTextStyle(.uiButton)
                    .foregroundStyle(Color.sho.textSecondary)
                    .frame(minWidth: ShoSize.touchMin, minHeight: ShoSize.touchMin)
                    .contentShape(Rectangle())
            }
            .buttonStyle(ShoPressableButtonStyle())
            .opacity(viewModel.isLastStep ? 0 : 1)
            .disabled(viewModel.isLastStep)
            .accessibilityHidden(viewModel.isLastStep)
        }
        .padding(.horizontal, Spacing.screen)
        .animation(.easeInOut(duration: Metrics.fadeDuration), value: viewModel.isLastStep)
    }

    // MARK: Page

    private func page(_ step: OnboardingViewModel.Step) -> some View {
        VStack(spacing: Spacing.xxl) {
            OnboardingStage {
                scene(step, isActive: viewModel.currentStep == step)
            }
            VStack(spacing: Spacing.sm) {
                Text(step.title)
                    .shoTextStyle(.uiTitle)
                    .foregroundStyle(Color.sho.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text(step.message)
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(Color.sho.textSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            if step == .journal {
                levelPicker
            }
        }
        .padding(.horizontal, Spacing.xxl)
        .padding(.bottom, Spacing.xl)
    }

    @ViewBuilder
    private func scene(_ step: OnboardingViewModel.Step, isActive: Bool) -> some View {
        switch step {
        case .welcome: OnboardingWelcomeScene(isActive: isActive)
        case .session: OnboardingSessionScene(isActive: isActive)
        case .writing: OnboardingWritingScene(isActive: isActive)
        case .review: OnboardingReviewScene(isActive: isActive)
        case .journal: OnboardingJournalScene(isActive: isActive)
        }
    }

    /// Chọn cấp gọn: một thanh phân đoạn N5…N1 (thumb Ai) + một dòng ghi chú nhỏ.
    private var levelPicker: some View {
        VStack(spacing: Spacing.xs) {
            ShoSegmentedControl(
                "Choose your level",
                selection: Binding(get: { viewModel.selectedLevel }, set: { viewModel.select($0) }),
                segments: viewModel.levels.map { ShoSegment($0, verbatim: $0.label) },
                style: .brand, layout: .fill)
            Text("Your JLPT level. You can change it anytime in Me.")
                .shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textMuted)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: Bottom bar

    private var bottomBar: some View {
        VStack(spacing: Spacing.xl) {
            OnboardingPageDots(count: viewModel.steps.count, current: viewModel.currentIndex)
            ShoButton(
                viewModel.isLastStep ? Text("Get started") : Text("Next"),
                style: .primary, trailingIcon: viewModel.isLastStep ? nil : .next, fullWidth: true,
                isLoading: viewModel.isFinishing
            ) {
                if viewModel.isLastStep {
                    Task { await viewModel.finish() }
                } else {
                    withAnimation(Metrics.pageAnimation) { viewModel.next() }
                }
            }
        }
        .padding(.horizontal, Spacing.xxl)
        .padding(.bottom, Spacing.xs)
    }

    private enum Metrics {
        static let pageAnimation: Animation = .smooth(duration: 0.4)
        static let fadeDuration: Double = 0.2
    }
}

// MARK: - Nội dung từng màn

extension OnboardingViewModel.Step {
    fileprivate var title: LocalizedStringResource {
        switch self {
        case .welcome: LocalizedStringResource("Welcome to ShoInk", comment: "Onboarding 1 title")
        case .session: LocalizedStringResource("15 minutes a day", comment: "Onboarding 2 title")
        case .writing: LocalizedStringResource("Write in the right order", comment: "Onboarding 3 title")
        case .review: LocalizedStringResource("Remember what you save", comment: "Onboarding 4 title")
        case .journal: LocalizedStringResource("Your day, in Japanese", comment: "Onboarding 5 title")
        }
    }

    fileprivate var message: LocalizedStringResource {
        switch self {
        case .welcome:
            LocalizedStringResource(
                "One word. One phrase. Written by hand, every day.", comment: "Onboarding 1 message")
        case .session:
            LocalizedStringResource(
                "Learn a new word, write it, then copy a phrase. Finish all three to earn today's seal.",
                comment: "Onboarding 2 message")
        case .writing:
            LocalizedStringResource(
                "Follow each stroke with your finger. ShoInk checks the order and direction.",
                comment: "Onboarding 3 message")
        case .review:
            LocalizedStringResource(
                "Saved words wait in your Notebook and come back just before you'd forget them.",
                comment: "Onboarding 4 message")
        case .journal:
            LocalizedStringResource(
                "Write a few lines in English, get them back in Japanese, then copy them by hand.",
                comment: "Onboarding 5 message")
        }
    }
}

// MARK: - Page dots

/// Chấm trang: màn hiện tại là viên Ai dài, còn lại chấm tròn.
private struct OnboardingPageDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: Metrics.spacing) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? Color.sho.bgBrand : Color.sho.bgInactive)
                    .frame(width: index == current ? Metrics.activeWidth : Metrics.size, height: Metrics.size)
            }
        }
        .animation(.snappy, value: current)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Page \(current + 1) of \(count)", comment: "Onboarding page indicator"))
    }

    private enum Metrics {
        static let size: CGFloat = 8
        static let activeWidth: CGFloat = 22
        static let spacing: CGFloat = Spacing.xsPlus
    }
}

#Preview {
    ScreenFactory.onboarding(container: .preview)
}
