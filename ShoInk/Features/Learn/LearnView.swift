import SwiftUI

/// Tab Learn 学ぶ (gốc): tổng quan known / learning / new + danh sách bộ từ (`LEARN_PLAN.md` §3.1).
struct LearnView: View {
    @State private var viewModel: LearnViewModel

    init(viewModel: LearnViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xxl) {
                BrandHeader(japanese: "学ぶ", title: "Learn", style: .plain)
                content
            }
            .padding(.top, Spacing.xs)
            .padding(.bottom, ShoSize.tabBarContentInset)
            .screenSun(.onLight)
        }
        .scrollIndicators(.hidden)
        .readsScreenSafeArea()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .shoScreenBackground()
        // Chạy lại mỗi lần quay về từ Flashcards / Quiz để cập nhật tiến độ.
        .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ShoLoadingView()
                .frame(maxWidth: .infinity, minHeight: Metrics.loadingHeight)
        case .failed(let error):
            ErrorState(error) {
                Task { await viewModel.load() }
            }
            .padding(.horizontal, Spacing.screen)
        case .loaded:
            overview
            decks
        }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader("Your progress")
            HStack(spacing: Spacing.xs) {
                StatCard(value: viewModel.count(.known).formatted(), label: "known", style: .brand)
                StatCard(value: viewModel.count(.learning).formatted(), label: "learning")
                StatCard(value: viewModel.count(.new).formatted(), label: "new")
            }
        }
        .padding(.horizontal, Spacing.screen)
    }

    private var decks: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader("Decks")
            VStack(spacing: Spacing.sm) {
                ForEach(viewModel.decks) { item in
                    DeckCard(
                        japanese: item.deck.japanese, title: item.title, level: item.level,
                        wordCount: item.wordCount, knownCount: item.knownCount, progress: item.progress
                    ) {
                        viewModel.open(item)
                    }
                }
            }
        }
        .padding(.horizontal, Spacing.screen)
    }
}

private enum Metrics {
    static let loadingHeight: CGFloat = 240
}

#Preview {
    let container = AppContainer.preview
    NavigationStack {
        ScreenFactory.learn(container: container)
    }
    .environment(container)
}
