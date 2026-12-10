import SwiftUI

/// 1 · Daily — phương án C (`DailyDaruma.html`, chốt 2026-12-10): header Washi "毎日 Daily" (avatar Me nổi ở MainTabView),
/// Daru chào (ngủ / thức theo streak hôm nay) + bong bóng, thẻ streak 7 ngày, "Continue" bộ từ gần nhất,
/// 2 ô: từ cần ôn · từ của ngày, thẻ câu của ngày, cuối cùng mục Daily reading.
/// Mọi chạm push trong stack Daily.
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
            VStack(alignment: .leading, spacing: Spacing.sm) {
                BrandHeader(
                    japanese: "毎日",
                    title: "Daily",
                    eyebrow: content.date.formatted(.dateTime.weekday(.wide).month(.wide).day()),
                    style: .plain)
                VStack(spacing: Spacing.sm) {
                    let greeting = viewModel.greeting
                    DarumaGreeting(
                        japanese: greeting.japanese, message: greeting.message, isAwake: viewModel.isStreakKept,
                        isActive: viewModel.isCurrentTab
                    ) {
                        // TẠM (demo): chạm Daru → giữ chuỗi hôm nay (+1 ngày nếu chưa có), Daru thức dậy.
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                            viewModel.toggleStreakKeptPreview()
                        }
                    }
                    StreakWeekCard(days: viewModel.streakDays, isActiveToday: viewModel.isStreakKept, week: viewModel.week)
                    if let deck = content.recent.first {
                        ContinueDeckCard(
                            japanese: deck.japanese, title: deck.title, level: deck.level,
                            knownCount: deck.item.knownCount, wordCount: deck.item.wordCount,
                            progress: deck.item.progress
                        ) {
                            viewModel.openDeck(deck)
                        }
                    }
                    HStack(spacing: Spacing.sm) {
                        reviewTile(content)
                        wordTile(content)
                    }
                    PhraseOfTheDayCard(
                        text: content.phrase.text,
                        meaning: content.phraseMeaning,
                        kind: content.phraseKind,
                        explanation: content.phraseExplanation,
                        isCopied: content.isPhraseCopied,
                        isRevealed: viewModel.isPhraseRevealed,
                        onReveal: { withAnimation(Self.flip) { viewModel.revealPhrase() } },
                        onCopy: viewModel.copyPhrase)
                    if !content.readings.isEmpty {
                        readings(content.readings)
                    }
                }
                .padding(.horizontal, Spacing.screen)
            }
            .padding(.bottom, ShoSize.tabBarContentInset)
        }
        .scrollIndicators(.hidden)
        .shoRefreshable { await viewModel.load() }
    }

    /// Mục "Daily reading": cuộn ngang tràn mép màn, thẻ đầu thẳng lề nội dung.
    private func readings(_ readings: [DailyViewModel.Reading]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader("Daily reading")
            ScrollView(.horizontal) {
                HStack(spacing: Spacing.sm) {
                    ForEach(readings) { reading in
                        DailyReadingCard(
                            title: reading.title, glyph: reading.glyph, level: reading.level,
                            subtitle: reading.subtitle, sentenceCount: reading.sentenceCount)
                    }
                }
            }
            .scrollIndicators(.hidden)
            // Không cắt nội dung theo khung ScrollView: bóng của thẻ tràn ra tự nhiên, không lộ dải nền chữ nhật.
            .scrollClipDisabled()
            .contentMargins(.horizontal, Spacing.screen, for: .scrollContent)
            .padding(.horizontal, -Spacing.screen)
        }
        .padding(.top, Spacing.xs)
    }

    /// Lật thẻ mù.
    private static let flip = Animation.spring(response: 0.6, dampingFraction: 0.8)

    private func reviewTile(_ content: DailyViewModel.Content) -> some View {
        let due = content.reviewDueCount
        return DailyTile(
            caption: due > 0 ? "words to review" : "Nothing to review",
            detail: due > 0 ? Text("~\(viewModel.reviewMinutes) min") : Text("You're all caught up"),
            hint: "Opens review",
            action: viewModel.openReview
        ) {
            Text(due, format: .number)
                .shoTextStyle(.numberDisplay)
                .monospacedDigit()
                .foregroundStyle(due > 0 ? Color.sho.textAccent : Color.sho.textMuted)
        }
    }

    private func wordTile(_ content: DailyViewModel.Content) -> some View {
        DailyTile(
            caption: "Word of the day · \(content.word.jlpt.label)",
            detail: Text(verbatim: content.wordMeaning),
            hint: "Opens the word",
            action: viewModel.learnWord
        ) {
            Text(verbatim: content.word.written)
                .shoTextStyle(.jpTitle)
                .foregroundStyle(Color.sho.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.daily(container: container)
    }
}
