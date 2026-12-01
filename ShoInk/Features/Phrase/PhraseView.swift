import SwiftUI

/// 4 · Copy the phrase (Phrase.dc.html) — cũng dùng để chép tay bài nhật ký.
struct PhraseView: View {
    @State private var viewModel: PhraseViewModel

    init(viewModel: PhraseViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private enum Metrics {
        /// Khoảng từ top bar tới thẻ câu (spec 14).
        static let contentTopPadding: CGFloat = 14
        /// Thẻ câu: bo 24, nghĩa cách dòng trên 6 (trừ spacing 4).
        static let cardRadius: CGFloat = 24
        static let meaningTopPadding: CGFloat = 2
        /// Mặt trời Shu ở góc thẻ: đường kính 110, lệch ra ngoài 30.
        static let sunDiameter: CGFloat = 110
        static let sunOffset: CGFloat = -30
        /// Khoảng giữa con dấu nhỏ và chú thích (spec 10).
        static let footerSpacing: CGFloat = 10
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                VStack(spacing: 0) {
                    topBar
                    ProgressView()
                        .tint(Color.sho.textSecondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            case .failed(let error):
                VStack(spacing: Spacing.md) {
                    topBar
                    Spacer()
                    Text(error.userMessage)
                        .shoTextStyle(.uiBody)
                        .foregroundStyle(Color.sho.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Spacing.screen)
                    ShoButton("Try again", style: .secondary, size: .medium) {
                        Task { await viewModel.load() }
                    }
                    Spacer()
                }
            case .loaded(let content):
                loaded(content)
            }
        }
        .shoScreenBackground()
        .task { await viewModel.load() }
    }

    // MARK: Top bar

    private var topBar: some View {
        TopBar(leadingLabel: "Back", onLeading: viewModel.back) {
            if viewModel.isJournal {
                TopBarTitle(overline: "Journal entry")
            } else {
                TopBarTitle(overline: "Phrase of the day")
            }
        } trailing: {
            ShoIconButton(
                .listen,
                accessibilityLabel: viewModel.isJournal ? "Listen to entry" : "Listen to phrase",
                action: viewModel.listen)
        }
    }

    // MARK: Loaded

    private func loaded(_ content: PhraseViewModel.Content) -> some View {
        VStack(spacing: 0) {
            topBar
            VStack(spacing: Spacing.md) {
                card(content)
                    .layoutPriority(1)
                if let completion = viewModel.completion {
                    completionView(completion, total: content.characters.count)
                } else {
                    copyArea
                    footer(content)
                    Spacer(minLength: 0)
                }
            }
            .padding(.top, Metrics.contentTopPadding)
            .padding(.horizontal, Spacing.screen)

            if viewModel.completion == nil {
                if let error = viewModel.actionError {
                    errorView(error)
                }
                toolbar
            }
        }
    }

    private func card(_ content: PhraseViewModel.Content) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: content.text)
                .shoTextStyle(.jpPhrase)
                .foregroundStyle(Color.sho.textOnBrand)
            Text(verbatim: content.subtitle)
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
            Text(verbatim: content.meaning)
                .shoTextStyle(.uiBody)
                .foregroundStyle(Color.sho.textOnBrand)
                .padding(.top, Metrics.meaningTopPadding)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Spacing.lg)
        .padding(.horizontal, Spacing.xl)
        .sunMotif(
            .onBrand, diameter: Metrics.sunDiameter, alignment: .topTrailing,
            insets: EdgeInsets(top: Metrics.sunOffset, leading: 0, bottom: 0, trailing: Metrics.sunOffset))
        .background(Color.sho.bgBrand)
        .clipShape(RoundedRectangle(cornerRadius: Metrics.cardRadius))
        .accessibilityElement(children: .combine)
    }

    private var copyArea: some View {
        let character = viewModel.currentCharacter
        let window = viewModel.manuscriptWindow
        return HStack(alignment: .top, spacing: Spacing.sm) {
            WritingPad(
                character: character?.character ?? "",
                referenceStrokes: viewModel.referenceStrokes,
                mode: .guided,
                nextStrokeIndex: viewModel.nextStrokeIndex,
                strokes: $viewModel.strokes,
                feedback: viewModel.feedback,
                showsHint: viewModel.showsHint
            ) { points in
                viewModel.strokeEnded(points)
            }
            .overlay(alignment: .topLeading) {
                if let character {
                    ShoChip(
                        "\(viewModel.currentIndex + 1) / \(viewModel.totalCharacters) · \(character.character)",
                        variant: .status
                    )
                    .padding(Spacing.sm)
                    .accessibilityHidden(true)
                }
            }
            .frame(maxWidth: .infinity)

            ManuscriptColumn(characters: window.characters, currentIndex: window.currentIndex)
        }
    }

    @ViewBuilder
    private func footer(_ content: PhraseViewModel.Content) -> some View {
        if content.isJournal || content.isTodaysPhrase {
            HStack(spacing: Metrics.footerSpacing) {
                HankoSeal(viewModel.sealGlyph, size: .small)
                Group {
                    if content.isJournal {
                        Text("Finish all \(content.characters.count) to stamp this entry")
                    } else {
                        Text("Finish all \(content.characters.count) to earn today's seal")
                    }
                }
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textSecondary)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: Completion

    private func completionView(_ completion: PhraseViewModel.Completion, total: Int) -> some View {
        VStack(spacing: Spacing.md) {
            Spacer(minLength: Spacing.md)
            HankoSeal(
                viewModel.sealGlyph, size: .large, animatesIn: true,
                accessibilityLabel: completion == .journalEntry ? "Copied by hand" : "Phrase complete")
            VStack(spacing: Spacing.xxs) {
                Group {
                    if completion == .journalEntry {
                        Text("Entry copied")
                    } else {
                        Text("Phrase copied")
                    }
                }
                .shoTextStyle(.uiHeadline)
                .foregroundStyle(Color.sho.textPrimary)
                Text("You wrote all \(total) characters by hand.")
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textSecondary)
            }
            .multilineTextAlignment(.center)
            Spacer(minLength: Spacing.md)
            completionButtons(completion)
                .padding(.bottom, Spacing.xs)
        }
    }

    @ViewBuilder
    private func completionButtons(_ completion: PhraseViewModel.Completion) -> some View {
        switch completion {
        case .todaysPhrase(let sessionComplete):
            VStack(spacing: Spacing.sm) {
                ShoButton(
                    sessionComplete ? "See today's seal" : "Continue to review", style: .primary,
                    trailingIcon: .next, fullWidth: true, action: viewModel.continueToReview)
                ShoButton("Back to Today", style: .secondary, fullWidth: true, action: viewModel.backToToday)
            }
        case .otherPhrase, .journalEntry:
            ShoButton("Done", style: .primary, fullWidth: true, action: viewModel.done)
        }
    }

    // MARK: Tools

    private func errorView(_ error: AppError) -> some View {
        HStack(spacing: Spacing.sm) {
            Text(error.userMessage)
                .shoTextStyle(.uiCallout)
                .foregroundStyle(Color.sho.textAccent)
            Spacer(minLength: 0)
            ShoButton("Try again", style: .secondary, size: .small) {
                Task { await viewModel.retryFinish() }
            }
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.bottom, Spacing.sm)
    }

    private var toolbar: some View {
        HStack(spacing: Spacing.sm) {
            ToolPill(items: [
                ToolPillItem(.undo, accessibilityLabel: "Undo stroke", isEnabled: viewModel.canUndo) {
                    viewModel.undo()
                },
                ToolPillItem(
                    .hint, accessibilityLabel: "Show stroke hint", isEnabled: viewModel.referenceStrokes != nil,
                    isActive: viewModel.showsHint
                ) {
                    viewModel.toggleHint()
                },
                ToolPillItem(.clear, accessibilityLabel: "Clear", isEnabled: viewModel.canUndo) {
                    viewModel.clear()
                },
            ])
            ShoIconButton(.next, variant: .accent, accessibilityLabel: "Next character") {
                Task { await viewModel.nextCharacter() }
            }
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.bottom, Spacing.xs)
    }
}

#Preview("Phrase of the day") {
    NavigationStack {
        ScreenFactory.phrase(id: "p-nanakorobi", container: .preview)
    }
}

#Preview("Journal entry") {
    NavigationStack {
        ScreenFactory.journalCopy(entryId: "j-20261124", container: .preview)
    }
}
