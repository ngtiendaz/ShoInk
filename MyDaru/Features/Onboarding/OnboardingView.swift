import SwiftUI

/// Onboarding (ONBOARDING_PLAN.md, design `Docs/design/screens/OnboardingDaruma.html`) — 6 màn **toàn màn hình**
/// có Daruma dẫn đường, chỉ lần đầu mở app, trước Sign in.
/// Mỗi màn: cảnh minh hoạ chuyển động ở trên, tiêu đề + mô tả ở dưới; màn cuối thêm chọn mục tiêu ngày.
/// Vuốt ngang hoặc bấm Next để chuyển; Skip (góc phải) nhảy tới màn cuối; màn cuối có 2 nút
/// "Find my level" / "Start from N5 Unit 1" → Sign in.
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
            if step == .goal {
                goalPicker
            }
        }
        .padding(.horizontal, Spacing.xxl)
        .padding(.bottom, Spacing.xl)
    }

    @ViewBuilder
    private func scene(_ step: OnboardingViewModel.Step, isActive: Bool) -> some View {
        switch step {
        case .welcome: OnboardingWelcomeScene(isActive: isActive)
        case .path: OnboardingPathScene(isActive: isActive)
        case .writing: OnboardingWritingScene(isActive: isActive)
        case .notebook: OnboardingNotebookScene(isActive: isActive)
        case .ai: OnboardingAIScene(isActive: isActive)
        case .goal: OnboardingGoalScene(isActive: isActive, goal: viewModel.selectedGoal)
        }
    }

    /// Mục tiêu mỗi ngày: lưới 2 × 2 thẻ (phút + mô tả), thẻ đang chọn viền Ai.
    private var goalPicker: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: Spacing.smMinus), GridItem(.flexible())],
                  spacing: Spacing.smMinus) {
            ForEach(viewModel.goalOptions, id: \.self) { minutes in
                OnboardingGoalOption(
                    minutes: minutes, isSelected: viewModel.selectedGoal == minutes
                ) {
                    viewModel.selectGoal(minutes)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: viewModel.selectedGoal)
    }

    // MARK: Bottom bar

    private var bottomBar: some View {
        VStack(spacing: Spacing.xl) {
            OnboardingPageDots(count: viewModel.steps.count, current: viewModel.currentIndex)
            if viewModel.isLastStep {
                VStack(spacing: Spacing.smMinus) {
                    ShoButton(
                        Text("Find my level · 5 min", comment: "Onboarding last step: start placement test"),
                        style: .primary, fullWidth: true, isLoading: viewModel.isFinishing
                    ) {
                        Task { await viewModel.finish(findLevel: true) }
                    }
                    ShoButton(
                        Text("Start from N5 Unit 1", comment: "Onboarding last step: skip placement test"),
                        style: .secondary, fullWidth: true
                    ) {
                        Task { await viewModel.finish(findLevel: false) }
                    }
                    .disabled(viewModel.isFinishing)
                }
            } else {
                ShoButton(Text("Next"), style: .primary, trailingIcon: .next, fullWidth: true) {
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
        case .welcome: LocalizedStringResource("Welcome to MyDaru", comment: "Onboarding 1 title")
        case .path: LocalizedStringResource("A clear path, N5 and up", comment: "Onboarding 2 title")
        case .writing: LocalizedStringResource("Write in the right order", comment: "Onboarding 3 title")
        case .notebook: LocalizedStringResource("Keep words. Review just in time.", comment: "Onboarding 4 title")
        case .ai: LocalizedStringResource("Practice with Daru", comment: "Onboarding 5 title")
        case .goal: LocalizedStringResource("Set today's goal", comment: "Onboarding 6 title")
        }
    }

    fileprivate var message: LocalizedStringResource {
        switch self {
        case .welcome:
            LocalizedStringResource(
                "Learn Japanese step by step, and write every word by hand.", comment: "Onboarding 1 message")
        case .path:
            LocalizedStringResource(
                "Levels, units and short lessons, with checkpoints to lock in what you learn.",
                comment: "Onboarding 2 message")
        case .writing:
            LocalizedStringResource(
                "Trace it, follow the guide, then write from memory. MyDaru checks every stroke.",
                comment: "Onboarding 3 message")
        case .notebook:
            LocalizedStringResource(
                "Save words from lessons, the dictionary and Daily Reading into your own notebooks.",
                comment: "Onboarding 4 message")
        case .ai:
            LocalizedStringResource(
                "Chat or call in Japanese at your level. Daru turns your English into Japanese you can copy by hand.",
                comment: "Onboarding 5 message")
        case .goal:
            LocalizedStringResource(
                "Then take a 5-minute test so Daru can suggest where to start.", comment: "Onboarding 6 message")
        }
    }
}

// MARK: - Goal option

/// Thẻ chọn mục tiêu ngày: số phút (đậm) + mô tả nhịp học; đang chọn → viền Ai dày.
private struct OnboardingGoalOption: View {
    let minutes: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
        Button(action: action) {
            VStack(alignment: .leading, spacing: Spacing.xxxs) {
                Text("\(minutes) min", comment: "Onboarding goal option: minutes per day")
                    .shoTextStyle(.uiHeadlineBold)
                    .foregroundStyle(Color.sho.textPrimary)
                Text(pace)
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(Color.sho.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.mdMinus)
            .padding(.vertical, Spacing.sm)
            .background(shape.fill(Color.sho.bgSurface))
            .overlay(
                shape.strokeBorder(
                    isSelected ? Color.sho.borderBrand : Color.sho.borderDefault,
                    lineWidth: isSelected ? ShoBorder.emphasis : ShoBorder.hairline))
            .contentShape(shape)
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var pace: LocalizedStringResource {
        switch minutes {
        case ..<10: LocalizedStringResource("Casual", comment: "Onboarding goal pace: 5 min")
        case 10: LocalizedStringResource("Steady · 1 lesson", comment: "Onboarding goal pace: 10 min")
        case 15: LocalizedStringResource("Serious", comment: "Onboarding goal pace: 15 min")
        default: LocalizedStringResource("Intense", comment: "Onboarding goal pace: 20 min")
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
