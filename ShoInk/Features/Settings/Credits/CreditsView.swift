import SwiftUI

/// Me › Credits & data licenses (không có file thiết kế — theo design system: TopBar + thẻ phẳng như màn Me).
struct CreditsView: View {
    @State private var viewModel: CreditsViewModel

    init(viewModel: CreditsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar(leadingLabel: "Back", onLeading: viewModel.back) {
                TopBarTitle("Credits & data licenses")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("ShoInk is built on open data and open fonts. Thank you to everyone who makes them.")
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Spacing.xxs)
                    section("Data", credits: viewModel.dataSources)
                    section("Fonts", credits: viewModel.fonts)
                    InfoNote("This early version uses sample data. Full sources are listed here before release.")
                        .padding(.top, Spacing.xs)
                }
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.xl)
                .padding(.bottom, Spacing.xxxl)
            }
        }
        .shoScreenBackground()
    }

    private func section(_ title: LocalizedStringKey, credits: [CreditsViewModel.Credit]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(title)
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .padding(.horizontal, Spacing.xxs)
                .padding(.top, Metrics.sectionTitleTop)
                .accessibilityAddTraits(.isHeader)
            ShoCard(elevation: .flat, padding: 0) {
                VStack(spacing: 0) {
                    ForEach(credits) { credit in
                        row(credit, showsDivider: credit.id != credits.last?.id)
                    }
                }
                .padding(.horizontal, Spacing.md)
            }
        }
    }

    private func row(_ credit: CreditsViewModel.Credit, showsDivider: Bool) -> some View {
        VStack(alignment: .leading, spacing: Metrics.lineGap) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Text(verbatim: credit.name)
                    .shoTextStyle(.uiBodyStrong)
                    .foregroundStyle(Color.sho.textPrimary)
                Spacer(minLength: Spacing.xs)
                Text(verbatim: credit.license)
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(Color.sho.textBrand)
                    .multilineTextAlignment(.trailing)
            }
            Text(credit.purpose)
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textSecondary)
            if let holder = credit.holder {
                Text(verbatim: holder)
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(Color.sho.textMuted)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Spacing.sm)
        .overlay(alignment: .bottom) {
            if showsDivider {
                Rectangle()
                    .fill(Color.sho.borderDivider)
                    .frame(height: Metrics.dividerHeight)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private enum Metrics {
    static let sectionTitleTop: CGFloat = 6
    static let lineGap: CGFloat = 2
    static let dividerHeight: CGFloat = 1
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.credits(container: container)
    }
    .environment(container)
}
