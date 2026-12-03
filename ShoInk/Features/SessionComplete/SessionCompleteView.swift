import SwiftUI

/// 7 · Session complete — nền Ai, con dấu 完 trên mặt trời Shu, 4 số liệu, nút về Today / viết nhật ký.
struct SessionCompleteView: View {
    @State private var viewModel: SessionCompleteViewModel

    init(viewModel: SessionCompleteViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .shoScreenBackground(.dark)
            .navigationBarBackButtonHidden()
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ShoLoadingView(tone: .onBrand)
        case .failed(let error):
            VStack(spacing: 0) {
                ErrorState(error, tone: .onBrand) {
                    Task { await viewModel.load() }
                }
                ShoButton(
                    "Back to Today", style: .onBrand, textStyle: .uiButtonBold, fullWidth: true,
                    action: viewModel.backToToday)
                    .padding(.horizontal, Spacing.screen)
                    .padding(.bottom, Spacing.xxl)
            }
        case .loaded(let content):
            loaded(content)
        }
    }

    private func loaded(_ content: SessionCompleteViewModel.Content) -> some View {
        VStack(spacing: 0) {
            VStack(spacing: Spacing.xlPlus) {
                Spacer(minLength: 0)
                seal
                header(content)
                stats(content)
                    .padding(.top, Spacing.xsPlus)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Spacing.xxlPlus)

            actions(content)
        }
        // Khối nút đo khoảng cách từ mép đáy màn hình (Done.dc.html: 40), không cộng thêm safe area.
        .ignoresSafeArea(.container, edges: .bottom)
    }

    private var seal: some View {
        ZStack {
            SunMotif(.onBrand, diameter: Metrics.sunDiameter)
            HankoSeal("完", variant: .onSun, size: .large, animatesIn: true, accessibilityLabel: "Today's seal earned")
        }
    }

    private func header(_ content: SessionCompleteViewModel.Content) -> some View {
        VStack(spacing: Spacing.xsPlus) {
            Text(verbatim: "お疲れさまでした")
                .shoTextStyle(.uiCaptionWide)
                .foregroundStyle(Color.sho.textGold)
            Text("Session complete")
                .shoTextStyle(.uiTitle)
                .foregroundStyle(Color.sho.textOnBrand)
                .accessibilityAddTraits(.isHeader)
            Group {
                if content.record.sealEarned {
                    Text("\(content.streak)-day streak · today's seal earned")
                } else {
                    Text("\(content.streak)-day streak")
                }
            }
            .shoTextStyle(.uiBody)
            .foregroundStyle(Color.sho.textOnBrandSecondary)
        }
        .multilineTextAlignment(.center)
    }

    private func stats(_ content: SessionCompleteViewModel.Content) -> some View {
        Grid(horizontalSpacing: Spacing.xs, verticalSpacing: Spacing.xs) {
            GridRow {
                StatCard(value: content.minutes, unit: "min", label: "time today", style: .onBrand)
                StatCard(value: content.charactersWritten, label: "characters written", style: .onBrand)
            }
            GridRow {
                StatCard(value: content.wordsReviewed, label: "words reviewed", style: .onBrand)
                StatCard(value: content.strokeAccuracy, label: "stroke accuracy", style: .onBrand)
            }
        }
    }

    private func actions(_ content: SessionCompleteViewModel.Content) -> some View {
        VStack(spacing: Spacing.smMinus) {
            Text("Tomorrow: \(content.tomorrowReviewCount) reviews and a new word")
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
                .multilineTextAlignment(.center)
                .padding(.bottom, Spacing.xsPlus)
            ShoButton(
                "Back to Today", style: .onBrand, textStyle: .uiButtonBold, fullWidth: true,
                action: viewModel.backToToday)
            ShoButton(
                "Write a journal entry", style: .outlineOnBrand, size: .largeCompact, leadingIcon: .edit,
                fullWidth: true, action: viewModel.writeJournalEntry)
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.md)
        .padding(.bottom, Metrics.actionsBottomInset)
    }
}

private enum Metrics {
    /// Done.dc.html: mặt trời 220 (khối nội dung lề 28 = `Spacing.xxlPlus`, khoảng cách 22 = `Spacing.xlPlus`).
    static let sunDiameter: CGFloat = 220
    /// Done.dc.html: nút dưới cùng cách mép đáy màn hình 40 (đo từ mép màn, không phải safe area).
    static let actionsBottomInset: CGFloat = Spacing.xxxl + Spacing.xxs
}

#Preview {
    NavigationStack {
        ScreenFactory.sessionComplete(container: .preview)
    }
}
