import SwiftUI

/// 5 · Notebook — gốc của tab Notebook: số liệu, lịch con dấu tháng này, từ đến hạn ôn.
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
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .tint(Color.sho.textSecondary)
        case .failed(let error):
            VStack(spacing: Spacing.md) {
                Text(error.userMessage)
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(Color.sho.textSecondary)
                    .multilineTextAlignment(.center)
                ShoButton("Try again", style: .secondary, size: .medium) {
                    Task { await viewModel.load() }
                }
            }
            .padding(.horizontal, Spacing.screen)
        case .loaded(let content):
            loaded(content)
        }
    }

    private func loaded(_ content: NotebookViewModel.Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Metrics.sectionSpacing) {
                BrandHeader(japanese: "手帳", title: "Notebook", style: .plain)
                VStack(spacing: Metrics.sectionSpacing) {
                    stats(content)
                    calendar(content)
                    dueForReview(content)
                }
                .padding(.horizontal, Spacing.screen)
            }
            .padding(.top, Spacing.xs)
            .padding(.bottom, ShoSize.tabBarContentInset)
            .sunMotif(
                .onLight, diameter: Metrics.sunDiameter,
                insets: EdgeInsets(top: -Metrics.sunRaise, leading: 0, bottom: 0, trailing: -Metrics.sunOverhang))
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func stats(_ content: NotebookViewModel.Content) -> some View {
        HStack(spacing: Spacing.xs) {
            StatCard(value: content.wordCount.formatted(), label: "words", style: .brand)
            StatCard(value: content.characterCount.formatted(), label: "characters")
            StatCard(value: content.phraseCount.formatted(), label: "phrases")
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func calendar(_ content: NotebookViewModel.Content) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: Metrics.gridSpacing), count: 7)
        return ShoCard(elevation: .flat, padding: Metrics.cardPadding) {
            VStack(spacing: Metrics.calendarSpacing) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(content.monthName) · Daily seals")
                        .shoTextStyle(.uiOverline)
                        .foregroundStyle(Color.sho.textSecondary)
                    Spacer(minLength: Spacing.xs)
                    Text("\(content.sealedDays) / \(content.elapsedDays)")
                        .shoTextStyle(.uiCaption)
                        .foregroundStyle(Color.sho.textSecondary)
                        .accessibilityLabel(
                            Text("\(content.sealedDays) of \(content.elapsedDays) days sealed"))
                }
                .padding(.horizontal, Metrics.headerInset)

                LazyVGrid(columns: columns, spacing: Metrics.gridSpacing) {
                    ForEach(Array(content.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                        Text(verbatim: symbol)
                            .shoTextStyle(.uiFurigana)
                            .foregroundStyle(Color.sho.textMuted)
                    }
                }
                .accessibilityHidden(true)

                LazyVGrid(columns: columns, spacing: Metrics.gridSpacing) {
                    ForEach(content.days) { day in
                        if let number = day.number {
                            CalendarDay(number, state: day.status.dayState, accessibilityDate: day.accessibilityDate)
                        } else {
                            Color.clear
                                .frame(height: Metrics.dayHeight)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
        }
    }

    private func dueForReview(_ content: NotebookViewModel.Content) -> some View {
        ShoCard(elevation: .flat, padding: 0) {
            VStack(spacing: 0) {
                HStack {
                    Text("Due for review · \(content.dueWords.count)")
                        .shoTextStyle(.uiOverline)
                        .foregroundStyle(Color.sho.textSecondary)
                    Spacer(minLength: Spacing.xs)
                    if !content.dueWords.isEmpty {
                        ShoButton("Review now", style: .primary, size: .small, action: viewModel.reviewNow)
                    }
                }
                .padding(.horizontal, Metrics.headerInset)
                .padding(.vertical, Metrics.dueHeaderVerticalPadding)

                if content.dueWords.isEmpty {
                    Text("Nothing due. You're all caught up.")
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, Metrics.headerInset)
                        .padding(.bottom, Spacing.sm)
                } else {
                    ForEach(content.dueWords) { word in
                        WordRow(kanji: word.kanji, kana: word.kana, meaning: word.meaning, dueLabel: "\(word.dueLabel)")
                    }
                }
            }
            .padding(.horizontal, Metrics.cardPadding)
            .padding(.top, Spacing.xxs)
            .padding(.bottom, Spacing.xxs)
        }
    }
}

private enum Metrics {
    /// Notebook.dc.html: khoảng cách khối 14, padding thẻ 14, lưới lịch 5, khoảng cách trong thẻ lịch 10.
    static let sectionSpacing: CGFloat = 14
    static let cardPadding: CGFloat = 14
    static let gridSpacing: CGFloat = 5
    static let calendarSpacing: CGFloat = 10
    static let headerInset: CGFloat = 2
    static let dueHeaderVerticalPadding: CGFloat = 6
    static let dayHeight: CGFloat = 30
    /// Mặt trời Sun tint 150, tràn phải 50, cao hơn tiêu đề ~24.
    static let sunDiameter: CGFloat = 150
    static let sunOverhang: CGFloat = 50
    static let sunRaise: CGFloat = 16
}

extension NotebookViewModel.DayStatus {
    fileprivate var dayState: CalendarDay.DayState {
        switch self {
        case .sealed: .sealed
        case .started: .started
        case .missed: .missed
        case .today: .today
        case .future: .future
        }
    }
}

#Preview {
    NavigationStack {
        ScreenFactory.notebook(container: .preview)
    }
}
