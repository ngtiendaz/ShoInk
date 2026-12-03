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
                    ShoLoadingView()
                case .failed(let error):
                    ErrorState(error) { Task { await viewModel.load() } }
                case .loaded(let content):
                    loaded(content)
                }
            }
        }
        // Mặt trời Sun tint đặt ở nền màn (không trong ScrollView) để không bị cắt dưới TopBar.
        .background(alignment: .top) {
            if case .loaded = viewModel.state {
                SunMotif(.onLight, diameter: Metrics.sunDiameter)
                    .padding(.top, Metrics.sunTop)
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
            ShoButton("Start writing", style: .primary, size: .extraLarge, leadingIcon: .edit, fullWidth: true) {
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
        return VStack(spacing: Spacing.smMinus) {
            // Furigana từng chữ: 木/こ 漏/も れ 日/び.
            FuriganaText(
                word.furigana.map { FuriganaSegment($0.text, reading: $0.reading) },
                baseStyle: .kanjiHero, readingStyle: .kanaReading, characterSpacing: Spacing.xxxs,
                alignment: .center)
            HStack(spacing: Spacing.xs) {
                Text(verbatim: word.romaji)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textPrimary)
                ShoChip(
                    Text("\(Text(content.partOfSpeech)) · \(word.jlpt.label)", comment: "Part of speech · JLPT level, e.g. \"noun · N2\""),
                    variant: .level)
                listenButton
            }
            Text(verbatim: content.meaning)
                .shoTextStyle(.uiBodyLarge)
                .foregroundStyle(Color.sho.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Spacing.xxxs)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.lg)
    }

    /// Nút "Listen" (Word.dc.html: nền Ai, cao 34, 13 Regular) — giữ hình 34pt, vùng chạm 44pt.
    private var listenButton: some View {
        Button(action: viewModel.listen) {
            ShoChip("Listen", variant: .promptSelected, icon: .listen)
                .frame(minHeight: ShoSize.touchMin)
                .contentShape(Rectangle())
        }
        .buttonStyle(ShoPressableButtonStyle())
    }

    private func charactersSection(_ characters: [WordViewModel.CharacterItem]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Characters")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: Self.gridColumns, spacing: Spacing.xs) {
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
        ShoCard(elevation: .flat, padding: Spacing.mdMinus, cornerRadius: Radius.mdPlus) {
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
                .padding(.horizontal, Spacing.xxxs)

                if let strokes = item.kanji.strokes, !strokes.isEmpty {
                    // Lưới 4 cột lấp đầy chiều ngang thẻ; chữ nhiều nét xuống hàng.
                    LazyVGrid(columns: Self.gridColumns, spacing: Spacing.xs) {
                        ForEach(strokes.indices, id: \.self) { index in
                            StrokeOrderTile(strokes: strokes, strokeIndex: index)
                        }
                    }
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
                    .shoTextStyle(.uiBodySmall)
                    .foregroundStyle(Color.sho.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.xxs)
    }

    /// Lưới 4 cột (ký tự + thứ tự nét), gap 8.
    private static let gridColumns = Array(
        repeating: GridItem(.flexible(), spacing: Spacing.xs), count: Metrics.gridColumns)

    private enum Metrics {
        /// Mặt trời Sun tint 230, giữa trên; Word.dc.html: top 92 trên màn = 38 dưới mép safe area (54).
        static let sunDiameter: CGFloat = 230
        static let sunTop: CGFloat = 38
        static let gridColumns = 4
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
