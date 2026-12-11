import SwiftUI

/// 5 · Notebook — dashboard (`design/screens/NotebookDashboard.html`, phương án B chốt 2026-12-11), cùng ngôn ngữ
/// với Daily: thẻ tổng quan (số từ + "+N this week" + thanh chồng 4 màu), hàng 4 ô nhỏ Known · Learning · Tricky ·
/// Saved (chỉ để xem), kệ "My notebooks" (sổ da cuộn ngang + ô New notebook), "By topic" (cuộn ngang, chạm → bộ từ)
/// và "By JLPT level" (N5 → N1, danh sách dọc cố định, chỉ để xem).
struct NotebookView: View {
    @State private var viewModel: NotebookViewModel

    init(viewModel: NotebookViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .shoScreenBackground()
            // Các tab luôn nằm trong cây view nên `.onAppear` chỉ chạy một lần: tải lại khi tab được chọn.
            .task(id: viewModel.isTabSelected) { await viewModel.appear() }
            // Pop về từ My notebooks: cập nhật kệ (có thể vừa tạo sổ).
            .onAppear { Task { await viewModel.refreshNotebooks() } }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ShoLoadingView()
        case .failed(let error):
            ErrorState(error) {
                Task { await viewModel.load() }
            }
        case .loaded(let content):
            loaded(content)
        }
    }

    private func loaded(_ content: NotebookViewModel.Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                BrandHeader(japanese: "手帳", title: "Notebook", style: .plain)
                VStack(spacing: Spacing.sm) {
                    overview(content.summary)
                    masteryTiles(content.summary)
                    shelf(content.notebooks)
                    topics(content.topics)
                    levels(content.levels)
                }
                .padding(.horizontal, Spacing.screen)
            }
            .padding(.bottom, ShoSize.tabBarContentInset)
            .screenSun(.onLight)
        }
        .scrollIndicators(.hidden)
        .shoRefreshable { await viewModel.load() }
        .readsScreenSafeArea()
    }

    // MARK: Tổng quan

    private func overview(_ summary: WordMasteryRules.Summary) -> some View {
        ShoCard(padding: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack(alignment: .lastTextBaseline, spacing: Spacing.xsPlus) {
                    Text(summary.total, format: .number)
                        .shoTextStyle(.numberDisplay)
                        .monospacedDigit()
                        .foregroundStyle(Color.sho.textPrimary)
                        .contentTransition(.numericText())
                    Text("words", comment: "Notebook overview: unit after the total word count")
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                    Spacer(minLength: Spacing.xs)
                    if summary.addedRecently > 0 {
                        Text(
                            "+\(summary.addedRecently) this week",
                            comment: "Notebook overview: words added in the last 7 days")
                            .shoTextStyle(.uiCaption)
                            .foregroundStyle(Color.sho.textSecondary)
                    }
                }
                ShoStackedBar(segments: WordMastery.allCases.map { mastery in
                    .init(id: mastery.rawValue, value: summary.count(mastery), color: mastery.color)
                })
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: 4 ô mức nhớ

    private func masteryTiles(_ summary: WordMasteryRules.Summary) -> some View {
        HStack(spacing: Spacing.xs) {
            ForEach(WordMastery.allCases, id: \.self) { mastery in
                MasteryCountTile(
                    value: summary.count(mastery), label: mastery.title, marker: mastery.color,
                    isEmphasized: mastery == .tricky)
            }
        }
    }

    // MARK: Kệ sổ tay

    /// "My notebooks" + "See all ›" (→ lưới My notebooks): bìa sổ da cuộn ngang tràn mép màn + ô "New notebook"
    /// (→ My notebooks, mở sẵn sheet tạo sổ). Chạm một cuốn: TẠM chưa có màn trong sổ.
    private func shelf(_ notebooks: [UserNotebook]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader("My notebooks") {
                seeAllButton(action: viewModel.openAllNotebooks)
            }
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: Spacing.md) {
                    ForEach(notebooks) { notebook in
                        NotebookShelfItem(
                            name: notebook.name, japaneseName: notebook.japaneseName, wordCount: notebook.wordCount,
                            cover: notebook.cover)
                    }
                    Button(action: viewModel.createNotebook) {
                        NewNotebookTile()
                    }
                    .buttonStyle(ShoPressableButtonStyle())
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            .contentMargins(.horizontal, Spacing.screen, for: .scrollContent)
            .padding(.horizontal, -Spacing.screen)
        }
        .padding(.top, Spacing.xs)
        .padding(.bottom, Spacing.xs)
    }
}

