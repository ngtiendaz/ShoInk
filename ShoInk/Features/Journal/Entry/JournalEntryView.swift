import SwiftUI

/// 10 · Entry in Japanese — JournalEntry.dc.html.
struct JournalEntryView: View {
    @State private var viewModel: JournalEntryViewModel

    init(viewModel: JournalEntryViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            switch viewModel.state {
            case .loading:
                ProgressView()
                    .tint(Color.sho.textSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .failed(let error):
                failure(error)
            case .loaded(let entry):
                loaded(entry)
            }
        }
        .shoScreenBackground()
        .task { await viewModel.load() }
    }

    // MARK: - Top bar

    private var topBar: some View {
        TopBar(leadingLabel: "Back", onLeading: viewModel.back) {
            if let entry = viewModel.entry {
                TopBarTitle(
                    overlineVerbatim: entry.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
            }
        } trailing: {
            ShoIconButton(.edit, accessibilityLabel: "Edit English text", action: viewModel.editEnglish)
        }
    }

    // MARK: - Content

    private func loaded(_ entry: JournalEntry) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                japaneseCard(entry)
                wordsHeader
                wordsGrid(entry)
                if let error = viewModel.actionError {
                    Text(error.userMessage)
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textAccentDeep)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Spacing.xxs)
                }
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Metrics.contentTop)
            .padding(.bottom, Spacing.md)
        }
        .safeAreaInset(edge: .bottom) {
            actions(entry)
                .padding(.horizontal, Spacing.screen)
                .padding(.vertical, Spacing.xs)
        }
    }

    private func japaneseCard(_ entry: JournalEntry) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
        return VStack(alignment: .leading, spacing: Metrics.cardGap) {
            HStack(alignment: .center, spacing: Spacing.xs) {
                Text("In Japanese")
                    .shoTextStyle(.uiOverline)
                    .foregroundStyle(Color.sho.textGold)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                if entry.copiedByHand {
                    HankoSeal("書", variant: .onBrand, size: .small, accessibilityLabel: "Copied by hand")
                }
                ShoButton("Listen", style: .onBrand, size: .small, leadingIcon: .listen, action: viewModel.listen)
            }

            FuriganaText(
                entry.tokens.map { FuriganaSegment($0.text, reading: $0.reading) },
                baseColor: Color.sho.textOnBrand,
                readingColor: Color.sho.textGold)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: entry.japaneseText))

            Text(verbatim: entry.sourceText)
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, Metrics.cardGap)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.sho.borderOnBrand.opacity(Metrics.dividerOpacity))
                        .frame(height: Metrics.dividerHeight)
                }
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.lg)
        .padding(.bottom, Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.sho.bgBrand)
        .sunMotif(
            .onBrand, diameter: Metrics.sunDiameter,
            insets: EdgeInsets(top: -Metrics.sunOverhang, leading: 0, bottom: 0, trailing: -Metrics.sunOverhang))
        .clipShape(shape)
    }

    private var wordsHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Words in this entry")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Spacing.xs)
            Text("\(viewModel.selectedCount) selected")
                .shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textSecondary)
        }
        .padding(.horizontal, Spacing.xxs)
        .padding(.top, Spacing.xxs)
    }

    private func wordsGrid(_ entry: JournalEntry) -> some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: Spacing.xs), GridItem(.flexible())],
            spacing: Spacing.xs
        ) {
            ForEach(entry.vocabulary) { word in
                SelectableWord(
                    kanji: word.written, kana: word.reading, meaning: word.meanings.joined,
                    isSelected: word.isSelected
                ) {
                    Task { await viewModel.toggle(word) }
                }
            }
        }
    }

    // MARK: - Actions

    private func actions(_ entry: JournalEntry) -> some View {
        HStack(spacing: Spacing.xs) {
            if viewModel.isAddedToReview {
                ShoButton("Added to review", style: .secondary, leadingIcon: .check, fullWidth: true) {}
                    .disabled(true)
            } else {
                ShoButton("Add \(viewModel.reviewableWordIds.count) to review", style: .secondary, fullWidth: true) {
                    Task { await viewModel.addToReview() }
                }
                .disabled(!viewModel.canAddToReview)
            }
            ShoButton("Copy by hand", style: .primary, leadingIcon: .edit, fullWidth: true, action: viewModel.copyByHand)
                .layoutPriority(1)
        }
    }

    private func failure(_ error: AppError) -> some View {
        VStack(spacing: Spacing.sm) {
            Text(error.userMessage)
                .shoTextStyle(.uiBody)
                .foregroundStyle(Color.sho.textSecondary)
                .multilineTextAlignment(.center)
            ShoButton("Try again", style: .secondary, size: .medium) {
                Task { await viewModel.load() }
            }
        }
        .padding(Spacing.screen)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private enum Metrics {
    /// JournalEntry.dc.html: thẻ cách top bar 14.
    static let contentTop: CGFloat = 14
    /// Khoảng giữa các phần trong thẻ Ai (gap 10).
    static let cardGap: CGFloat = 10
    /// Mặt trời Shu 120, lòi ra góc trên phải 36.
    static let sunDiameter: CGFloat = 120
    static let sunOverhang: CGFloat = 36
    /// Đường chia Washi 16% trên nền Ai.
    static let dividerOpacity: Double = 0.16
    static let dividerHeight: CGFloat = 1
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.journalEntry(id: "j-20261129", container: container)
    }
    .environment(container)
}
