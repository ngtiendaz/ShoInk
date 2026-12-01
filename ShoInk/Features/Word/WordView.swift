import SwiftUI

/// 2 · Word of the day (Word.dc.html) — chữ lớn có furigana, ký tự, thứ tự nét, ví dụ, "Start writing".
struct WordView: View {
    @State private var viewModel: WordViewModel

    init(viewModel: WordViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            Group {
                switch viewModel.state {
                case .loading:
                    ProgressView()
                        .tint(Color.sho.textSecondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .failed(let error):
                    failure(error)
                case .loaded(let content):
                    loaded(content)
                }
            }
        }
        .shoScreenBackground()
        .task { await viewModel.load() }
    }

    private var topBar: some View {
        TopBar(leadingLabel: "Back", onLeading: viewModel.goBack) {
            TopBarTitle(overline: "Word of the day")
        } trailing: {
            ShoIconButton(
                .save,
                accessibilityLabel: viewModel.isSaved ? "Remove from review" : "Save to review",
                filled: viewModel.isSaved
            ) {
                Task { await viewModel.toggleSaved() }
            }
            .disabled(viewModel.isUpdatingSaved)
        }
    }

    // MARK: Loaded

    private func loaded(_ content: WordViewModel.Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                hero(content)
                charactersSection(content.characters)
                if let character = viewModel.selectedCharacter {
                    strokeOrderSection(character)
                }
                if let example = content.example {
                    exampleSection(example, translation: content.exampleTranslation)
                }
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Spacing.xs)
            .padding(.bottom, Spacing.xxl)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) {
            ShoButton("Start writing", style: .primary, leadingIcon: .edit, fullWidth: true) {
                viewModel.startWriting()
            }
            .padding(.horizontal, Spacing.screen)
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.xs)
            .background {
                LinearGradient(
                    colors: [Color.sho.bgApp.opacity(0), Color.sho.bgApp],
                    startPoint: .top, endPoint: UnitPoint(x: 0.5, y: Metrics.ctaFadeEnd)
                )
                .ignoresSafeArea()
            }
        }
    }

    private func hero(_ content: WordViewModel.Content) -> some View {
        let word = content.word
        return VStack(spacing: Metrics.heroGap) {
            FuriganaText(
                [FuriganaSegment(word.written, reading: word.reading)],
                baseStyle: .kanjiHero, readingStyle: .kanaReading, alignment: .center)
            HStack(spacing: Spacing.xs) {
                Text(verbatim: word.romaji)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textPrimary)
                ShoChip(verbatim: "\(word.partOfSpeech) · \(word.jlpt.label)", variant: .level)
                ShoChip("Listen", variant: .status, icon: .listen, action: viewModel.listen)
            }
            Text(verbatim: content.meaning)
                .shoTextStyle(.uiBodyLarge)
                .foregroundStyle(Color.sho.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Metrics.meaningTop)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.lg)
        .sunMotif(
            .onLight, diameter: Metrics.sunDiameter, alignment: .top,
            insets: EdgeInsets(top: Metrics.sunTop, leading: 0, bottom: 0, trailing: 0))
    }

    private func charactersSection(_ characters: [WordViewModel.CharacterItem]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Characters")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: Spacing.xs), count: Metrics.characterColumns),
                spacing: Spacing.xs
            ) {
                ForEach(characters) { item in
                    Button {
                        viewModel.select(item.id)
                    } label: {
                        CharacterTile(
                            character: item.kanji.character,
                            meaning: item.meaning,
                            strokeCount: item.kanji.strokeCount,
                            state: item.id == viewModel.selectedIndex ? .selected : .default)
                    }
                    .buttonStyle(ShoPressableButtonStyle())
                }
            }
        }
    }

    private func strokeOrderSection(_ item: WordViewModel.CharacterItem) -> some View {
        ShoCard(elevation: .flat, padding: Metrics.strokeCardPadding, cornerRadius: Radius.lg) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                    Text("Stroke order · \(item.kanji.character)")
                        .shoTextStyle(.uiOverline)
                        .foregroundStyle(Color.sho.textSecondary)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    readings(item)
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                }
                .padding(.horizontal, Metrics.strokeHeaderInset)

                if let strokes = item.kanji.strokes, !strokes.isEmpty {
                    ScrollView(.horizontal) {
                        HStack(spacing: Spacing.xs) {
                            ForEach(strokes.indices, id: \.self) { index in
                                StrokeOrderTile(strokes: strokes, strokeIndex: index)
                                    .frame(width: Metrics.strokeTile, height: Metrics.strokeTile)
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                } else {
                    InfoNote("Stroke order coming soon")
                }
            }
        }
    }

    @ViewBuilder
    private func readings(_ item: WordViewModel.CharacterItem) -> some View {
        switch (item.onyomi, item.kunyomi) {
        case let (on?, kun?): Text("On \(on) · Kun \(kun)")
        case let (on?, nil): Text("On \(on)")
        case let (nil, kun?): Text("Kun \(kun)")
        case (nil, nil): EmptyView()
        }
    }

    private func exampleSection(_ example: ExampleSentence, translation: String?) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text("Example")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .accessibilityAddTraits(.isHeader)
            ExampleSentenceText(text: example.text, highlight: example.highlight)
            if let translation {
                Text(verbatim: translation)
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(Color.sho.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.xxs)
    }

    private func failure(_ error: AppError) -> some View {
        VStack(spacing: Spacing.md) {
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

    private enum Metrics {
        /// Word.dc.html: gap 10 trong khối hero.
        static let heroGap: CGFloat = 10
        static let meaningTop: CGFloat = 2
        /// Mặt trời Sun tint 230, giữa trên, cao hơn đỉnh hero một chút (top 92 trên màn).
        static let sunDiameter: CGFloat = 230
        static let sunTop: CGFloat = -24
        static let characterColumns = 4
        /// Thẻ thứ tự nét: padding 14, ô nét ~74 (4 ô vừa một hàng trên iPhone 390pt).
        static let strokeCardPadding: CGFloat = 14
        static let strokeHeaderInset: CGFloat = 2
        static let strokeTile: CGFloat = 74
        /// Dải mờ phía trên nút "Start writing".
        static let ctaFadeEnd: CGFloat = 0.35
    }
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.word(id: "w-komorebi", container: container)
    }
}
