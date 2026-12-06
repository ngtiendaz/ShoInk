import SwiftUI

/// Chi tiết từ — **toàn màn hình**, dùng chung cả app (2026-12-06, thay bottom sheet: hai lớp cuộn dọc lồng nhau không mượt).
/// Chạm vào bất kỳ từ nào (Notebook, Learn › Deck, Quiz › Missed words) → `Router.showWord(_:)`; `MainTabView` trình bày
/// bằng `fullScreenCover`: không vuốt để đóng, chỉ nút ✕ góc trên phải.
/// Bố cục: thẻ đầu (thông tin + nút nhỏ bên trái, chữ Nhật lớn bên phải) → ký tự → câu ví dụ → nút "Learn to write" ở đáy.
struct WordDetailContent: View {
    @State private var viewModel: WordDetailViewModel

    init(viewModel: WordDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ShoLoadingView()
            case .failed(let error):
                ErrorState(error) { Task { await viewModel.load() } }
            case .loaded(let content):
                loaded(content)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task { await viewModel.load() }
    }

    private func loaded(_ content: WordDetailViewModel.Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                hero(content)
                if !content.characters.isEmpty {
                    charactersSection(content.characters)
                }
                if let example = content.example {
                    exampleSection(example, translation: content.exampleTranslation)
                }
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Spacing.xxs)
            .padding(.bottom, Spacing.lg)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) { learnButton }
    }

    /// Thẻ đầu: bên trái là thông tin (loại từ · cấp, romaji, nghĩa) + nút nhỏ Listen / Save;
    /// bên phải là chữ Nhật lớn có furigana.
    private func hero(_ content: WordDetailViewModel.Content) -> some View {
        let word = content.word
        return ShoCard(elevation: .flat, padding: Spacing.md, cornerRadius: Radius.xl) {
            HStack(alignment: .center, spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack(spacing: Spacing.xxs) {
                        ShoChip(
                            Text(
                                "\(Text(content.partOfSpeech)) · \(word.jlpt.label)",
                                comment: "Part of speech · JLPT level, e.g. \"noun · N2\""),
                            variant: .level)
                        if let status = viewModel.status {
                            ShoChip(Text(status.title), variant: .tag)
                        }
                    }
                    Text(verbatim: word.romaji)
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                    Text(verbatim: content.meaning)
                        .shoTextStyle(.uiBodyLarge)
                        .foregroundStyle(Color.sho.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: Spacing.xs) {
                        ShoIconButton(.listen, accessibilityLabel: "Listen", action: viewModel.listen)
                        ShoIconButton(
                            .save,
                            accessibilityLabel: viewModel.isSaved ? "Remove from review" : "Save to review",
                            filled: viewModel.isSaved
                        ) {
                            Task { await viewModel.toggleSaved() }
                        }
                        .disabled(viewModel.isUpdatingSaved)
                    }
                    .padding(.top, Spacing.xxs)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                FuriganaText(
                    word.furigana.map { FuriganaSegment($0.text, reading: $0.reading) },
                    baseStyle: word.written.count > Metrics.largeGlyphLimit ? .kanjiAnswer : .kanjiCard,
                    readingStyle: .kanaReading, characterSpacing: Spacing.xxxs, alignment: .trailing)
                    .fixedSize()
                    .layoutPriority(1)
            }
        }
    }

    private func charactersSection(_ characters: [WordDetailViewModel.CharacterItem]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Characters")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: Self.gridColumns, spacing: Spacing.xs) {
                ForEach(characters) { item in
                    CharacterTile(character: item.character, meaning: item.meaning, strokeCount: item.strokeCount)
                }
            }
        }
    }

    private func exampleSection(_ example: ExampleSentence, translation: String?) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Example")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .accessibilityAddTraits(.isHeader)
            ShoCard(elevation: .flat, padding: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    ExampleSentenceText(text: example.text, highlight: example.highlight)
                    if let translation {
                        Text(verbatim: translation)
                            .shoTextStyle(.uiBodySmall)
                            .foregroundStyle(Color.sho.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    /// Đáy màn: "Learn to write" → đóng chi tiết, mở màn luyện viết từ này.
    private var learnButton: some View {
        ShoButton("Learn to write", style: .primary, size: .large, leadingIcon: .edit, fullWidth: true) {
            viewModel.learn()
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.sm)
        .padding(.bottom, Spacing.xs)
        .background(Color.sho.bgApp)
    }

    private static let gridColumns = Array(repeating: GridItem(.flexible(), spacing: Spacing.xs), count: 4)
}

private enum Metrics {
    /// Từ dài hơn số chữ này dùng cỡ nhỏ hơn (Kanji/Answer 30) để cột thông tin bên trái không bị bóp.
    static let largeGlyphLimit = 3
}

/// Khung toàn màn hình: hàng trên cùng chỉ có nút đóng ✕ ở góc phải, bên dưới là nội dung chi tiết.
struct WordDetailView: View {
    let viewModel: WordDetailViewModel

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer(minLength: 0)
                ShoIconButton(.close, accessibilityLabel: "Close", action: viewModel.close)
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Spacing.xs)
            .padding(.bottom, Spacing.sm)
            WordDetailContent(viewModel: viewModel)
        }
        .shoScreenBackground()
        .accessibilityAction(.escape, viewModel.close)
    }
}

#Preview {
    let container = AppContainer.preview
    ScreenFactory.wordDetail(id: "w-komorebi", container: container)
        .environment(container)
}
