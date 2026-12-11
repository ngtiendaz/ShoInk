import SwiftUI

/// Notebook › By topic › See all: TopBar back + "語彙 By topic", danh sách dọc thẻ chủ đề (`TopicCard` giãn hết
/// chiều ngang). Màn push nên tab bar ẩn.
struct TopicListView: View {
    @State private var viewModel: TopicListViewModel

    init(viewModel: TopicListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar(leadingLabel: "Back", onLeading: viewModel.back) {
                TopBarTitle(japanese: "語彙", english: "By topic")
            }
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .shoScreenBackground()
        .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ShoLoadingView()
        case .failed(let error):
            ErrorState(error) { Task { await viewModel.load() } }
        case .loaded(let topics):
            ScrollView {
                LazyVStack(spacing: Spacing.sm) {
                    ForEach(topics) { topic in
                        TopicCard(
                            japanese: topic.japanese, title: topic.title, wordCount: topic.wordCount,
                            knownCount: topic.knownCount, fillsWidth: true
                        ) {
                            viewModel.open(topic)
                        }
                    }
                }
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.md)
                .padding(.bottom, Spacing.xxl)
            }
            .scrollIndicators(.hidden)
        }
    }
}

#Preview {
    NavigationStack {
        ScreenFactory.topics(container: .preview)
    }
}
