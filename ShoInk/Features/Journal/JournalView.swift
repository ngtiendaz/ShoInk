import SwiftUI

/// 8 · Journal (tab root) — Journal.dc.html.
struct JournalView: View {
    @State private var viewModel: JournalViewModel

    init(viewModel: JournalViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                header
                writeCard
                content
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Metrics.topPadding)
            .padding(.bottom, ShoSize.tabBarContentInset)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(alignment: .topTrailing) {
                SunMotif(.onLight, diameter: Metrics.sunDiameter)
                    .offset(x: Metrics.sunOverhang, y: Metrics.sunTop)
            }
        }
        .shoScreenBackground()
        .task { await viewModel.load() }
    }

    // MARK: - Header

    @ViewBuilder
    private var header: some View {
        if case .loaded(let content) = viewModel.state {
            BrandHeader(japanese: "日記", title: "Journal", style: .plain, accessory: Text("\(content.totalCount) entries"))
                .padding(.horizontal, -Spacing.screen)
        } else {
            BrandHeader(japanese: "日記", title: "Journal", style: .plain)
                .padding(.horizontal, -Spacing.screen)
        }
    }

    // MARK: - Write CTA

    private var writeCard: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        return Button(action: viewModel.writeEntry) {
            HStack(spacing: Spacing.sm) {
                ShoIconView(.add, size: ShoSize.iconMedium)
                    .foregroundStyle(Color.sho.textBrand)
                    .frame(width: ShoSize.touchMin, height: ShoSize.touchMin)
                    .background(Circle().fill(Color.sho.bgApp))
                VStack(alignment: .leading, spacing: Metrics.titleGap) {
                    Text("Write today's entry")
                        .shoTextStyle(.uiButton)
                        .foregroundStyle(Color.sho.textOnBrand)
                    Text("In English — we'll turn it into Japanese")
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textOnBrandSecondary)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.vertical, Spacing.lg)
            .padding(.horizontal, Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.sho.bgBrand)
            .sunMotif(
                .onBrand, diameter: Metrics.ctaSunDiameter, alignment: .bottomTrailing,
                insets: EdgeInsets(top: 0, leading: 0, bottom: -Metrics.ctaSunBottom, trailing: -Metrics.ctaSunTrailing))
            .clipShape(shape)
            .contentShape(shape)
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
    }

    // MARK: - Entries

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .tint(Color.sho.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.xxl)
        case .failed(let error):
            VStack(spacing: Spacing.sm) {
                Text(error.userMessage)
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(Color.sho.textSecondary)
                    .multilineTextAlignment(.center)
                ShoButton("Try again", style: .secondary, size: .medium) {
                    Task { await viewModel.load() }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, Spacing.xxl)
        case .loaded(let content):
            if content.isEmpty {
                emptyState
            } else {
                section("This week", entries: content.thisWeek)
                section("Earlier", entries: content.earlier)
            }
        }
    }

    @ViewBuilder
    private func section(_ title: LocalizedStringKey, entries: [JournalEntry]) -> some View {
        if !entries.isEmpty {
            Text(title)
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .padding(.horizontal, Spacing.xxs)
                .padding(.top, Spacing.xxs)
                .accessibilityAddTraits(.isHeader)
            ForEach(entries) { entry in
                JournalCard(
                    date: entry.date, japanese: entry.japaneseText, english: entry.sourceText,
                    wordCount: entry.vocabulary.count, copiedByHand: entry.copiedByHand
                ) {
                    viewModel.open(entry)
                }
            }
        }
    }

    private var emptyState: some View {
        ShoCard(elevation: .flat) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("No entries yet")
                    .shoTextStyle(.uiBodyStrong)
                    .foregroundStyle(Color.sho.textPrimary)
                Text("Write one to three sentences about your day. We'll turn them into Japanese you can copy by hand.")
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, Spacing.xxs)
    }
}

private enum Metrics {
    /// Journal.dc.html: nội dung bắt đầu 60 từ đỉnh (≈ 6 dưới status bar 54).
    static let topPadding: CGFloat = 6
    /// Mặt trời Sun tint 150, lòi ra mép phải 50, đỉnh ở 36 (tức −18 so với safe area).
    static let sunDiameter: CGFloat = 150
    static let sunOverhang: CGFloat = 50
    static let sunTop: CGFloat = -18
    /// Mặt trời Shu trong thẻ CTA: 110, lòi ra phải 26, dưới 40.
    static let ctaSunDiameter: CGFloat = 110
    static let ctaSunTrailing: CGFloat = 26
    static let ctaSunBottom: CGFloat = 40
    static let titleGap: CGFloat = 2
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.journal(container: container)
    }
    .environment(container)
}
