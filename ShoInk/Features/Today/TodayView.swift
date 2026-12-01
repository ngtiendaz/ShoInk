import SwiftUI

/// 1 · Today (Main.dc.html) — header Ai "今日 Today" + tiến độ phiên, thẻ từ, thẻ câu, dòng Review.
struct TodayView: View {
    @State private var viewModel: TodayViewModel

    init(viewModel: TodayViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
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
        .shoScreenBackground()
        // Tải lại mỗi khi màn xuất hiện lại (pop về) hoặc tab Today được chọn lại.
        .task(id: viewModel.isCurrentTab) { await viewModel.load() }
    }

    private func loaded(_ content: TodayViewModel.Content) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                header(content)
                VStack(spacing: Spacing.sm) {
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
                        "Review", icon: .tabReview, value: "\(content.dueCount) words due", showsChevron: true,
                        action: viewModel.openReview)
                }
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.lg)
            }
            .padding(.bottom, ShoSize.tabBarContentInset)
        }
        .scrollIndicators(.hidden)
    }

    private func header(_ content: TodayViewModel.Content) -> some View {
        BrandHeader(
            japanese: "今日",
            title: "Today",
            eyebrow: content.date.formatted(.dateTime.weekday(.wide).month(.wide).day()),
            style: .brand
        ) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.sm) {
                    Text("Daily session · \(content.sessionMinutes) min")
                    Spacer(minLength: 0)
                    if content.streak > 0 {
                        Text("\(content.streak)-day streak")
                    }
                }
                .shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textOnBrandSecondary)
                SessionProgress(titles: ["New word", "Write", "Copy", "Review"], states: content.stepStates)
            }
        }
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
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.today(container: container)
    }
}
