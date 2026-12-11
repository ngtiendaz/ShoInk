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
                ShoLoadingView()
            case .failed(let error):
                ErrorState(error) { Task { await viewModel.load() } }
                    .padding(Spacing.screen)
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
                    InlineError(error)
                }
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Spacing.mdMinus)
            .padding(.bottom, Spacing.md)
        }
        .safeAreaInset(edge: .bottom) {
            actions
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.mdMinus)
                .padding(.bottom, Spacing.xs)
        }
    }

    private func japaneseCard(_ entry: JournalEntry) -> some View {
        ShoBrandCard(padding: .brandCardEntry, cornerRadius: Radius.xl, sun: .topCornerLarge) {
            VStack(alignment: .leading, spacing: Spacing.smMinus) {
                HStack(alignment: .center, spacing: Spacing.xs) {
                    Text("In Japanese")
                        .shoTextStyle(.uiOverline)
                        .foregroundStyle(Color.sho.textGold)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    ShoButton(
                        "Listen", style: .onBrand, size: .extraSmall, textStyle: .uiCaptionBold, leadingIcon: .listen,
                        action: viewModel.listen)
                }

                FuriganaText(
                    entry.tokens.map { FuriganaSegment($0.text, reading: $0.reading) },
                    baseColor: Color.sho.textOnBrand,
                    readingColor: Color.sho.textOnBrand)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(verbatim: entry.japaneseText))

                Text(verbatim: entry.sourceText)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textOnBrandSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, Spacing.smMinus)
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(Color.sho.borderOnBrand.opacity(Metrics.dividerOpacity))
                            .frame(height: Metrics.dividerHeight)
                    }
            }
        }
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

    /// 2 cột; thẻ cùng hàng cao bằng nhau (`SelectableWord` giãn theo hàng, hàng ôm thẻ cao nhất).
    private func wordsGrid(_ entry: JournalEntry) -> some View {
        let words = entry.vocabulary
        let rowStarts = Array(stride(from: 0, to: words.count, by: Metrics.gridColumns))
        return Grid(horizontalSpacing: Spacing.xs, verticalSpacing: Spacing.xs) {
            ForEach(rowStarts, id: \.self) { start in
                let row = words[start..<min(start + Metrics.gridColumns, words.count)]
                GridRow {
                    ForEach(row) { word in
                        SelectableWord(
                            kanji: word.written, kana: word.reading, meaning: word.meanings.joined,
                            isSelected: word.isSelected
                        ) {
                            Task { await viewModel.toggle(word) }
                        }
                    }
                    if row.count < Metrics.gridColumns {
                        Color.clear
                            .gridCellUnsizedAxes([.horizontal, .vertical])
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Actions

    /// 2 nút tỉ lệ 1 : 1.4 (JournalEntry.dc.html flex-grow 1 / 1.4), chữ 1 dòng.
    private var actions: some View {
        GeometryReader { proxy in
            let available = max(0, proxy.size.width - Spacing.smMinus)
            let addWidth = available / (1 + Metrics.copyButtonRatio)
            HStack(spacing: Spacing.smMinus) {
                addToReviewButton
                    .frame(width: addWidth)
                ShoButton(
                    "Copy by hand", style: .primary, textStyle: .uiBodyBold, leadingIcon: .edit, fullWidth: true,
                    action: viewModel.copyByHand)
            }
            .lineLimit(1)
        }
        .frame(height: ShoSize.buttonLarge)
    }

    @ViewBuilder
    private var addToReviewButton: some View {
        if viewModel.isAddedToReview {
            ShoButton(
                "Added to review", style: .secondary, textStyle: .uiButtonMedium, leadingIcon: .check, fullWidth: true
            ) {}
            .disabled(true)
        } else {
            ShoButton(
                "Add \(viewModel.reviewableWordIds.count) to review", style: .secondary, textStyle: .uiButtonMedium,
                fullWidth: true, isLoading: viewModel.isAddingToReview
            ) {
                Task { await viewModel.addToReview() }
            }
            .disabled(!viewModel.canAddToReview && !viewModel.isAddingToReview)
        }
    }
}

private enum Metrics {
    /// Lưới từ 2 cột.
    static let gridColumns = 2
    /// Nút "Copy by hand" rộng gấp 1.4 nút "Add N to review".
    static let copyButtonRatio: CGFloat = 1.4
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