// MARK: - Theo chủ đề · theo JLPT

private extension NotebookView {
    @ViewBuilder
    func topics(_ topics: [NotebookViewModel.TopicItem]) -> some View {
        if !topics.isEmpty {
            horizontalSection("By topic", onSeeAll: viewModel.openAllTopics) {
                ForEach(topics) { topic in
                    TopicCard(
                        japanese: topic.japanese, title: topic.title, wordCount: topic.wordCount,
                        knownCount: topic.knownCount
                    ) {
                        viewModel.open(topic)
                    }
                }
            }
        }
    }

    /// Danh sách dọc cố định N5 → N1 (không cuộn ngang), mỗi cấp một thẻ ngang giãn hết chiều ngang.
    func levels(_ levels: [NotebookViewModel.LevelItem]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader("By JLPT level")
            VStack(spacing: Spacing.xs) {
                ForEach(levels) { item in
                    LevelCard(
                        level: item.level, wordCount: item.wordCount, knownCount: item.knownCount,
                        isCurrent: item.isCurrent, isLocked: item.isLocked)
                }
            }
        }
        .padding(.top, Spacing.xs)
    }

    /// "See all ›" (UI/Callout bold, Ai) bên phải nhãn mục.
    func seeAllButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.xxxs) {
                Text("See all")
                ShoIconView(.forward, size: ShoSize.iconSmall)
            }
            .shoTextStyle(.uiCalloutBold)
            .foregroundStyle(Color.sho.textBrand)
            .contentShape(Rectangle())
        }
        .buttonStyle(ShoPressableButtonStyle())
    }

    /// Nhãn mục + dải cuộn ngang tràn mép màn, thẻ đầu thẳng lề nội dung (giống "Daily reading").
    /// Có `onSeeAll` → "See all ›" bên phải nhãn (giống kệ My notebooks).
    func horizontalSection<Cards: View>(
        _ title: LocalizedStringKey, onSeeAll: (() -> Void)? = nil, @ViewBuilder cards: () -> Cards
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title) {
                if let onSeeAll { seeAllButton(action: onSeeAll) }
            }
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: Spacing.sm) {
                    cards()
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            .contentMargins(.horizontal, Spacing.screen, for: .scrollContent)
            .padding(.horizontal, -Spacing.screen)
        }
        .padding(.top, Spacing.xs)
    }
}

// MARK: - Mức nhớ → UI (màu, nhãn)

private extension WordMastery {
    var color: Color {
        switch self {
        case .known: Color.sho.dataKnown
        case .learning: Color.sho.dataLearning
        case .tricky: Color.sho.dataTricky
        case .savedOnly: Color.sho.dataSavedOnly
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .known: LocalizedStringResource("Known", comment: "Notebook mastery group: well remembered words")
        case .learning: LocalizedStringResource("Learning", comment: "Notebook mastery group: words in reviews")
        case .tricky: LocalizedStringResource("Tricky", comment: "Notebook mastery group: often forgotten words")
        case .savedOnly: LocalizedStringResource("Saved", comment: "Notebook mastery group: saved, not in reviews yet")
        }
    }
}

#Preview {
    NavigationStack {
        ScreenFactory.notebook(container: .preview)
    }
}
