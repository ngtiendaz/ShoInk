import SwiftUI

/// 8 · Journal (tab root) — Journal.dc.html.
struct JournalView: View {
    @State private var viewModel: JournalViewModel

    init(viewModel: JournalViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.mdMinus) {
                header
                writeCard
                content
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Spacing.xsPlus)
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
        Button(action: viewModel.writeEntry) {
            ShoBrandCard(sun: .bottomCorner) {
                HStack(spacing: Spacing.mdMinus) {
                    ShoIconView(.add, size: ShoSize.iconMedium)
                        .foregroundStyle(Color.sho.textBrand)
                        .frame(width: ShoSize.touchMin, height: ShoSize.touchMin)
                        .background(Circle().fill(Color.sho.bgApp))
                    VStack(alignment: .leading, spacing: Spacing.xxxs) {
                        Text("Write today's entry")
                            .shoTextStyle(.uiButtonBold)
                            .foregroundStyle(Color.sho.textOnBrand)
                        Text("In English — we'll turn it into Japanese")
                            .shoTextStyle(.uiCallout)
                            .foregroundStyle(Color.sho.textOnBrandSecondary)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
            }
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .combine)
    }

    // MARK: - Entries

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ShoLoadingView()
                .padding(.top, Spacing.xxl)
        case .failed(let error):
            ErrorState(error) { Task { await viewModel.load() } }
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
    /// Mặt trời Sun tint 150, lòi ra mép phải 50, đỉnh ở 36 (tức −18 so với safe area).
    static let sunDiameter: CGFloat = 150
    static let sunOverhang: CGFloat = 50
    static let sunTop: CGFloat = -18
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.journal(container: container)
    }
    .environment(container)
}
