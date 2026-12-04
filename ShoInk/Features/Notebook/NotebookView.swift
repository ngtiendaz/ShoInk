import SwiftUI

/// 5 · Notebook — gốc của tab Notebook: ô tra từ, ba thẻ số liệu làm bộ chọn mục (words / characters / phrases,
/// thẻ đang chọn nền Ai), nội dung mục đang chọn. Chạm từ → bottom sheet chi tiết → "Learn to write".
/// Ôn tập nằm ở đây (2026-12-04): thẻ "Due for review" / hàng "Review" đầu màn → màn Review (push trong stack Notebook).
struct NotebookView: View {
    @State private var viewModel: NotebookViewModel

    init(viewModel: NotebookViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .shoScreenBackground()
            // Các tab luôn nằm trong cây view nên `.onAppear` chỉ chạy một lần: tải lại khi tab được chọn.
            .task(id: viewModel.isTabSelected) { await viewModel.appear() }
            .hidesTabBar(viewModel.presentedWord != nil)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ShoLoadingView()
        case .failed(let error):
            ErrorState(error) {
                Task { await viewModel.load() }
            }
        case .loaded(let content):
            loaded(content)
        }
    }

    private func loaded(_ content: NotebookViewModel.Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.mdMinus) {
                BrandHeader(japanese: "手帳", title: "Notebook", style: .plain)
                VStack(spacing: Spacing.mdMinus) {
                    ShoSearchField(text: $viewModel.query, placeholder: "Search in English, kana or kanji")
                    if viewModel.search == .idle {
                        reviewEntry(content.dueWords)
                        sectionPicker(content)
                        switch viewModel.section {
                        case .words: wordsSection(content)
                        case .characters: charactersSection(content.characters)
                        case .phrases: phrasesSection(content.phrases)
                        }
                    } else {
                        searchResults
                    }
                }
                .padding(.horizontal, Spacing.screen)
            }
            .padding(.top, Spacing.xs)
            .padding(.bottom, ShoSize.tabBarContentInset)
            .screenSun(.onLight)
        }
        .shoRefreshable { await viewModel.load() }
        .readsScreenSafeArea()
        .scrollDismissesKeyboard(.immediately)
        .wordDetailSheet(item: $viewModel.presentedWord, makeViewModel: viewModel.detailViewModel(for:))
    }

    // MARK: Bộ chọn mục

    private func sectionPicker(_ content: NotebookViewModel.Content) -> some View {
        HStack(spacing: Spacing.xs) {
            sectionCard(.words, value: content.words.count, label: "words")
            sectionCard(.characters, value: content.characters.count, label: "characters")
            sectionCard(.phrases, value: content.phrases.count, label: "phrases")
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func sectionCard(_ section: NotebookViewModel.Section, value: Int, label: LocalizedStringKey) -> some View {
        let isSelected = viewModel.section == section
        return StatCard(
            value: value.formatted(), label: label, style: isSelected ? .brand : .surface, isSelected: isSelected
        ) {
            withAnimation(.snappy(duration: Metrics.selectDuration)) { viewModel.select(section) }
        }
        .sensoryFeedback(.selection, trigger: isSelected)
    }

    // MARK: Words

    @ViewBuilder
    private func wordsSection(_ content: NotebookViewModel.Content) -> some View {
        listCard(title: "All words · \(content.words.count)") {
            if content.words.isEmpty {
                emptyText("Save a word to see it here.")
            } else {
                ForEach(content.words) { item in
                    WordRow(
                        kanji: item.kanji, kana: item.kana, meaning: item.meaning,
                        dueLabel: item.status.map { Text($0.title) }
                    ) {
                        viewModel.open(item)
                    }
                }
            }
        }
    }

    /// Lối vào ôn tập, luôn ở đầu Notebook: có thẻ đến hạn → thẻ "Due for review" + "Review now";
    /// không có → một hàng "Review · Nothing due" (màn Review vẫn mở được, hiện thông báo trống).
    @ViewBuilder
    private func reviewEntry(_ dueWords: [NotebookViewModel.DueWord]) -> some View {
        if dueWords.isEmpty {
            ListRow("Review", icon: .review, value: "Nothing due", showsChevron: true, action: viewModel.reviewNow)
        } else {
            dueForReview(dueWords)
        }
    }

    private func dueForReview(_ dueWords: [NotebookViewModel.DueWord]) -> some View {
        listCard(title: "Due for review · \(dueWords.count)") {
            ForEach(dueWords) { word in
                WordRow(kanji: word.kanji, kana: word.kana, meaning: word.meaning, dueLabel: word.dueLabel) {
                    viewModel.open(word)
                }
            }
        } accessory: {
            ShoButton("Review now", style: .primary, size: .extraSmall, action: viewModel.reviewNow)
        }
    }

    // MARK: Characters

    private func charactersSection(_ characters: [NotebookViewModel.CharacterItem]) -> some View {
        listCard(title: "Characters · \(characters.count)") {
            if characters.isEmpty {
                emptyText("Characters from your saved words will show up here.")
            } else {
                LazyVGrid(columns: Metrics.characterColumns, spacing: Spacing.xs) {
                    ForEach(characters) { item in
                        Button {
                            viewModel.open(item)
                        } label: {
                            CharacterTile(character: item.character, meaning: item.meaning, strokeCount: item.strokeCount)
                        }
                        .buttonStyle(ShoPressableButtonStyle())
                    }
                }
                .padding(.bottom, Spacing.sm)
            }
        }
    }

    // MARK: Phrases

    @ViewBuilder
    private func phrasesSection(_ phrases: [NotebookViewModel.PhraseItem]) -> some View {
        if phrases.isEmpty {
            listCard(title: "Phrases · 0") {
                emptyText("Phrases you copy by hand will show up here.")
            }
        } else {
            VStack(spacing: Spacing.xs) {
                ForEach(phrases) { item in
                    Button {
                        viewModel.open(item)
                    } label: {
                        NotebookPhraseRow(text: item.text, reading: item.reading, kind: item.kind, meaning: item.meaning)
                    }
                    .buttonStyle(ShoPressableButtonStyle())
                }
            }
        }
    }

    // MARK: Search

    @ViewBuilder
    private var searchResults: some View {
        switch viewModel.search {
        case .idle:
            EmptyView()
        case .searching:
            ShoLoadingView()
                .frame(height: Metrics.searchPlaceholderHeight)
        case .failed:
            ErrorState(.unknown) { viewModel.clearSearch() }
        case .results(let items) where items.isEmpty:
            Text("No words match \u{201C}\(viewModel.query)\u{201D}.")
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.xxl)
        case .results(let items):
            listCard(title: "Results · \(items.count)") {
                ForEach(items) { item in
                    WordRow(
                        kanji: item.kanji, kana: item.kana, meaning: item.meaning,
                        dueLabel: item.status.map { Text($0.title) }, showsChevron: true
                    ) {
                        viewModel.open(item)
                    }
                }
            }
        }
    }

    // MARK: Helpers

    /// Thẻ phẳng: tiêu đề overline (+ phụ kiện bên phải) rồi các hàng.
    private func listCard<Rows: View>(
        title: LocalizedStringKey, @ViewBuilder rows: () -> Rows
    ) -> some View {
        listCard(title: title, rows: rows) { EmptyView() }
    }

    private func listCard<Rows: View, Accessory: View>(
        title: LocalizedStringKey, @ViewBuilder rows: () -> Rows, @ViewBuilder accessory: () -> Accessory
    ) -> some View {
        ShoCard(elevation: .flat, padding: 0) {
            VStack(spacing: 0) {
                HStack {
                    Text(title)
                        .shoTextStyle(.uiOverline)
                        .foregroundStyle(Color.sho.textSecondary)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: Spacing.xs)
                    accessory()
                }
                .frame(minHeight: ShoSize.buttonExtraSmall)
                .padding(.horizontal, Spacing.xxxs)
                .padding(.vertical, Spacing.xsPlus)
                rows()
            }
            .padding(.horizontal, Spacing.mdMinus)
            .padding(.top, Spacing.xsPlus)
            .padding(.bottom, Spacing.xxs)
        }
    }

    private func emptyText(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .shoTextStyle(.uiCallout)
            .foregroundStyle(Color.sho.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.xxxs)
            .padding(.bottom, Spacing.sm)
    }
}

private enum Metrics {
    /// Chỗ cho vòng quay khi đang tra (giữ layout không nhảy).
    static let searchPlaceholderHeight: CGFloat = 120
    static let selectDuration: Double = 0.25
    static let characterColumns = Array(repeating: GridItem(.flexible(), spacing: Spacing.xs), count: 4)
}

#Preview {
    NavigationStack {
        ScreenFactory.notebook(container: .preview)
    }
}
