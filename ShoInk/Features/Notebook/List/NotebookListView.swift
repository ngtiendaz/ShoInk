import SwiftUI

/// Notebook › My notebooks (`design/screens/NotebookAll.html`): TopBar back + "手帳 My notebooks", dòng tóm tắt,
/// lưới 2 cột bìa sổ da phóng ~1.3×, FAB Shu "+" góc phải dưới → sheet "New notebook". Màn push nên tab bar ẩn.
struct NotebookListView: View {
    @State private var viewModel: NotebookListViewModel

    init(viewModel: NotebookListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBar(leadingLabel: "Back", onLeading: viewModel.back) {
                TopBarTitle(japanese: "手帳", english: "My notebooks")
            }
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .overlay(alignment: .bottomTrailing) { fab }
        .shoScreenBackground()
        .task { await viewModel.load() }
        .sheet(isPresented: $viewModel.isCreating) {
            NewNotebookSheet(viewModel: viewModel)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(Radius.pad)
                .presentationBackground(Color.sho.bgApp)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ShoLoadingView()
        case .failed(let error):
            ErrorState(error) { Task { await viewModel.load() } }
        case .loaded(let notebooks):
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("\(notebooks.count) notebooks · \(viewModel.totalWords) words")
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                        .padding(.horizontal, Spacing.xxs)
                    LazyVGrid(columns: Metrics.columns, spacing: Spacing.xlPlus) {
                        ForEach(notebooks) { notebook in
                            NotebookShelfItem(
                                name: notebook.name, japaneseName: notebook.japaneseName,
                                wordCount: notebook.wordCount, cover: notebook.cover, scale: Metrics.coverScale)
                            .frame(maxWidth: .infinity)
                            .transition(.scale(scale: 0.9).combined(with: .opacity))
                        }
                    }
                    .animation(.snappy, value: notebooks.map(\.id))
                }
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.md)
                .padding(.bottom, Metrics.fabClearance)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var fab: some View {
        Button(action: viewModel.startCreating) {
            ShoIconView(.add, size: ShoSize.iconLarge)
                .foregroundStyle(Color.sho.textOnAccent)
                .frame(width: Metrics.fabSize, height: Metrics.fabSize)
                .background(Circle().fill(Color.sho.bgAccent))
                .shoShadow(.buttonAccent)
        }
        .buttonStyle(ShoPressableButtonStyle())
        .padding(.trailing, Spacing.xlPlus)
        .padding(.bottom, Spacing.md)
        .accessibilityLabel(Text("New notebook"))
    }

    private enum Metrics {
        static let columns = Array(repeating: GridItem(.flexible(), spacing: Spacing.lg), count: 2)
        /// Bìa 124×156 → ~161×203, vừa 2 cột trên màn 390.
        static let coverScale: CGFloat = 1.3
        static let fabSize: CGFloat = 60
        /// Chừa chỗ cuối lưới cho FAB.
        static let fabClearance: CGFloat = 100
    }
}

#Preview {
    NavigationStack {
        ScreenFactory.notebooks(startsCreating: false, container: .preview)
    }
}
