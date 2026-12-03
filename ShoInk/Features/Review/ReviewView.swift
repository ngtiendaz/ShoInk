import SwiftUI

/// 6 · Review — gốc của tab Review. Trong phiên ôn ẩn tab bar; hết thẻ → "All caught up".
struct ReviewView: View {
    @State private var viewModel: ReviewViewModel

    init(viewModel: ReviewViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .shoScreenBackground()
            .hidesTabBar(viewModel.isInSession)
            // Các tab luôn nằm trong cây view (MainTabView) nên `.onAppear` chỉ chạy một lần:
            // tải lại mỗi khi tab Review được chọn (thẻ mới thêm từ Word/Journal).
            .task(id: viewModel.isTabSelected) { await viewModel.appear() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ShoLoadingView()
        case .empty:
            ReviewMessage(
                title: "All caught up",
                message: "No words are due for review. New words from Today and your journal will show up here.",
                onBackToToday: viewModel.backToToday)
        case .finished(let wordsReviewed):
            ReviewMessage(
                title: "Review done",
                message: "You reviewed \(wordsReviewed) words. See you tomorrow!",
                onBackToToday: viewModel.backToToday)
        case .failed(let error):
            ErrorState(error) {
                Task { await viewModel.load() }
            }
        case .reviewing:
            if let item = viewModel.currentItem {
                session(item)
            }
        }
    }

    // MARK: - Session

    private func session(_ item: ReviewViewModel.Item) -> some View {
        VStack(spacing: 0) {
            TopBar(leadingIcon: .close, leadingLabel: "Close", onLeading: viewModel.close) {
                TopBarTitle(japanese: "復習", english: "Review")
            } trailing: {
                Text("\(viewModel.position) / \(viewModel.total)")
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(Color.sho.textSecondary)
                    .frame(minWidth: ShoSize.touchMin, alignment: .trailing)
                    .accessibilityLabel(Text("Card \(viewModel.position) of \(viewModel.total)"))
            }

            ShoProgressBar(value: viewModel.progress, label: "Review progress")
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.mdMinus)

            ScrollView {
                VStack(spacing: Spacing.md) {
                    flashcard(item)
                    // Review.dc.html: câu hỏi nằm ngay dưới thẻ (khoảng cách 16), không dính vào nút đáy.
                    if viewModel.isRevealed {
                        Text("How well did you remember it?")
                            .shoTextStyle(.uiCallout)
                            .foregroundStyle(Color.sho.textSecondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .transition(.opacity)
                    }
                }
                .animation(.easeOut(duration: Metrics.revealDuration), value: viewModel.isRevealed)
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.xlPlus)
                .padding(.bottom, Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)

            bottomBar
        }
        // Nút đáy cách mép màn hình 36 (Review.dc.html), không cộng thêm vùng home indicator.
        .ignoresSafeArea(.container, edges: .bottom)
    }

