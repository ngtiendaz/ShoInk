import SwiftUI

/// 5 · Notebook — kiểu D (`design/screens/NotebookShelf.html`, chốt 2026-12-10): bỏ ô tra từ (tra ở tab Dictionary);
/// grid 2×2 số liệu: words / characters / phrases (chọn mục, ô đang chọn nền Ai) + "to review" (nền Shu khi có thẻ
/// đến hạn → màn Review, push trong stack Notebook); kệ "My notebooks" (sổ da cuộn ngang + ô New notebook);
/// cuối là danh sách mục đang chọn. Chạm từ → chi tiết từ toàn màn hình (`Router.showWord`).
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
            // Pop về từ My notebooks: cập nhật kệ (có thể vừa tạo sổ).
            .onAppear { Task { await viewModel.refreshNotebooks() } }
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
                    statGrid(content)
                    shelf(content.notebooks)
                    switch viewModel.section {
                    case .words: wordsSection(content)
                    case .characters: charactersSection(content.characters)
                    case .phrases: phrasesSection(content.phrases)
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
    }

    // MARK: Grid số liệu

    private func statGrid(_ content: NotebookViewModel.Content) -> some View {
        LazyVGrid(columns: Metrics.statColumns, spacing: Spacing.xsPlus) {
            sectionTile(.words, value: content.words.count, label: "words", glyph: "語")
            sectionTile(.characters, value: content.characters.count, label: "characters", glyph: "字")
            sectionTile(.phrases, value: content.phrases.count, label: "phrases", glyph: "句")
            NotebookStatTile(
                value: content.dueCount,
                label: content.dueCount > 0
                    ? LocalizedStringResource(
                        "to review · ~\(max(1, (content.dueCount + 4) / 5)) min",
                        comment: "Notebook stat tile: cards due, estimated minutes")
                    : LocalizedStringResource("all reviewed", comment: "Notebook stat tile: nothing due"),
                glyph: "復",
                style: content.dueCount > 0 ? .accent : .surface,
                action: viewModel.reviewNow)
        }
    }

    private func sectionTile(
        _ section: NotebookViewModel.Section, value: Int, label: LocalizedStringResource, glyph: String
    ) -> some View {
        let isSelected = viewModel.section == section
        return NotebookStatTile(value: value, label: label, glyph: glyph, style: isSelected ? .selected : .surface) {
            withAnimation(.snappy(duration: Metrics.selectDuration)) { viewModel.select(section) }
        }
        .sensoryFeedback(.selection, trigger: isSelected)
    }

    // MARK: Kệ sổ tay

    /// "My notebooks" + "See all ›" (→ lưới My notebooks): bìa sổ da cuộn ngang tràn mép màn + ô "New notebook"
    /// (→ My notebooks, mở sẵn sheet tạo sổ). Chạm một cuốn: TẠM chưa có màn trong sổ.
    private func shelf(_ notebooks: [UserNotebook]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader("My notebooks") {
                Button(action: viewModel.openAllNotebooks) {
                    HStack(spacing: Spacing.xxxs) {
                        Text("See all")
                        ShoIconView(.forward, size: ShoSize.iconSmall)
                    }
                    .shoTextStyle(.uiCalloutBold)
                    .foregroundStyle(Color.sho.textBrand)
                    .contentShape(Rectangle())
                }
                .buttonStyle(ShoPressableButtonStyle())
            }
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: Spacing.md) {
                    ForEach(notebooks) { notebook in
                        NotebookShelfItem(
                            name: notebook.name, japaneseName: notebook.japaneseName, wordCount: notebook.wordCount,
                            cover: notebook.cover)
                    }
                    Button(action: viewModel.createNotebook) {
                        NewNotebookTile()
                    }
                    .buttonStyle(ShoPressableButtonStyle())
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            .contentMargins(.horizontal, Spacing.screen, for: .scrollContent)
            .padding(.horizontal, -Spacing.screen)
        }
        .padding(.top, Spacing.xs)
        .padding(.bottom, Spacing.xs)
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
    static let selectDuration: Double = 0.25
    static let statColumns = Array(repeating: GridItem(.flexible(), spacing: Spacing.xsPlus), count: 2)
    static let characterColumns = Array(repeating: GridItem(.flexible(), spacing: Spacing.xs), count: 4)
}

#Preview {
    NavigationStack {
        ScreenFactory.notebook(container: .preview)
    }
}
