import SwiftUI

/// 1 · Daily (Main.dc.html, trước gọi Today) — header Ai "毎日 Daily" + dòng phiên/streak (🔥 N) + tiến độ phiên 3 bước,
/// thẻ streak (Daru ngủ, 2026-12-10), thẻ từ + thẻ câu (thẻ mù: chạm lật, chạm lần nữa để mở), mục "Recent" (bộ Learn học gần đây; ẩn khi chưa có).
/// (2026-12-06: bỏ hàng Review — ôn ở Notebook; bỏ lịch con dấu; bỏ nút Continue — vào bước qua 2 thẻ.)
struct DailyView: View {
    @State private var viewModel: DailyViewModel

    init(viewModel: DailyViewModel) {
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
        .shoScreenBackground()
        // Tải lại mỗi khi màn xuất hiện lại (pop về) hoặc tab Daily được chọn lại.
        .task(id: viewModel.isCurrentTab) { await viewModel.load() }
    }

    private func loaded(_ content: DailyViewModel.Content) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                header(content)
                VStack(spacing: Spacing.sm) {
                    // TẠM (demo): chạm thẻ → giữ chuỗi hôm nay (+1 ngày nếu chưa có), Daru thức dậy.
                    let isKept = content.isStreakActiveToday || viewModel.isStreakKeptPreview
                    StreakCard(
                        days: content.streak + (viewModel.isStreakKeptPreview && !content.isStreakActiveToday ? 1 : 0),
                        isActiveToday: isKept
                    ) {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                            viewModel.toggleStreakKeptPreview()
                        }
                    }
                    WordOfTheDayCard(
                        written: content.word.written,
                        reading: content.word.reading,
                        level: content.word.jlpt.label,
                        meaning: content.wordMeaning,
                        characterCount: content.characterCount,
                        strokeTotal: content.strokeTotal,
                        isRevealed: viewModel.isWordRevealed,
                        onReveal: { withAnimation(Self.flip) { viewModel.revealWord() } },
                        onLearn: viewModel.learnWord)
                    PhraseOfTheDayCard(
                        text: content.phrase.text,
                        meaning: content.phraseMeaning,
                        kind: content.phraseKind,
                        explanation: content.phraseExplanation,
                        isCopied: content.isPhraseCopied,
                        isRevealed: viewModel.isPhraseRevealed,
                        onReveal: { withAnimation(Self.flip) { viewModel.revealPhrase() } },
                        onCopy: viewModel.copyPhrase)
                    if !content.recent.isEmpty {
                        recent(content.recent)
                            .padding(.top, Spacing.md)
                    }
                }
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.lg)
            }
            .padding(.bottom, ShoSize.tabBarContentInset)
        }
        .scrollIndicators(.hidden)
        .shoRefreshable(tone: .onBrand) { await viewModel.load() }
        .readsScreenSafeArea()
    }

    /// Lật thẻ mù.
    private static let flip = Animation.spring(response: 0.6, dampingFraction: 0.8)

    private func recent(_ decks: [DailyViewModel.RecentDeck]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader("Recent")
            ForEach(decks) { deck in
                RecentDeckRow(
                    japanese: deck.japanese, title: deck.title, level: deck.level,
                    knownCount: deck.item.knownCount, wordCount: deck.item.wordCount, progress: deck.item.progress
                ) {
                    viewModel.openDeck(deck)
                }
            }
        }
    }

    private func header(_ content: DailyViewModel.Content) -> some View {
        BrandHeader(
            japanese: "毎日",
            title: "Daily",
            eyebrow: content.date.formatted(.dateTime.weekday(.wide).month(.wide).day()),
            style: .brand
        ) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.xs) {
                    Text("Daily session · \(content.sessionMinutes) min")
                        .foregroundStyle(Color.sho.textOnBrandSecondary)
                    StreakBadge(days: content.streak, isActiveToday: content.isStreakActiveToday)
                }
                .shoTextStyle(.uiCaption)
                SessionProgress(titles: ["New word", "Write", "Copy"], states: content.stepStates)
            }
        }
    }
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.daily(container: container)
    }
}