    private func flashcard(_ item: ReviewViewModel.Item) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.pad, style: .continuous)
        return VStack(spacing: Spacing.xsPlus) {
            Text("Write this word")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
            Text(verbatim: item.meaning)
                .shoTextStyle(.uiTitle)
                .foregroundStyle(Color.sho.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(verbatim: item.word.reading)
                .shoTextStyle(.kanaReading)
                .foregroundStyle(Color.sho.textSecondary)

            pads(item)
                .padding(.top, Spacing.mdMinus)

            if viewModel.isRevealed {
                answer(item)
                    .padding(.top, Spacing.sm)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.xxlPlus)
        .padding(.horizontal, Spacing.xlPlus)
        .padding(.bottom, Spacing.xxl)
        .sunMotif(
            .onLight, diameter: Metrics.sunDiameter,
            insets: EdgeInsets(top: -Metrics.sunOverhang, leading: 0, bottom: 0, trailing: -Metrics.sunOverhang))
        .background(shape.fill(Color.sho.bgSurface))
        .clipShape(shape)
        .overlay(shape.strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth))
        .shoShadow(.floating)
        .animation(.easeOut(duration: Metrics.revealDuration), value: viewModel.isRevealed)
    }

    private func pads(_ item: ReviewViewModel.Item) -> some View {
        let count = item.characters.count
        return HStack(spacing: Spacing.smMinus) {
            ForEach(Array(item.characters.enumerated()), id: \.offset) { index, kanji in
                if viewModel.ink.indices.contains(index) {
                    WritingPad(
                        character: kanji.character,
                        referenceStrokes: kanji.strokes,
                        mode: .review,
                        strokes: Bindable(viewModel).ink[index],
                        isEnabled: !viewModel.isRevealed,
                        accessibilityLabel: Text("Writing pad \(index + 1) of \(count)"))
                    .frame(maxWidth: count == 1 ? Metrics.singlePadMaxWidth : .infinity)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func answer(_ item: ReviewViewModel.Item) -> some View {
        HStack(alignment: .center, spacing: Spacing.xs) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Answer")
                    .shoTextStyle(.uiOverline)
                    .foregroundStyle(Color.sho.textSecondary)
                Text(verbatim: item.word.written)
                    .shoTextStyle(.kanjiAnswer)
                    .foregroundStyle(Color.sho.textPrimary)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: Spacing.xs)
            ShoChip(
                "Stroke order \(viewModel.strokeAccuracy, format: .percent.precision(.fractionLength(0)))",
                variant: .success, icon: .check)
        }
        .padding(.top, Spacing.mdMinus)
        .overlay(alignment: .top) {
            DashedRule()
                .stroke(Color.sho.borderSubtle, style: StrokeStyle(lineWidth: Metrics.borderWidth, dash: Metrics.dash))
                .frame(height: Metrics.borderWidth)
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private var bottomBar: some View {
        Group {
            if viewModel.isRevealed {
                HStack(spacing: Spacing.xs) {
                    ForEach(viewModel.ratings, id: \.self) { rating in
                        RatingButton(rating.title, interval: viewModel.intervalLabel(for: rating), style: rating.style) {
                            Task { await viewModel.rate(rating) }
                        }
                    }
                }
                .disabled(viewModel.isRating)
            } else {
                HStack(spacing: Spacing.sm) {
                    ShoIconButton(.clear, accessibilityLabel: "Clear writing", action: viewModel.clearInk)
                    ShoButton("Show answer", style: .primary, fullWidth: true, action: viewModel.reveal)
                }
            }
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.xs)
        .padding(.bottom, Spacing.xxxl)
    }
}

// MARK: - Message (empty / finished)

private struct ReviewMessage: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let onBackToToday: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxl) {
            BrandHeader(japanese: "復習", title: "Review", style: .plain)
                .padding(.top, Spacing.xs)
            Spacer(minLength: 0)
            ShoCard {
                VStack(spacing: Spacing.sm) {
                    HankoSeal("済", variant: .shu, size: .medium)
                    Text(title)
                        .shoTextStyle(.uiHeadline)
                        .foregroundStyle(Color.sho.textPrimary)
                    Text(message)
                        .shoTextStyle(.uiBody)
                        .foregroundStyle(Color.sho.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    ShoButton("Back to Today", style: .primary, size: .medium, action: onBackToToday)
                        .padding(.top, Spacing.xs)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, Spacing.screen)
            Spacer(minLength: 0)
        }
        .padding(.bottom, ShoSize.tabBarContentInset)
    }
}

/// Đường kẻ ngang (nét đứt phía trên phần đáp án).
private struct DashedRule: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

private enum Metrics {
    /// Review.dc.html: flashcard padding 28 / 22 / 24 (`Spacing.xxlPlus` / `xlPlus` / `xxl`), khoảng cách dòng 6.
    static let borderWidth: CGFloat = 1
    /// Mặt trời Sun tint ở góc trên phải thẻ: 110, tràn 34.
    static let sunDiameter: CGFloat = 110
    static let sunOverhang: CGFloat = 34
    /// Từ 1 chữ: ô viết bằng nửa thẻ như lưới 2 cột của design.
    static let singlePadMaxWidth: CGFloat = 150
    static let dash: [CGFloat] = [3, 3]
    static let revealDuration: Double = 0.25
}

extension ReviewRating {
    fileprivate var title: LocalizedStringKey {
        switch self {
        case .again: "Again"
        case .hard: "Hard"
        case .good: "Good"
        case .easy: "Easy"
        }
    }

    fileprivate var style: RatingButton.Style {
        switch self {
        case .again: .again
        case .hard, .easy: .neutral
        case .good: .highlighted
        }
    }
}

#Preview {
    NavigationStack {
        ScreenFactory.review(container: .preview)
    }
}
