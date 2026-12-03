import SwiftUI

/// 4 · Copy the phrase (Phrase.dc.html) — cũng dùng để chép tay bài nhật ký.
struct PhraseView: View {
    @State private var viewModel: PhraseViewModel
    /// Chiều cao ô viết (đo khi layout) — cột 原稿用紙 cao bằng ô viết.
    @State private var padHeight: CGFloat = 0

    init(viewModel: PhraseViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private enum Metrics {
        /// Khoảng từ top bar tới thẻ câu (spec 14).
        static let contentTopPadding: CGFloat = Spacing.mdMinus
        /// Nghĩa cách dòng trên 6 (trừ spacing 4).
        static let meaningTopPadding: CGFloat = Spacing.xxxs
        /// Khoảng giữa con dấu nhỏ và chú thích (spec 10).
        static let footerSpacing: CGFloat = Spacing.smMinus
        /// Mặt trời của thẻ câu.
        static let cardSun: ShoBrandSun = .topCorner
        /// Phần mặt trời nằm trong vùng nội dung thẻ (theo chiều ngang) → chừa chỗ để chữ không đè lên mặt trời.
        static let sunClearance: CGFloat =
            cardSun.diameter - cardSun.horizontalOverhang - EdgeInsets.brandCard.trailing
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                VStack(spacing: 0) {
                    topBar
                    ShoLoadingView()
                }
            case .failed(let error):
                VStack(spacing: 0) {
                    topBar
                    ErrorState(error) {
                        Task { await viewModel.load() }
                    }
                }
            case .loaded(let content):
                loaded(content)
            }
        }
        .shoScreenBackground()
        .task { await viewModel.load() }
        .onDisappear { viewModel.disappear() }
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
        ShoBrandCard(sun: Metrics.cardSun) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                // Câu nhật ký dài → chữ nhỏ hơn; dòng đầu chừa chỗ cho mặt trời ở góc.
                Text(verbatim: content.text)
                    .shoTextStyle(content.isJournal ? .jpTitle : .jpPhrase)
                    .padding(.trailing, Metrics.sunClearance)
                Text(verbatim: content.subtitle)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textOnBrandSecondary)
                    .padding(.trailing, Metrics.sunClearance)
                Text(verbatim: content.meaning)
                    .shoTextStyle(.uiBody)
                    .padding(.top, Metrics.meaningTopPadding)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var copyArea: some View {
        let character = viewModel.currentCharacter
        let window = viewModel.manuscriptWindow
        return HStack(alignment: .top, spacing: Spacing.sm) {
            WritingPad(
                character: character?.character ?? "",
                referenceStrokes: viewModel.referenceStrokes,
                mode: .trace,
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
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { padHeight = $0 }

            ManuscriptColumn(
                characters: window.characters, currentIndex: window.currentIndex,
                cellSize: manuscriptCellSize(count: window.characters.count))
        }
    }

    /// Ô 原稿用紙 chia đều chiều cao ô viết (trừ vạch chia) để cột cao bằng ô viết.
    private func manuscriptCellSize(count: Int) -> CGSize {
        let defaultSize = ManuscriptCell.defaultSize
        guard count > 0, padHeight > 0 else { return defaultSize }
        let dividers = CGFloat(count - 1) * ManuscriptColumn.dividerHeight
        return CGSize(width: defaultSize.width, height: max((padHeight - dividers) / CGFloat(count), 0))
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
        InlineError(error, retryTitle: "Try again") {
            Task { await viewModel.retryFinish() }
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
