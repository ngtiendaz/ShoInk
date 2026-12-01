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
            ProgressView()
                .tint(Color.sho.textOnBrand)
        case .failed(let error):
            VStack(spacing: Spacing.md) {
                Text(error.userMessage)
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(Color.sho.textOnBrandSecondary)
                    .multilineTextAlignment(.center)
                ShoButton("Try again", style: .outlineOnBrand, size: .medium) {
                    Task { await viewModel.load() }
                }
                ShoButton("Back to Today", style: .onBrand, size: .medium, action: viewModel.backToToday)
            }
            .padding(.horizontal, Spacing.screen)
        case .loaded(let content):
            loaded(content)
        }
    }

    private func loaded(_ content: SessionCompleteViewModel.Content) -> some View {
        VStack(spacing: 0) {
            VStack(spacing: Metrics.sectionSpacing) {
                Spacer(minLength: 0)
                seal
                header(content)
                stats(content)
                    .padding(.top, Metrics.statsTopPadding)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Metrics.contentSidePadding)

            actions(content)
        }
    }

    private var seal: some View {
        ZStack {
            SunMotif(.onBrand, diameter: Metrics.sunDiameter)
            HankoSeal("完", variant: .onSun, size: .large, animatesIn: true, accessibilityLabel: "Today's seal earned")
        }
    }

    private func header(_ content: SessionCompleteViewModel.Content) -> some View {
        VStack(spacing: Metrics.headerLineSpacing) {
            Text(verbatim: "お疲れさまでした")
                .shoTextStyle(.uiCaption)
                .tracking(Metrics.greetingTracking)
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
        VStack(spacing: Metrics.buttonSpacing) {
            Text("Tomorrow: \(content.tomorrowReviewCount) reviews and a new word")
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
                .multilineTextAlignment(.center)
                .padding(.bottom, Metrics.tomorrowBottomPadding)
            ShoButton("Back to Today", style: .onBrand, fullWidth: true, action: viewModel.backToToday)
            ShoButton(
                "Write a journal entry", style: .outlineOnBrand, leadingIcon: .edit, fullWidth: true,
                action: viewModel.writeJournalEntry)
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.md)
        .padding(.bottom, Spacing.md)
    }
}

private enum Metrics {
    /// Done.dc.html: mặt trời 220, khối nội dung lề 28, khoảng cách 22.
    static let sunDiameter: CGFloat = 220
    static let contentSidePadding: CGFloat = 28
    static let sectionSpacing: CGFloat = 22
    static let headerLineSpacing: CGFloat = 6
    static let statsTopPadding: CGFloat = 6
    static let buttonSpacing: CGFloat = 10
    static let tomorrowBottomPadding: CGFloat = 6
    /// "お疲れさまでした" giãn chữ 0.2em (12pt).
    static let greetingTracking: CGFloat = 2.4
}

#Preview {
    NavigationStack {
        ScreenFactory.sessionComplete(container: .preview)
    }
}
