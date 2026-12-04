import SwiftUI

/// 1 · Daily (Main.dc.html, trước gọi Today) — header Ai "毎日 Daily" + tiến độ phiên 3 bước, nút Continue, thẻ từ,
/// thẻ câu, dòng "N words due" (mở Review ở Notebook), lịch con dấu.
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
                    ShoButton(
                        Text(content.continueTitle), style: .primary, trailingIcon: .next, fullWidth: true,
                        action: viewModel.continueSession)
                        .padding(.bottom, Spacing.xs)
                    WordOfTheDayCard(
                        written: content.word.written,
                        reading: content.word.reading,
                        level: content.word.jlpt.label,
                        meaning: content.wordMeaning,
                        characterCount: content.characterCount,
                        strokeTotal: content.strokeTotal,
                        onLearn: viewModel.learnWord)
                    PhraseOfTheDayCard(
                        text: content.phrase.text,
                        meaning: content.phraseMeaning,
                        kind: content.phraseKind,
                        explanation: content.phraseExplanation,
                        isCopied: content.isPhraseCopied,
                        onCopy: viewModel.copyPhrase)
                    ListRow(
                        "Review", icon: .review, value: "\(content.dueCount) words due", showsChevron: true,
                        action: viewModel.openReview)
                    SealCalendarCard(calendar: content.sealCalendar, streak: content.streak)
                        .padding(.top, Spacing.xs)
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

    private func header(_ content: DailyViewModel.Content) -> some View {
        BrandHeader(
            japanese: "毎日",
            title: "Daily",
            eyebrow: content.date.formatted(.dateTime.weekday(.wide).month(.wide).day()),
            style: .brand
        ) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                // Streak hiện ở thẻ lịch con dấu cuối màn (mặt trời header nằm chỗ góc phải dòng này).
                Text("Daily session · \(content.sessionMinutes) min")
                .shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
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
