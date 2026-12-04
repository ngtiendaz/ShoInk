import SwiftUI

/// Notebook › bottom sheet chi tiết từ (mở từ kết quả tìm kiếm hoặc danh sách Learning / Known).
/// Bố cục: thẻ đầu (thông tin + nút nhỏ bên trái, chữ Nhật lớn bên phải) → ký tự → câu ví dụ → nút "Learn to write" ở đáy.
struct WordDetailSheet: View {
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
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Radius.pad)
        .presentationBackground(Color.sho.bgApp)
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
            .padding(.top, Spacing.xxl)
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

    /// Đáy sheet: "Learn to write" → đóng sheet, mở màn luyện viết từ này.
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

extension View {
    /// Trình bày `WordDetailSheet` khi `item` khác `nil`. `makeViewModel` chỉ được gọi khi sheet mở.
    func wordDetailSheet(
        item: Binding<WordDetailItem?>,
        makeViewModel: @escaping (WordDetailItem) -> WordDetailViewModel
    ) -> some View {
        sheet(item: item) { item in
            WordDetailSheet(viewModel: makeViewModel(item))
        }
    }
}

#Preview {
    Color.sho.bgApp
        .sheet(isPresented: .constant(true)) {
            WordDetailSheet(
                viewModel: WordDetailViewModel(
                    wordId: "w-komorebi", words: AppContainer.preview.words, reviews: AppContainer.preview.reviews,
                    speech: AppContainer.preview.speech, onLearn: { _ in }))
        }
}
