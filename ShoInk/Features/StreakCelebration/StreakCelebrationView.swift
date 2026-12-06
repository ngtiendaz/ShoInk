import SwiftUI

/// Màn ăn mừng streak (2026-12-06) — nền Ai, mặt trời Shu toả sáng sau ngọn lửa, số ngày đếm lên (N−1 → N),
/// hàng 7 ngày gần nhất với ô hôm nay "đóng dấu" sau cùng, nút Continue sang Session complete.
/// Reduce Motion: hiện thẳng trạng thái cuối, không phóng / đếm.
struct StreakCelebrationView: View {
    @State private var viewModel: StreakCelebrationViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Bước animation: 0 = chưa hiện, 1 = lửa bật lên, 2 = số tăng + ô hôm nay sáng, 3 = chữ + nút hiện.
    @State private var stage = 0
    @State private var glows = false

    init(viewModel: StreakCelebrationViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .shoScreenBackground(.dark)
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ShoLoadingView(tone: .onBrand)
        case .failed(let error):
            VStack(spacing: 0) {
                ErrorState(error, tone: .onBrand) { Task { await viewModel.load() } }
                ShoButton(
                    "Continue", style: .onBrand, textStyle: .uiButtonBold, fullWidth: true,
                    action: viewModel.continueToSummary)
                    .padding(.horizontal, Spacing.screen)
                    .padding(.bottom, Spacing.xxl)
            }
        case .loaded(let content):
            loaded(content)
                .task { await play() }
        }
    }

    private func loaded(_ content: StreakCelebrationViewModel.Content) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            flame
            count(content.streak)
                .padding(.top, Spacing.md)
            week(content.week)
                .padding(.top, Spacing.xxl)
            message
                .padding(.top, Spacing.xl)
            Spacer(minLength: 0)
            ShoButton(
                "Continue", style: .onBrand, textStyle: .uiButtonBold, trailingIcon: .next, fullWidth: true,
                action: viewModel.continueToSummary)
                .opacity(stage >= 3 ? 1 : 0)
                .padding(.horizontal, Spacing.screen)
                .padding(.bottom, Metrics.buttonBottomInset)
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .sensoryFeedback(.success, trigger: stage >= 2)
    }

    // MARK: Parts

    private var flame: some View {
        ZStack {
            SunMotif(.onBrand, diameter: Metrics.sunDiameter)
                .scaleEffect(glows ? Metrics.glowScale : 1)
                .opacity(stage >= 1 ? Metrics.sunOpacity : 0)
            Image(systemName: "flame.fill")
                .font(.system(size: Metrics.flameSize))
                .foregroundStyle(Color.sho.textOnBrand)
                .symbolEffect(.bounce, value: stage >= 2)
                .scaleEffect(stage >= 1 ? 1 : Metrics.flameStartScale)
                .opacity(stage >= 1 ? 1 : 0)
        }
        .frame(height: Metrics.sunDiameter)
        .accessibilityHidden(true)
    }

    private func count(_ streak: Int) -> some View {
        let shown = stage >= 2 ? streak : max(0, streak - 1)
        return VStack(spacing: Spacing.xxs) {
            Text(shown, format: .number)
                .shoTextStyle(.kanjiHero)
                .foregroundStyle(Color.sho.textOnBrand)
                .contentTransition(.numericText(value: Double(shown)))
                .monospacedDigit()
            Text("day streak")
                .shoTextStyle(.uiBodyLarge)
                .foregroundStyle(Color.sho.textGold)
        }
        .opacity(stage >= 1 ? 1 : 0)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(streak)-day streak"))
        .accessibilityAddTraits(.isHeader)
    }

    private func week(_ days: [StreakCelebrationViewModel.WeekDay]) -> some View {
        HStack(spacing: Spacing.sm) {
            ForEach(days) { day in
                let lit = day.isSealed && (!day.isToday || stage >= 2)
                VStack(spacing: Spacing.xs) {
                    Text(verbatim: day.symbol)
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(day.isToday ? Color.sho.textOnBrand : Color.sho.textOnBrandSecondary)
                    ZStack {
                        Circle()
                            .strokeBorder(Color.sho.borderOnBrand.opacity(Metrics.emptyRingOpacity), lineWidth: 1)
                        Circle()
                            .fill(Color.sho.motifSunOnBrand)
                            .scaleEffect(lit ? 1 : 0.2)
                            .opacity(lit ? 1 : 0)
                        Image(systemName: "flame.fill")
                            .font(.system(size: Metrics.dayFlameSize))
                            .foregroundStyle(Color.sho.textOnBrand)
                            .opacity(lit ? 1 : 0)
                    }
                    .frame(width: Metrics.daySize, height: Metrics.daySize)
                }
            }
        }
        .opacity(stage >= 1 ? 1 : 0)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(days.filter(\.isSealed).count) of the last 7 days sealed"))
    }

    private var message: some View {
        VStack(spacing: Spacing.xsPlus) {
            Text("Streak kept!")
                .shoTextStyle(.uiTitle)
                .foregroundStyle(Color.sho.textOnBrand)
            Text("Come back tomorrow to keep the fire going.")
                .shoTextStyle(.uiBody)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Spacing.xxlPlus)
        .opacity(stage >= 3 ? 1 : 0)
        .offset(y: stage >= 3 ? 0 : Spacing.md)
    }

    // MARK: Animation

    private func play() async {
        guard stage == 0 else { return }
        if reduceMotion {
            stage = 3
            return
        }
        withAnimation(.spring(response: 0.55, dampingFraction: 0.6)) { stage = 1 }
        withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { glows = true }
        try? await Task.sleep(for: .milliseconds(750))
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { stage = 2 }
        try? await Task.sleep(for: .milliseconds(650))
        withAnimation(.easeOut(duration: 0.4)) { stage = 3 }
    }
}

private enum Metrics {
    static let sunDiameter: CGFloat = 200
    static let sunOpacity: Double = 0.9
    static let glowScale: CGFloat = 1.08
    static let flameSize: CGFloat = 88
    static let flameStartScale: CGFloat = 0.3
    static let daySize: CGFloat = 34
    static let dayFlameSize: CGFloat = 14
    static let emptyRingOpacity: Double = 0.3
    /// Như Session complete: nút cách mép đáy màn hình 40.
    static let buttonBottomInset: CGFloat = Spacing.xxxl + Spacing.xxs
}

#Preview {
    ScreenFactory.streakCelebration(container: .preview)
}
