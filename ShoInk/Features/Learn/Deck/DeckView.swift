import SwiftUI

/// Learn › Deck detail: thẻ đầu (tên, mô tả, tiến độ), 2 thẻ chọn kiểu học, danh sách từ (`LEARN_PLAN.md` §3.2).
struct DeckView: View {
    @State private var viewModel: DeckViewModel

    init(viewModel: DeckViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar(leadingLabel: "Back", onLeading: viewModel.back) {
                if viewModel.deck != nil {
                    TopBarTitle(overlineVerbatim: viewModel.japanese)
                }
            }
            content
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .shoScreenBackground()
        .navigationBarBackButtonHidden()
        .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ShoLoadingView()
        case .failed(let error):
            ErrorState(error) {
                Task { await viewModel.load() }
            }
        case .loaded:
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xxl) {
                    header
                        .padding(.horizontal, Spacing.screen)
                    modes
                        .padding(.horizontal, Spacing.screen)
                    wordList
                }
                .padding(.top, Spacing.md)
                .padding(.bottom, Spacing.xxxl)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var header: some View {
        ShoCard {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack(alignment: .firstTextBaseline) {
                    Text(verbatim: viewModel.japanese)
                        .shoTextStyle(.jpScreenTitle)
                        .foregroundStyle(Color.sho.textPrimary)
                    Spacer(minLength: Spacing.xs)
                    if let level = viewModel.level {
                        ShoChip(verbatim: level, variant: .level)
                    }
                }
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: viewModel.title)
                        .shoTextStyle(.uiHeadline)
                        .foregroundStyle(Color.sho.textPrimary)
                    Text(verbatim: viewModel.summary)
                        .shoTextStyle(.uiBody)
                        .foregroundStyle(Color.sho.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ShoProgressBar(value: viewModel.progress, label: "Deck progress")
                    .padding(.top, Spacing.xxs)
                Text(
                    "\(viewModel.count(.known)) known · \(viewModel.count(.learning)) learning · \(viewModel.count(.new)) new"
                )
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textSecondary)
            }
        }
    }

    private var modes: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            StudyModeCard(
                icon: .flashcards, title: "Flashcards", subtitle: "Flip each card, then sort it",
                isEnabled: viewModel.canStudy, action: viewModel.startFlashcards)
            StudyModeCard(
                icon: .quiz, title: "Quiz", subtitle: "Pick the answer from 4 choices",
                isEnabled: viewModel.canStudy, action: viewModel.startQuiz)
        }
    }

    /// Cùng kiểu thẻ danh sách của Notebook: tiêu đề Overline trong thẻ, hàng `WordRow` + chip trạng thái.
    private var wordList: some View {
        ShoCard(elevation: .flat, padding: 0) {
            VStack(spacing: 0) {
                Text("Words · \(viewModel.wordCount)")
                    .shoTextStyle(.uiOverline)
                    .foregroundStyle(Color.sho.textSecondary)
                    .accessibilityAddTraits(.isHeader)
                    .frame(maxWidth: .infinity, minHeight: ShoSize.buttonExtraSmall, alignment: .leading)
                    .padding(.horizontal, Spacing.xxxs)
                    .padding(.vertical, Spacing.xsPlus)
                ForEach(viewModel.items) { item in
                    WordRow(
                        kanji: item.word.written, kana: item.word.reading, meaning: item.meaning,
                        dueLabel: item.status.chipTitle.map { Text($0) }
                    ) {
                        viewModel.open(item)
                    }
                }
            }
            .padding(.horizontal, Spacing.mdMinus)
            .padding(.top, Spacing.xsPlus)
            .padding(.bottom, Spacing.xxs)
        }
        .padding(.horizontal, Spacing.screen)
    }
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.deck(id: "d-nature", container: container)
    }
    .environment(container)
}
